import '../api/api_client.dart';
import 'dashboard_layout_models.dart';

class DashboardLayoutRepository {
  DashboardLayoutRepository(this._apiClient);
  final ApiClient _apiClient;

  String _base(String workspaceId) => '/workspaces/$workspaceId/dashboard-layout';

  Future<List<DashboardLayoutItem>> getLayout(String workspaceId) async {
    final response = await _apiClient.raw.get(_base(workspaceId));
    return (response.data as List).map((json) => DashboardLayoutItem.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<List<DashboardLayoutItem>> saveLayout(String workspaceId, List<DashboardLayoutItem> items) async {
    final response = await _apiClient.raw.post(_base(workspaceId), data: {'items': items.map((i) => i.toJson()).toList()});
    return (response.data as List).map((json) => DashboardLayoutItem.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<List<DashboardLayoutItem>> resetLayout(String workspaceId) async {
    final response = await _apiClient.raw.post('${_base(workspaceId)}/reset');
    return (response.data as List).map((json) => DashboardLayoutItem.fromJson(json as Map<String, dynamic>)).toList();
  }

  /// OWNER only.
  Future<void> setWorkspaceDefault(String workspaceId, List<DashboardLayoutItem> items) async {
    await _apiClient.raw.put('${_base(workspaceId)}/default', data: {'items': items.map((i) => i.toJson()).toList()});
  }
}
