import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'token_storage.dart';

/// Marks a response that was answered from the saved copy, not the server.
const offlineCacheHeader = 'x-offline-cache';

/// Offline READ cache (D080): every successful read of the farm's main lists
/// (goats, inventory, land, accounts, transactions, plus what the app needs to
/// start: the profile and the workspace list) is saved on the device, in the
/// same encrypted storage as the sign-in tokens. When there is no connection
/// the last saved copy answers instead, and [servingCached] tells the app to
/// show "Offline - showing last saved data". Only real answers from the server
/// are saved, and only reads: writes still go through the offline outbox.
class OfflineReadCache {
  OfflineReadCache(this._storage);

  final TokenStorage _storage;

  /// True while the last answer came from the saved copy; false after any live answer.
  final ValueNotifier<bool> servingCached = ValueNotifier(false);

  static const _indexKey = 'offline_cache_index';
  static const _entryPrefix = 'offline_cache:';

  /// The most entries kept (the oldest saved go first) and the largest single entry.
  static const maxEntries = 80;
  static const maxEntryChars = 600000;

  static final _paths = RegExp(
    r'^/(auth/me|workspaces)$'
    r'|^/workspaces/[^/]+/(animals|inventory|land|accounts|transactions|farm/overview|contacts)(/.*)?$',
  );

  /// Whether a GET of [path] is saved for offline reading.
  static bool cacheable(String path) => _paths.hasMatch(path);

  /// The key of one request: its path and its query, in a fixed order.
  static String keyFor(String path, Map<String, dynamic> query) {
    final keys = query.keys.toList()..sort();
    final queryText = [for (final k in keys) '$k=${query[k]}'].join('&');
    return '$_entryPrefix$path${queryText.isEmpty ? '' : '?$queryText'}';
  }

  Future<List<String>> _index() async {
    final raw = await _storage.read(_indexKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).cast<String>();
    } catch (_) {
      return [];
    }
  }

  Future<void> save(String key, Object? body) async {
    try {
      final text = jsonEncode({'at': DateTime.now().toUtc().toIso8601String(), 'body': body});
      if (text.length > maxEntryChars) return;
      await _storage.write(key, text);
      final index = await _index();
      index.remove(key);
      index.add(key);
      while (index.length > maxEntries) {
        await _storage.delete(index.removeAt(0));
      }
      await _storage.write(_indexKey, jsonEncode(index));
    } catch (_) {
      // A failed save must never fail the real request.
    }
  }

  /// The saved answer for [key], or null when there is none.
  Future<Object?> read(String key) async {
    try {
      final raw = await _storage.read(key);
      if (raw == null) return null;
      return (jsonDecode(raw) as Map<String, dynamic>)['body'];
    } catch (_) {
      return null;
    }
  }

  /// Forgets everything saved (sign out, or the session ended): the next person
  /// on this device must never see the previous person's data.
  Future<void> clear() async {
    try {
      for (final key in await _index()) {
        await _storage.delete(key);
      }
      await _storage.delete(_indexKey);
    } catch (_) {
      // Nothing to do: the entries are encrypted at rest anyway.
    }
    servingCached.value = false;
  }

  /// The Dio interceptor: saves live reads, answers from the copy when the server cannot be reached.
  Interceptor get interceptor => InterceptorsWrapper(
    // A list read must not leave the screen waiting for long when the server cannot be reached: after a
    // few seconds the saved copy answers. Once the app already knows it is offline the wait is shorter still.
    onRequest: (options, handler) {
      if (options.method == 'GET' && cacheable(options.path)) {
        final known = servingCached.value;
        options.connectTimeout = Duration(seconds: known ? 3 : 8);
        options.receiveTimeout = Duration(seconds: known ? 4 : 12);
      }
      handler.next(options);
    },
    onResponse: (response, handler) async {
      final request = response.requestOptions;
      final fromCopy = response.headers.value(offlineCacheHeader) != null;
      if (!fromCopy) servingCached.value = false;
      if (!fromCopy && request.method == 'GET' && response.statusCode == 200 && cacheable(request.path)) {
        await save(keyFor(request.path, request.queryParameters), response.data);
      }
      handler.next(response);
    },
    onError: (error, handler) async {
      final request = error.requestOptions;
      // No answer at all (no connection, timeout): only then is a saved copy honest to show.
      if (error.response == null && request.method == 'GET' && cacheable(request.path)) {
        final saved = await read(keyFor(request.path, request.queryParameters));
        if (saved != null) {
          servingCached.value = true;
          return handler.resolve(
            Response<Object?>(
              requestOptions: request,
              data: saved,
              statusCode: 200,
              headers: Headers.fromMap({
                offlineCacheHeader: ['1'],
              }),
            ),
          );
        }
      }
      handler.next(error);
    },
  );
}
