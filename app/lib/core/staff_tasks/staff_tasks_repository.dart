import '../api/api_client.dart';
import 'staff_task_models.dart';

class StaffTasksRepository {
  StaffTasksRepository(this._apiClient);
  final ApiClient _apiClient;

  String _base(String workspaceId) => '/workspaces/$workspaceId/staff-tasks';

  Future<List<StaffTask>> list(String workspaceId, {String? status, String? search}) async {
    final response = await _apiClient.raw.get(
      _base(workspaceId),
      queryParameters: {'status': ?status, if (search != null && search.isNotEmpty) 'search': search},
    );
    return (response.data as List).map((json) => StaffTask.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<StaffTask> create(
    String workspaceId, {
    required String title,
    String? description,
    required String assignedToUserId,
    required String priority,
    required String module,
    required DateTime dueAt,
  }) async {
    final response = await _apiClient.raw.post(
      _base(workspaceId),
      data: {
        'title': title,
        'description': ?description,
        'assignedToUserId': assignedToUserId,
        'priority': priority,
        'module': module,
        'dueAt': dueAt.toUtc().toIso8601String(),
      },
    );
    return StaffTask.fromJson(response.data as Map<String, dynamic>);
  }

  /// OWNER/ADMIN full edit — any subset of fields, including reassigning or forcing the status.
  Future<StaffTask> update(
    String workspaceId,
    String taskId, {
    String? title,
    String? description,
    String? assignedToUserId,
    String? priority,
    String? module,
    DateTime? dueAt,
    String? status,
  }) async {
    final response = await _apiClient.raw.patch(
      '${_base(workspaceId)}/$taskId',
      data: {
        'title': ?title,
        'description': ?description,
        'assignedToUserId': ?assignedToUserId,
        'priority': ?priority,
        'module': ?module,
        'dueAt': ?dueAt?.toUtc().toIso8601String(),
        'status': ?status,
      },
    );
    return StaffTask.fromJson(response.data as Map<String, dynamic>);
  }

  /// The assignee's own status control — forward-only, enforced server-side.
  Future<StaffTask> updateStatus(String workspaceId, String taskId, String status) async {
    final response = await _apiClient.raw.patch('${_base(workspaceId)}/$taskId/status', data: {'status': status});
    return StaffTask.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(String workspaceId, String taskId) async {
    await _apiClient.raw.delete('${_base(workspaceId)}/$taskId');
  }
}
