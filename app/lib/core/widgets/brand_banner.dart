import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../branding/branding.dart';
import '../theme/chawli_theme.dart';

/// The workspace's own picture for [slot] (uploaded in Settings -> Logo &
/// pictures), shown as a rounded banner with a thin gold edge. While no
/// picture has been uploaded, or while it loads, nothing is drawn and no
/// space is taken, so a screen without a picture looks exactly as before.
class BrandBanner extends ConsumerWidget {
  const BrandBanner({super.key, required this.slot, this.height = 120, this.radius = 14, this.semanticLabel});

  final BrandSlot slot;
  final double height;
  final double radius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref.watch(brandPictureProvider(slot)).value;
    if (bytes == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Semantics(
        image: true,
        label: semanticLabel,
        child: Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: ChawliColors.gold.withValues(alpha: 0.6), width: 1.2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius - 1),
            child: Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, _, _) => const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }
}

/// The Home banner (Settings -> Logo & pictures -> Banner): the picture fills
/// the header strip behind the coin, title and buttons, under a dark veil so
/// the gold lettering stays readable. Nothing is drawn without a picture.
/// Place it as the first child of a [Stack].
class HomeBannerBackdrop extends ConsumerWidget {
  const HomeBannerBackdrop({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref.watch(brandPictureProvider(BrandSlot.hero)).value;
    if (bytes == null) return const SizedBox.shrink();
    return Positioned(
      left: 8,
      right: 8,
      top: 0,
      bottom: 0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ChawliColors.gold.withValues(alpha: 0.55), width: 1.2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, _, _) => const SizedBox.shrink()),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.black.withValues(alpha: 0.72), Colors.black.withValues(alpha: 0.35)]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
