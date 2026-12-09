import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../branding/branding.dart';

/// One of the workspace's pictures. Order of preference: the picture the owner
/// uploaded in Settings -> Logo & pictures, then the file shipped in
/// `assets/branding/`, then [fallback] — so a missing picture is a neat
/// placeholder, never a broken-image box.
class BrandImage extends ConsumerWidget {
  const BrandImage(this.fileName, {super.key, required this.fallback, this.fit = BoxFit.cover});

  final String fileName;
  final Widget fallback;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slot = BrandSlot.forAsset(fileName);
    final custom = slot == null ? null : ref.watch(brandPictureProvider(slot)).value;
    if (custom != null) return Image.memory(custom, fit: fit, gaplessPlayback: true, errorBuilder: (_, _, _) => fallback);
    return Image.asset('assets/branding/$fileName', fit: fit, errorBuilder: (_, _, _) => fallback);
  }
}
