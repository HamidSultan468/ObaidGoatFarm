import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../accounting/accounting_controller.dart';
import '../api/api_client.dart';
import '../auth/auth_controller.dart';

const tipCategories = ['GOAT_FARM', 'DAIRY_FARM', 'AGRICULTURE'];

class FarmingTip {
  const FarmingTip({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.isActive,
    required this.createdAt,
    this.imageUrl,
    this.readMoreUrl,
  });

  final String id;
  final String category;
  final String title;
  final String body;
  final String? imageUrl;
  final String? readMoreUrl;
  final bool isActive;
  final DateTime createdAt;

  factory FarmingTip.fromJson(Map<String, dynamic> json) => FarmingTip(
    id: json['id'] as String,
    category: json['category'] as String,
    title: json['title'] as String,
    body: json['body'] as String,
    imageUrl: json['imageUrl'] as String?,
    readMoreUrl: json['readMoreUrl'] as String?,
    isActive: json['isActive'] as bool,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

class FarmingTipsRepository {
  FarmingTipsRepository(this._apiClient);
  final ApiClient _apiClient;

  String _base(String workspaceId) => '/workspaces/$workspaceId/farming-tips';

  /// The dashboard's 3 cards.
  Future<List<FarmingTip>> topThree(String workspaceId) async {
    final response = await _apiClient.raw.get('${_base(workspaceId)}/top-three');
    return (response.data as List).map((json) => FarmingTip.fromJson(json as Map<String, dynamic>)).toList();
  }

  /// OWNER/ADMIN management list — every tip, active or not.
  Future<List<FarmingTip>> list(String workspaceId) async {
    final response = await _apiClient.raw.get(_base(workspaceId));
    return (response.data as List).map((json) => FarmingTip.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<FarmingTip> create(
    String workspaceId, {
    required String category,
    required String title,
    required String body,
    String? imageUrl,
    String? readMoreUrl,
  }) async {
    final response = await _apiClient.raw.post(
      _base(workspaceId),
      data: {'category': category, 'title': title, 'body': body, 'imageUrl': ?imageUrl, 'readMoreUrl': ?readMoreUrl},
    );
    return FarmingTip.fromJson(response.data as Map<String, dynamic>);
  }

  Future<FarmingTip> update(
    String workspaceId,
    String tipId, {
    String? title,
    String? body,
    String? imageUrl,
    String? readMoreUrl,
    bool? isActive,
  }) async {
    final response = await _apiClient.raw.patch(
      '${_base(workspaceId)}/$tipId',
      data: {'title': ?title, 'body': ?body, 'imageUrl': ?imageUrl, 'readMoreUrl': ?readMoreUrl, 'isActive': ?isActive},
    );
    return FarmingTip.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(String workspaceId, String tipId) async {
    await _apiClient.raw.delete('${_base(workspaceId)}/$tipId');
  }
}

final farmingTipsRepositoryProvider = Provider<FarmingTipsRepository>(
  (ref) => FarmingTipsRepository(ref.watch(apiClientProvider)),
);

final topThreeFarmingTipsProvider = FutureProvider<List<FarmingTip>>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(farmingTipsRepositoryProvider).topThree(workspaceId);
});

final farmingTipsManagementProvider = FutureProvider<List<FarmingTip>>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(farmingTipsRepositoryProvider).list(workspaceId);
});

void invalidateFarmingTips(WidgetRef ref) {
  ref.invalidate(topThreeFarmingTipsProvider);
  ref.invalidate(farmingTipsManagementProvider);
}
