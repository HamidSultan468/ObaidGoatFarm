import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../accounting/accounting_controller.dart';
import '../api/api_client.dart';
import '../auth/auth_controller.dart';

class SavedReport {
  const SavedReport({required this.id, required this.name, required this.reportType, required this.params, required this.createdAt});

  factory SavedReport.fromJson(Map<String, dynamic> json) => SavedReport(
    id: json['id'] as String,
    name: json['name'] as String,
    reportType: json['reportType'] as String,
    params: Map<String, dynamic>.from(json['params'] as Map),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  final String id;
  final String name;
  final String reportType;
  final Map<String, dynamic> params;
  final DateTime createdAt;
}

class SavedReportsRepository {
  SavedReportsRepository(this._apiClient);
  final ApiClient _apiClient;

  String _base(String workspaceId) => '/workspaces/$workspaceId/saved-reports';

  Future<List<SavedReport>> list(String workspaceId) async {
    final response = await _apiClient.raw.get(_base(workspaceId));
    return (response.data as List).map((json) => SavedReport.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<void> create(String workspaceId, {required String name, required String reportType, required Map<String, String> params}) async {
    await _apiClient.raw.post(_base(workspaceId), data: {'name': name, 'reportType': reportType, 'params': params});
  }

  Future<void> delete(String workspaceId, String id) async {
    await _apiClient.raw.delete('${_base(workspaceId)}/$id');
  }
}

final savedReportsRepositoryProvider = Provider<SavedReportsRepository>((ref) => SavedReportsRepository(ref.watch(apiClientProvider)));

final savedReportsProvider = FutureProvider<List<SavedReport>>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(savedReportsRepositoryProvider).list(workspaceId);
});
