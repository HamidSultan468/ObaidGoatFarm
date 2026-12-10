import 'dart:convert';

import 'package:app/core/api/offline_read_cache.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// A Dio whose network is either up (returns [body]) or down (no response at all).
class _FakeNetwork implements HttpClientAdapter {
  _FakeNetwork(this.body);
  Object body;
  bool online = true;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancelFuture) async {
    calls++;
    if (!online) throw DioException.connectionError(requestOptions: options, reason: 'offline');
    return ResponseBody.fromString(jsonEncode(body), 200, headers: {
      Headers.contentTypeHeader: ['application/json'],
    });
  }

  @override
  void close({bool force = false}) {}
}

(Dio, OfflineReadCache, _FakeNetwork) _build(Object body) {
  final cache = OfflineReadCache(InMemoryTokenStorage());
  final network = _FakeNetwork(body);
  final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
    ..httpClientAdapter = network
    ..interceptors.add(cache.interceptor);
  return (dio, cache, network);
}

void main() {
  test('only the main lists are saved for offline reading', () {
    for (final path in ['/workspaces', '/auth/me', '/workspaces/w1/animals', '/workspaces/w1/animals/a1', '/workspaces/w1/inventory', '/workspaces/w1/land', '/workspaces/w1/accounts', '/workspaces/w1/transactions', '/workspaces/w1/farm/overview']) {
      expect(OfflineReadCache.cacheable(path), isTrue, reason: path);
    }
    for (final path in ['/auth/login', '/auth/sessions', '/workspaces/w1/backup', '/workspaces/w1/members', '/workspaces/w1/admin-keys']) {
      expect(OfflineReadCache.cacheable(path), isFalse, reason: path);
    }
  });

  test('a list read waits only a few seconds for the server, and less once the app knows it is offline', () async {
    final (dio, cache, network) = _build(['x']);
    final seen = <RequestOptions>[];
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      seen.add(options);
      handler.next(options);
    }));
    await dio.get('/workspaces/w1/animals');
    expect(seen.last.receiveTimeout, const Duration(seconds: 12));
    expect(seen.last.connectTimeout, const Duration(seconds: 8));
    network.online = false;
    await dio.get('/workspaces/w1/animals');
    await dio.get('/workspaces/w1/animals');
    expect(cache.servingCached.value, isTrue);
    expect(seen.last.receiveTimeout, const Duration(seconds: 4));
    await dio.get('/workspaces/w1/members').catchError((_) => Response(requestOptions: RequestOptions()));
    expect(seen.last.receiveTimeout, isNull, reason: 'other requests keep their own timeouts');
  });

  test('a live read is saved; with no connection the saved copy answers and the app is told', () async {
    final (dio, cache, network) = _build([
      {'id': 'g1', 'tagNumber': 'G-1'},
    ]);
    final live = await dio.get('/workspaces/w1/animals');
    expect(live.data, isNotEmpty);
    expect(cache.servingCached.value, isFalse);

    network.online = false;
    final offline = await dio.get('/workspaces/w1/animals');
    expect(offline.statusCode, 200);
    expect(offline.data, [
      {'id': 'g1', 'tagNumber': 'G-1'},
    ]);
    expect(offline.headers.value(offlineCacheHeader), '1');
    expect(cache.servingCached.value, isTrue);

    network.online = true;
    await dio.get('/workspaces/w1/animals');
    expect(cache.servingCached.value, isFalse, reason: 'a live answer ends "offline"');
  });

  test('the query is part of the key: another filter is a different copy', () async {
    final (dio, cache, network) = _build(['active']);
    await dio.get('/workspaces/w1/land', queryParameters: {'status': 'ACTIVE'});
    network.online = false;
    expect((await dio.get('/workspaces/w1/land', queryParameters: {'status': 'ACTIVE'})).data, ['active']);
    await expectLater(dio.get('/workspaces/w1/land', queryParameters: {'status': 'SOLD'}), throwsA(isA<DioException>()));
    expect(cache.servingCached.value, isTrue);
  });

  test('without a saved copy, or for anything else, the failure is shown as before', () async {
    final (dio, _, network) = _build(['x']);
    network.online = false;
    await expectLater(dio.get('/workspaces/w1/inventory'), throwsA(isA<DioException>()), reason: 'never read, nothing to show');
    network.online = true;
    await dio.get('/workspaces/w1/members');
    network.online = false;
    await expectLater(dio.get('/workspaces/w1/members'), throwsA(isA<DioException>()), reason: 'not a cached list');
    await expectLater(dio.post('/workspaces/w1/animals', data: {}), throwsA(isA<DioException>()), reason: 'writes are never answered from a copy');
  });

  test('a server answer (even an error) is never replaced by a saved copy', () async {
    final cache = OfflineReadCache(InMemoryTokenStorage());
    await cache.save(OfflineReadCache.keyFor('/workspaces/w1/accounts', {}), ['old']);
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test', validateStatus: (s) => s == 200))
      ..httpClientAdapter = _ForbiddenNetwork()
      ..interceptors.add(cache.interceptor);
    await expectLater(dio.get('/workspaces/w1/accounts'), throwsA(isA<DioException>().having((e) => e.response?.statusCode, 'status', 403)));
    expect(cache.servingCached.value, isFalse);
  });

  test('signing out forgets every saved copy', () async {
    final (dio, cache, network) = _build(['mine']);
    await dio.get('/workspaces/w1/accounts');
    await cache.clear();
    network.online = false;
    await expectLater(dio.get('/workspaces/w1/accounts'), throwsA(isA<DioException>()));
    expect(cache.servingCached.value, isFalse);
  });

  test('the oldest copies go first when there are too many', () async {
    final cache = OfflineReadCache(InMemoryTokenStorage());
    for (var i = 0; i < OfflineReadCache.maxEntries + 5; i++) {
      await cache.save(OfflineReadCache.keyFor('/workspaces/w1/animals/a$i', {}), ['a$i']);
    }
    expect(await cache.read(OfflineReadCache.keyFor('/workspaces/w1/animals/a0', {})), isNull);
    expect(await cache.read(OfflineReadCache.keyFor('/workspaces/w1/animals/a${OfflineReadCache.maxEntries + 4}', {})), ['a${OfflineReadCache.maxEntries + 4}']);
  });
}

class _ForbiddenNetwork implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancelFuture) async =>
      ResponseBody.fromString('{"message":"No permission"}', 403, headers: {
        Headers.contentTypeHeader: ['application/json'],
      });

  @override
  void close({bool force = false}) {}
}
