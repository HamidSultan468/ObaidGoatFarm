import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../accounting/accounting_controller.dart';
import '../api/api_client.dart';
import '../auth/auth_controller.dart';

const cropStatuses = ['PLANTED', 'GROWING', 'HARVESTED', 'FAILED'];

class Crop {
  const Crop({
    required this.id,
    required this.name,
    required this.areaValue,
    required this.areaUnit,
    required this.status,
    this.landParcelId,
    this.landParcelName,
    this.plantedDate,
    this.expectedHarvestDate,
    this.harvestedDate,
    this.yieldQuantity,
    this.yieldUnit,
    this.notes,
  });

  final String id;
  final String name;
  final String? landParcelId;
  final String? landParcelName;
  final String areaValue;
  final String areaUnit;
  final String status;
  final DateTime? plantedDate;
  final DateTime? expectedHarvestDate;
  final DateTime? harvestedDate;
  final String? yieldQuantity;
  final String? yieldUnit;
  final String? notes;

  factory Crop.fromJson(Map<String, dynamic> json) {
    final parcel = json['landParcel'] as Map<String, dynamic>?;
    return Crop(
      id: json['id'] as String,
      name: json['name'] as String,
      landParcelId: parcel?['id'] as String?,
      landParcelName: parcel?['name'] as String?,
      areaValue: json['areaValue'] as String,
      areaUnit: json['areaUnit'] as String,
      status: json['status'] as String,
      plantedDate: json['plantedDate'] != null ? DateTime.parse(json['plantedDate'] as String) : null,
      expectedHarvestDate: json['expectedHarvestDate'] != null ? DateTime.parse(json['expectedHarvestDate'] as String) : null,
      harvestedDate: json['harvestedDate'] != null ? DateTime.parse(json['harvestedDate'] as String) : null,
      yieldQuantity: json['yieldQuantity'] as String?,
      yieldUnit: json['yieldUnit'] as String?,
      notes: json['notes'] as String?,
    );
  }
}

class CropsRepository {
  CropsRepository(this._apiClient);
  final ApiClient _apiClient;

  String _base(String workspaceId) => '/workspaces/$workspaceId/crops';

  Future<List<Crop>> list(String workspaceId, {String? status}) async {
    final response = await _apiClient.raw.get(_base(workspaceId), queryParameters: {'status': ?status});
    return (response.data as List).map((json) => Crop.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<({int activeCount})> summary(String workspaceId) async {
    final response = await _apiClient.raw.get('${_base(workspaceId)}/summary');
    return (activeCount: response.data['activeCount'] as int);
  }

  Future<Crop> create(
    String workspaceId, {
    required String name,
    String? landParcelId,
    required String areaValue,
    required String areaUnit,
    String status = 'PLANTED',
    DateTime? plantedDate,
    DateTime? expectedHarvestDate,
  }) async {
    final response = await _apiClient.raw.post(
      _base(workspaceId),
      data: {
        'name': name,
        'landParcelId': ?landParcelId,
        'areaValue': areaValue,
        'areaUnit': areaUnit,
        'status': status,
        'plantedDate': ?plantedDate?.toUtc().toIso8601String(),
        'expectedHarvestDate': ?expectedHarvestDate?.toUtc().toIso8601String(),
      },
    );
    return Crop.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Crop> update(String workspaceId, String cropId, {String? status, DateTime? harvestedDate, String? yieldQuantity, String? yieldUnit}) async {
    final response = await _apiClient.raw.patch(
      '${_base(workspaceId)}/$cropId',
      data: {'status': ?status, 'harvestedDate': ?harvestedDate?.toUtc().toIso8601String(), 'yieldQuantity': ?yieldQuantity, 'yieldUnit': ?yieldUnit},
    );
    return Crop.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(String workspaceId, String cropId) async {
    await _apiClient.raw.delete('${_base(workspaceId)}/$cropId');
  }
}

final cropsRepositoryProvider = Provider<CropsRepository>((ref) => CropsRepository(ref.watch(apiClientProvider)));

final cropsProvider = FutureProvider.family<List<Crop>, String?>((ref, status) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(cropsRepositoryProvider).list(workspaceId, status: status);
});

final cropsSummaryProvider = FutureProvider<({int activeCount})>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(cropsRepositoryProvider).summary(workspaceId);
});
