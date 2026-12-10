import 'package:dio/dio.dart';
import 'device_info.dart';
import 'token_storage.dart';
import 'offline_read_cache.dart';

/// Base URL for the NestJS backend. Overridden at build time with
/// `--dart-define=API_BASE_URL=https://...` for non-local environments.
const String _apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:3000',
);

const _accessTokenKey = 'tsm_access_token';
const _refreshTokenKey = 'tsm_refresh_token';

/// Wraps Dio with secure token storage and automatic access-token refresh.
/// This is the only HTTP client the app should use — every feature's data
/// layer goes through it so auth/session handling stays centralized.
class ApiClient {
  ApiClient({TokenStorage? tokenStorage}) : _tokenStorage = tokenStorage ?? SecureTokenStorage() {
    offlineCache = OfflineReadCache(_tokenStorage);
    _dio = Dio(BaseOptions(baseUrl: _apiBaseUrl, connectTimeout: const Duration(seconds: 15)));
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.read(_accessTokenKey);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          // Only meaningful on /auth/login and /auth/mfa/login (the backend
          // only reads them there, to enrich Settings > Active sessions with
          // a friendly name instead of a bare device id) — sent on every
          // request anyway, same as Authorization, to keep this simple.
          options.headers['X-Device-Id'] = await deviceId(_tokenStorage);
          options.headers['X-Device-Name'] = deviceName();
          options.headers['X-Device-Platform'] = devicePlatform();
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401 && !_isAuthEndpoint(error.requestOptions.path)) {
            final refreshed = await _tryRefresh();
            if (refreshed) {
              final retryResponse = await _dio.fetch(error.requestOptions);
              return handler.resolve(retryResponse);
            }
          }
          handler.next(error);
        },
      ),
    );
    // After the sign-in handling: a read that cannot reach the server is answered from the saved copy (D080).
    _dio.interceptors.add(offlineCache.interceptor);
  }

  /// Saved copies of the main lists for reading offline (D080).
  late final OfflineReadCache offlineCache;

  late final Dio _dio;
  final TokenStorage _tokenStorage;

  /// Called once when the server has genuinely rejected the stored session
  /// (refresh token expired or revoked), so the app can sign in again / show login.
  void Function()? onSessionExpired;

  /// The refresh in flight, shared by every request that gets a 401 at the
  /// same moment. Refresh tokens rotate: if two requests each refreshed with
  /// the same token, the second would be treated as token reuse and the whole
  /// session would be revoked.
  Future<bool>? _refreshing;

  Dio get raw => _dio;

  bool _isAuthEndpoint(String path) =>
      path.contains('/auth/login') || path.contains('/auth/refresh') || path.contains('/auth/register');

  Future<bool> _tryRefresh() => _refreshing ??= _refreshOnce().whenComplete(() => _refreshing = null);

  Future<bool> _refreshOnce() async {
    final refreshToken = await _tokenStorage.read(_refreshTokenKey);
    if (refreshToken == null) {
      return false;
    }

    try {
      final response = await _dio.post('/auth/refresh', data: {'refreshToken': refreshToken});
      await saveTokens(
        accessToken: response.data['accessToken'] as String,
        refreshToken: response.data['refreshToken'] as String,
      );
      return true;
    } on DioException catch (error) {
      // Only a real answer from the server ends the session. A network
      // failure (no response) keeps the tokens so the next request can retry.
      if (error.response != null) {
        await clearTokens();
        onSessionExpired?.call();
      }
      return false;
    }
  }

  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await _tokenStorage.write(_accessTokenKey, accessToken);
    await _tokenStorage.write(_refreshTokenKey, refreshToken);
  }

  Future<void> clearTokens() async {
    await _tokenStorage.delete(_accessTokenKey);
    await _tokenStorage.delete(_refreshTokenKey);
    // The next person on this device must never see this one's saved data.
    await offlineCache.clear();
  }

  Future<String?> readRefreshToken() => _tokenStorage.read(_refreshTokenKey);

  Future<bool> hasSession() async => await _tokenStorage.read(_accessTokenKey) != null;
}
