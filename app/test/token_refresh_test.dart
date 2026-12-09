import 'dart:convert';
import 'dart:typed_data';

import 'package:app/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// A tiny server: `/data` answers 401 until it has seen the refreshed access
/// token; `/auth/refresh` rotates the refresh token and revokes the old one,
/// exactly like the backend (a second use of a revoked token is a 401).
class _RotatingServer implements HttpClientAdapter {
  int refreshCalls = 0;
  String validRefresh = 'refresh-1';
  String validAccess = 'access-2';

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(jsonEncode(body), status, headers: {
    Headers.contentTypeHeader: ['application/json'],
  });

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    if (options.path == '/auth/refresh') {
      refreshCalls++;
      await Future<void>.delayed(const Duration(milliseconds: 50)); // a real network round trip
      final sent = (options.data as Map)['refreshToken'];
      if (sent != validRefresh) return _json(401, {'message': 'Refresh token is invalid or expired'});
      validRefresh = 'refresh-2'; // rotate: the token just used is now revoked
      return _json(200, {'accessToken': validAccess, 'refreshToken': validRefresh});
    }
    final authorized = options.headers['Authorization'] == 'Bearer $validAccess';
    return authorized ? _json(200, {'ok': true}) : _json(401, {'message': 'Unauthorized'});
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('parallel requests with an expired access token share ONE refresh and all succeed', () async {
    final storage = InMemoryTokenStorage();
    await storage.write('tsm_access_token', 'access-1-expired');
    await storage.write('tsm_refresh_token', 'refresh-1');
    final client = ApiClient(tokenStorage: storage);
    final server = _RotatingServer();
    client.raw.httpClientAdapter = server;
    var expired = 0;
    client.onSessionExpired = () => expired++;

    final responses = await Future.wait([for (var i = 0; i < 6; i++) client.raw.get('/data')]);

    expect(responses.every((r) => r.statusCode == 200), isTrue);
    expect(server.refreshCalls, 1, reason: 'a second refresh with the rotated token would revoke the session');
    expect(expired, 0);
    expect(await client.readRefreshToken(), 'refresh-2');
  });

  test('a refresh the server rejects ends the session once and tells the app', () async {
    final storage = InMemoryTokenStorage();
    await storage.write('tsm_access_token', 'old');
    await storage.write('tsm_refresh_token', 'revoked-token');
    final client = ApiClient(tokenStorage: storage);
    client.raw.httpClientAdapter = _RotatingServer();
    var expired = 0;
    client.onSessionExpired = () => expired++;

    await expectLater(client.raw.get('/data'), throwsA(isA<DioException>()));
    expect(expired, 1);
    expect(await client.hasSession(), isFalse);
  });

  test('a network failure while refreshing keeps the tokens so the next request can retry', () async {
    final storage = InMemoryTokenStorage();
    await storage.write('tsm_access_token', 'old');
    await storage.write('tsm_refresh_token', 'refresh-1');
    final client = ApiClient(tokenStorage: storage);
    client.raw.httpClientAdapter = _OfflineAfterFirstCall();
    var expired = 0;
    client.onSessionExpired = () => expired++;

    await expectLater(client.raw.get('/data'), throwsA(isA<DioException>()));
    expect(expired, 0);
    expect(await client.readRefreshToken(), 'refresh-1');
  });
}

/// `/data` says 401; the refresh call cannot reach the server.
class _OfflineAfterFirstCall implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    if (options.path == '/auth/refresh') {
      throw DioException(requestOptions: options, type: DioExceptionType.connectionError);
    }
    return ResponseBody.fromString('{"message":"Unauthorized"}', 401, headers: {
      Headers.contentTypeHeader: ['application/json'],
    });
  }

  @override
  void close({bool force = false}) {}
}
