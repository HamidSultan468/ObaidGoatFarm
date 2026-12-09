import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../accounting/accounting_controller.dart';
import '../api/api_client.dart';
import '../auth/auth_controller.dart';

class FeatureFlagsRepository {
  FeatureFlagsRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<Map<String, bool>> list(String workspaceId) async {
    final response = await _apiClient.raw.get('/workspaces/$workspaceId/feature-flags');
    final flags = (response.data as List).cast<Map<String, dynamic>>();
    return {for (final f in flags) f['key'] as String: f['enabled'] as bool};
  }
}

final featureFlagsRepositoryProvider = Provider<FeatureFlagsRepository>((ref) => FeatureFlagsRepository(ref.watch(apiClientProvider)));

/// A `{flagKey: enabled}` map for the current workspace. Unknown keys default
/// to enabled (`[key] != false`) — the app never breaks over a flag it
/// doesn't recognize yet, including before this first loads.
final featureFlagsProvider = FutureProvider<Map<String, bool>>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(featureFlagsRepositoryProvider).list(workspaceId);
});

/// True unless a flag explicitly loaded as `false` — so a still-loading or
/// errored flags fetch never hides a module by accident.
bool isFeatureEnabled(WidgetRef ref, String key) {
  final flags = ref.watch(featureFlagsProvider).value;
  return flags?[key] != false;
}
