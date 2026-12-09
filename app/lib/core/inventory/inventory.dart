import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../accounting/accounting_controller.dart';
import '../api/api_client.dart';
import '../auth/auth_controller.dart';

class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.lowStockThreshold,
    this.notes,
  });

  final String id;
  final String name;
  final String category;
  final String quantity;
  final String unit;
  final String lowStockThreshold;
  final String? notes;

  factory InventoryItem.fromJson(Map<String, dynamic> json) => InventoryItem(
    id: json['id'] as String,
    name: json['name'] as String,
    category: json['category'] as String,
    quantity: json['quantity'] as String,
    unit: json['unit'] as String,
    lowStockThreshold: json['lowStockThreshold'] as String,
    notes: json['notes'] as String?,
  );
}

class InventoryRepository {
  InventoryRepository(this._apiClient);
  final ApiClient _apiClient;

  String _base(String workspaceId) => '/workspaces/$workspaceId/inventory';

  Future<List<InventoryItem>> list(String workspaceId) async {
    final response = await _apiClient.raw.get(_base(workspaceId));
    return (response.data as List).map((json) => InventoryItem.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<List<InventoryItem>> lowStock(String workspaceId) async {
    final response = await _apiClient.raw.get('${_base(workspaceId)}/low-stock');
    return (response.data as List).map((json) => InventoryItem.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<InventoryItem> create(String workspaceId, {required String name, required String category, required String quantity, required String unit, String? lowStockThreshold}) async {
    final response = await _apiClient.raw.post(
      _base(workspaceId),
      data: {'name': name, 'category': category, 'quantity': quantity, 'unit': unit, 'lowStockThreshold': ?lowStockThreshold},
    );
    return InventoryItem.fromJson(response.data as Map<String, dynamic>);
  }

  Future<InventoryItem> update(String workspaceId, String itemId, {String? quantity}) async {
    final response = await _apiClient.raw.patch('${_base(workspaceId)}/$itemId', data: {'quantity': ?quantity});
    return InventoryItem.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(String workspaceId, String itemId) async {
    await _apiClient.raw.delete('${_base(workspaceId)}/$itemId');
  }
}

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) => InventoryRepository(ref.watch(apiClientProvider)));

final inventoryListProvider = FutureProvider<List<InventoryItem>>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(inventoryRepositoryProvider).list(workspaceId);
});

final lowStockProvider = FutureProvider<List<InventoryItem>>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(inventoryRepositoryProvider).lowStock(workspaceId);
});
