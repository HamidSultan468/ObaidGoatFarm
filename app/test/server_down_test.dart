import 'package:app/core/api/api_client.dart';
import 'package:app/core/auth/auth_controller.dart';
import 'package:app/core/auth/auth_models.dart';
import 'package:app/core/auth/auth_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// A server that is down for the first [failures] calls, then answers.
class _FlakyAuthRepository extends AuthRepository {
  _FlakyAuthRepository(this.failures) : super(ApiClient(tokenStorage: InMemoryTokenStorage()));

  int failures;
  int profileCalls = 0;
  int logoutCalls = 0;

  @override
  Future<bool> hasActiveSession() async => true;

  @override
  Future<UserProfile> fetchCurrentProfile() async {
    profileCalls++;
    if (failures > 0) {
      failures--;
      throw DioException(requestOptions: RequestOptions(path: '/auth/me'), type: DioExceptionType.connectionError);
    }
    return const UserProfile(id: 'u1', email: 'a@b.c', fullName: 'A', globalRole: 'OWNER', preferredLanguage: 'en', mfaEnabled: false);
  }

  @override
  Future<void> logout() async => logoutCalls++;
}

void main() {
  test('server down at start-up: the session is kept, the app waits on the spinner and recovers by itself', () async {
    final repository = _FlakyAuthRepository(1);
    final container = ProviderContainer(overrides: [authRepositoryProvider.overrideWithValue(repository)]);
    addTearDown(container.dispose);
    container.listen(authControllerProvider, (_, _) {});

    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(container.read(authControllerProvider), isA<AuthLoading>(), reason: 'never the login screen while the server is unreachable');
    expect(repository.logoutCalls, 0, reason: 'a network failure must not discard the stored session');

    await Future<void>.delayed(const Duration(seconds: 3, milliseconds: 400));
    expect(container.read(authControllerProvider), isA<AuthAuthenticated>());
    expect(repository.profileCalls, 2);
  });
}
