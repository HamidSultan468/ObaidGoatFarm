import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../accounting/accounting_controller.dart';
import '../api/api_client.dart';
import '../auth/auth_controller.dart';

class MilkRecord {
  const MilkRecord({required this.id, required this.animalId, required this.recordDate, required this.quantityL, this.animalLabel, this.notes});

  final String id;
  final String animalId;
  final String? animalLabel;
  final DateTime recordDate;
  final String quantityL;
  final String? notes;

  factory MilkRecord.fromJson(Map<String, dynamic> json) {
    final animal = json['animal'] as Map<String, dynamic>?;
    final tag = animal?['tagNumber'] as String?;
    final name = animal?['name'] as String?;
    return MilkRecord(
      id: json['id'] as String,
      animalId: json['animalId'] as String,
      animalLabel: tag == null ? null : (name == null || name.isEmpty ? tag : '$tag · $name'),
      recordDate: DateTime.parse(json['recordDate'] as String),
      quantityL: json['quantityL'] as String,
      notes: json['notes'] as String?,
    );
  }
}

class MilkSummary {
  const MilkSummary({required this.totalLiters, required this.averagePerDay, required this.recordCount, required this.dayCount});
  final String totalLiters;
  final String averagePerDay;
  final int recordCount;
  final int dayCount;

  factory MilkSummary.fromJson(Map<String, dynamic> json) => MilkSummary(
    totalLiters: json['totalLiters'] as String,
    averagePerDay: json['averagePerDay'] as String,
    recordCount: json['recordCount'] as int,
    dayCount: json['dayCount'] as int,
  );
}

class MilkRecordsRepository {
  MilkRecordsRepository(this._apiClient);
  final ApiClient _apiClient;

  String _base(String workspaceId) => '/workspaces/$workspaceId/milk-records';

  Future<List<MilkRecord>> list(String workspaceId, {String? animalId}) async {
    final response = await _apiClient.raw.get(_base(workspaceId), queryParameters: {'animalId': ?animalId});
    return (response.data as List).map((json) => MilkRecord.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<MilkSummary> summary(String workspaceId, {int days = 30}) async {
    final response = await _apiClient.raw.get('${_base(workspaceId)}/summary', queryParameters: {'days': '$days'});
    return MilkSummary.fromJson(response.data as Map<String, dynamic>);
  }

  Future<MilkRecord> create(String workspaceId, {required String animalId, required DateTime recordDate, required String quantityL, String? notes}) async {
    final response = await _apiClient.raw.post(
      _base(workspaceId),
      data: {'animalId': animalId, 'recordDate': recordDate.toUtc().toIso8601String(), 'quantityL': quantityL, 'notes': ?notes},
    );
    return MilkRecord.fromJson(response.data as Map<String, dynamic>);
  }

  /// Corrects a record. An empty [notes] clears the notes (the server treats '' as "no notes").
  Future<MilkRecord> update(String workspaceId, String recordId, {required String animalId, required DateTime recordDate, required String quantityL, String notes = ''}) async {
    final response = await _apiClient.raw.patch(
      '${_base(workspaceId)}/$recordId',
      data: {'animalId': animalId, 'recordDate': recordDate.toUtc().toIso8601String(), 'quantityL': quantityL, 'notes': notes},
    );
    return MilkRecord.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(String workspaceId, String recordId) async {
    await _apiClient.raw.delete('${_base(workspaceId)}/$recordId');
  }
}

final milkRecordsRepositoryProvider = Provider<MilkRecordsRepository>(
  (ref) => MilkRecordsRepository(ref.watch(apiClientProvider)),
);

final milkSummaryProvider = FutureProvider<MilkSummary>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(milkRecordsRepositoryProvider).summary(workspaceId);
});

final milkRecordsProvider = FutureProvider.family<List<MilkRecord>, String?>((ref, animalId) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(milkRecordsRepositoryProvider).list(workspaceId, animalId: animalId);
});
