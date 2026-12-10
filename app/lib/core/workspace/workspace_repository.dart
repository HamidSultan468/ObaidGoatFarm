import '../api/api_client.dart';
import 'workspace_models.dart';

class WorkspaceRepository {
  WorkspaceRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<Workspace>> listMine() async {
    final response = await _apiClient.raw.get('/workspaces');
    return (response.data as List).map((json) => Workspace.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<Workspace> create({required String name}) async {
    final response = await _apiClient.raw.post('/workspaces', data: {'name': name});
    return Workspace.fromJson(response.data as Map<String, dynamic>);
  }

  /// OWNER/ADMIN only — renames a workspace (e.g. after a business renames itself).
  Future<Workspace> rename({required String workspaceId, required String name}) async {
    final response = await _apiClient.raw.patch('/workspaces/$workspaceId', data: {'name': name});
    return Workspace.fromJson(response.data as Map<String, dynamic>);
  }

  /// `role` is one of ADMIN/MANAGER/STAFF/VIEWER — enforced server-side; a
  /// caller without OWNER/ADMIN in this workspace will get a real 403.
  Future<void> inviteMember({required String workspaceId, required String email, required String role}) async {
    await _apiClient.raw.post('/workspaces/$workspaceId/members', data: {'email': email, 'role': role});
  }

  /// Every active member — the "Staff" tab's data. Any active member may view.
  Future<List<WorkspaceMember>> listMembers(String workspaceId) async {
    final response = await _apiClient.raw.get('/workspaces/$workspaceId/members');
    return (response.data as List).map((json) => WorkspaceMember.fromJson(json as Map<String, dynamic>)).toList();
  }

  /// `role` is one of ADMIN/MANAGER/STAFF/VIEWER — OWNER is never assignable here.
  Future<void> setMemberRole({required String workspaceId, required String membershipId, required String role}) async {
    await _apiClient.raw.patch('/workspaces/$workspaceId/members/$membershipId/role', data: {'role': role});
  }

  /// Per-member feature switches (D079): the features turned off for this member.
  Future<void> setMemberPermissions({required String workspaceId, required String membershipId, required List<String> deniedFeatures}) async {
    await _apiClient.raw.patch('/workspaces/$workspaceId/members/$membershipId/permissions', data: {'deniedFeatures': deniedFeatures});
  }

  /// Deactivates the membership (never a hard delete — their history is preserved).
  Future<void> removeMember({required String workspaceId, required String membershipId}) async {
    await _apiClient.raw.delete('/workspaces/$workspaceId/members/$membershipId');
  }
}
