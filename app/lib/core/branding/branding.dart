import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/api_client.dart';
import '../auth/auth_controller.dart';
import '../workspace/workspace_controller.dart';
import '../workspace/workspace_models.dart';

/// The four pictures an owner can change in Settings -> Logo & pictures, and
/// how wide each is shrunk to before it is uploaded (the server keeps 1 MB max).
enum BrandSlot {
  logo('logo', 'logo.jpg', 512),
  hero('hero', 'hero.jpg', 1200),
  goat('goat', 'goat.jpg', 512),
  crops('crops', 'wheat.jpg', 512);

  const BrandSlot(this.apiName, this.assetFile, this.maxWidth);
  final String apiName;
  final String assetFile;
  final int maxWidth;

  static BrandSlot? forAsset(String file) {
    for (final slot in values) {
      if (slot.assetFile == file) return slot;
    }
    return null;
  }
}

class BrandingInfo {
  const BrandingInfo({this.monogram, this.slots = const {}});
  final String? monogram;

  /// slot api name -> when its custom picture last changed.
  final Map<String, DateTime> slots;

  bool has(BrandSlot slot) => slots.containsKey(slot.apiName);

  factory BrandingInfo.fromJson(Map<String, dynamic> json) => BrandingInfo(
    monogram: json['monogram'] as String?,
    slots: {
      for (final entry in (json['slots'] as Map<String, dynamic>? ?? const {}).entries)
        entry.key: DateTime.parse((entry.value as Map<String, dynamic>)['updatedAt'] as String),
    },
  );
}

class BrandingRepository {
  BrandingRepository(this._apiClient);
  final ApiClient _apiClient;

  String _base(String workspaceId) => '/workspaces/$workspaceId/branding';

  Future<BrandingInfo> overview(String workspaceId) async {
    final response = await _apiClient.raw.get(_base(workspaceId));
    return BrandingInfo.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Uint8List> picture(String workspaceId, BrandSlot slot) async {
    final response = await _apiClient.raw.get<List<int>>(
      '${_base(workspaceId)}/${slot.apiName}',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data!);
  }

  Future<void> upload(String workspaceId, BrandSlot slot, Uint8List bytes) async {
    await _apiClient.raw.post(
      '${_base(workspaceId)}/${slot.apiName}',
      data: FormData.fromMap({'file': MultipartFile.fromBytes(bytes, filename: '${slot.apiName}.png')}),
    );
  }

  Future<void> remove(String workspaceId, BrandSlot slot) async {
    await _apiClient.raw.delete('${_base(workspaceId)}/${slot.apiName}');
  }

  Future<void> setMonogram(String workspaceId, String monogram) async {
    await _apiClient.raw.put('${_base(workspaceId)}/monogram', data: {'monogram': monogram});
  }
}

final brandingRepositoryProvider = Provider<BrandingRepository>((ref) => BrandingRepository(ref.watch(apiClientProvider)));

/// Which pictures / monogram the selected workspace has set. Quietly empty
/// when signed out or while offline, so the built-in artwork shows instead.
final brandingProvider = FutureProvider<BrandingInfo>((ref) async {
  final state = ref.watch(workspaceControllerProvider);
  if (state is! WorkspaceSelected) return const BrandingInfo();
  try {
    return await ref.read(brandingRepositoryProvider).overview(state.workspace.id);
  } on DioException {
    return const BrandingInfo();
  }
});

/// The bytes of one custom picture, refetched whenever its `updatedAt` changes.
final brandPictureProvider = FutureProvider.family<Uint8List?, BrandSlot>((ref, slot) async {
  final info = await ref.watch(brandingProvider.future);
  if (!info.has(slot)) return null;
  final state = ref.read(workspaceControllerProvider);
  if (state is! WorkspaceSelected) return null;
  try {
    return await ref.read(brandingRepositoryProvider).picture(state.workspace.id, slot);
  } on DioException {
    return null;
  }
});

/// Thrown by [shrinkPicture] for a file that is not a readable picture.
class UnreadablePictureException implements Exception {}

/// Decodes any JPEG / PNG / WEBP and re-encodes it as a PNG no wider than
/// [maxWidth], so a phone photo fits the server's 1 MB limit without any
/// extra package.
Future<Uint8List> shrinkPicture(Uint8List source, int maxWidth) async {
  try {
    final probe = await ui.instantiateImageCodec(source);
    final width = (await probe.getNextFrame()).image.width;
    probe.dispose();
    final codec = await ui.instantiateImageCodec(source, targetWidth: width > maxWidth ? maxWidth : null);
    final image = (await codec.getNextFrame()).image;
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    codec.dispose();
    image.dispose();
    if (data == null) throw UnreadablePictureException();
    return data.buffer.asUint8List();
  } on UnreadablePictureException {
    rethrow;
  } catch (_) {
    throw UnreadablePictureException();
  }
}

/// After a change: reload the overview (and so every picture) everywhere.
void refreshBranding(WidgetRef ref) {
  ref.invalidate(brandingProvider);
  ref.invalidate(brandPictureProvider);
}
