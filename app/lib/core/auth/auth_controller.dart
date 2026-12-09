import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/api_client.dart';
import '../l10n/active_locale.dart';
import 'auth_models.dart';
import 'auth_repository.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient();
  // When the server rejects the stored session, go back to sign-in (or, in a
  // test build, sign in again) instead of leaving every screen on "Unauthorized".
  client.onSessionExpired = () => Future.microtask(() => ref.read(authControllerProvider.notifier).sessionExpired());
  return client;
});

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

/// Testing-phase convenience ONLY: the login screen never appears. Whenever
/// there is no valid session — fresh start, expired token, or logout — the app
/// signs in again with a fixed test account (see [AuthController._signedOut]).
/// Off by default: a normal build (including the real release APK for actual
/// farm use) requires login exactly as before, unchanged. Turn on with
/// `--dart-define=AUTO_TEST_LOGIN=true` at build time; just stop passing that
/// flag to put login back before any real deployment.
const kAutoTestLogin = bool.fromEnvironment('AUTO_TEST_LOGIN');
const _autoTestEmail = 'owner@tangentsmart.test';
const _autoTestPassword = 'TangentTest12345';

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    _restoreSession();
    return const AuthInitial();
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<void> _restoreSession() async {
    final hasSession = await _repository.hasActiveSession();
    if (!hasSession) {
      await _signedOut();
      return;
    }

    state = const AuthLoading();
    try {
      final profile = await _repository.fetchCurrentProfile();
      state = AuthAuthenticated(profile);
    } on DioException catch (error) {
      if (error.response == null) {
        // Server not reachable (down, offline): the stored session is still
        // fine. Keep the spinner and try again every 3 seconds instead of
        // signing the user out.
        await Future<void>.delayed(const Duration(seconds: 3));
        if (ref.mounted) await _restoreSession();
        return;
      }
      // Stored token is expired/invalid and the ApiClient's refresh
      // interceptor couldn't recover it — fall back to a clean login.
      await _repository.logout();
      await _signedOut();
    }
  }

  /// Where every "no valid session" path ends. A normal build shows the login
  /// screen. A test-mode build ([kAutoTestLogin]) signs in again instead, so
  /// the login screen never appears while the product is under test: while the
  /// server is unreachable it keeps retrying behind the loading spinner, and
  /// only if the server actively rejects the test account (so retrying cannot
  /// help) does it fall back to the real login screen with that error.
  Future<void> _signedOut() async {
    if (!kAutoTestLogin) {
      state = const AuthUnauthenticated();
      return;
    }
    state = const AuthLoading();
    while (true) {
      try {
        final result = await _repository.login(email: _autoTestEmail, password: _autoTestPassword);
        if (result is LoginSucceeded) {
          state = AuthAuthenticated(result.profile);
          return;
        }
        state = AuthUnauthenticated(errorMessage: currentL10n().authTestMfa);
        return;
      } on DioException catch (error) {
        if (error.response != null) {
          state = AuthUnauthenticated(errorMessage: _messageFor(error));
          return;
        }
        await Future<void>.delayed(const Duration(seconds: 3));
      }
    }
  }

  Future<bool> login({required String email, required String password}) async {
    state = const AuthLoading();
    try {
      final result = await _repository.login(email: email, password: password);
      switch (result) {
        case LoginSucceeded(:final profile):
          state = AuthAuthenticated(profile);
          return true;
        case LoginNeedsMfa(:final mfaToken):
          state = AuthMfaRequired(mfaToken);
          return true;
      }
    } on DioException catch (error) {
      if (kDebugMode && error.response == null) {
        // Test Mode - Offline Preview (debug builds only): the server cannot be
        // reached, so open the UI with a dummy profile. Never active in release.
        state = const AuthOfflinePreview(
          UserProfile(
            id: 'offline-preview',
            email: 'preview@chawli.test',
            fullName: 'Offline Preview',
            globalRole: 'USER',
            preferredLanguage: 'en',
            mfaEnabled: false,
          ),
        );
        return true;
      }
      state = AuthUnauthenticated(errorMessage: _messageFor(error));
      return false;
    }
  }

  Future<bool> completeMfaLogin(String code) async {
    final current = state;
    if (current is! AuthMfaRequired) return false;

    state = const AuthLoading();
    try {
      final profile = await _repository.completeMfaLogin(mfaToken: current.mfaToken, code: code);
      state = AuthAuthenticated(profile);
      return true;
    } on DioException catch (error) {
      state = AuthMfaRequired(current.mfaToken, errorMessage: _messageFor(error));
      return false;
    }
  }

  void cancelMfaChallenge() {
    state = const AuthUnauthenticated();
  }

  /// Re-fetches the profile without disturbing the UI with a loading state
  /// — used after an in-place account change (e.g. MFA enabled/disabled)
  /// where the user is already looking at an authenticated screen.
  Future<void> refreshProfile() async {
    if (state is! AuthAuthenticated) return;
    try {
      state = AuthAuthenticated(await _repository.fetchCurrentProfile());
    } on DioException {
      // Leave the stale profile in place rather than booting the user out
      // for a transient network error.
    }
  }

  /// The server no longer accepts the stored session.
  Future<void> sessionExpired() async {
    if (state is! AuthAuthenticated) return;
    await _signedOut();
  }

  Future<void> logout() async {
    await _repository.logout();
    await _signedOut();
  }

  String _messageFor(DioException error) {
    final data = error.response?.data;
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    if (error.type == DioExceptionType.connectionError || error.type == DioExceptionType.connectionTimeout) {
      return 'Could not reach the server. Check your connection and try again.';
    }
    return 'Login failed. Please try again.';
  }
}
