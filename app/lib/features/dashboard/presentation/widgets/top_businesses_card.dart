import 'package:flutter/material.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/l10n_context.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/farm/farm_format.dart';
import '../../../../core/farming_tips/farming_tips.dart';

String _categoryLabel(AppLocalizations l, String category) => switch (category) {
  'GOAT_FARM' => l.navGoatFarm,
  'DAIRY_FARM' => l.catDairyFarm,
  'AGRICULTURE' => l.navCrops,
  _ => humanizeEnum(category),
};
const _categoryIcons = {'GOAT_FARM': Icons.pets_rounded, 'DAIRY_FARM': Icons.water_drop_rounded, 'AGRICULTURE': Icons.agriculture_rounded};

/// Dashboard widget: up to 3 cards, one per farming category, showing the
/// newest admin-curated tip for each. Content comes entirely from the
/// backend CMS (`FarmingTip`) — never hardcoded, never fetched live from the
/// internet; an admin enters/updates it from the management screen.
class TopBusinessesCard extends ConsumerWidget {
  const TopBusinessesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tipsAsync = ref.watch(topThreeFarmingTipsProvider);
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.public_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.topBusinessesTitle, style: Theme.of(context).textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 12),
            tipsAsync.when(
              loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
              error: (error, _) => Text(l10n.couldNotLoadTips, style: TextStyle(color: scheme.error)),
              data: (tips) {
                if (tips.isEmpty) {
                  return Text(l10n.noTipsYet);
                }
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth > 700;
                    final cards = [for (final tip in tips) _TipCard(tip: tip)];
                    if (!wide) return Column(children: cards);
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [for (final c in cards) Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: c))],
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.tip});
  final FarmingTip tip;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Theme.of(context).dividerColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (tip.imageUrl != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
              child: Image.network(
                tip.imageUrl!,
                height: 110,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(height: 110, color: Theme.of(context).colorScheme.surfaceContainerHighest),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(_categoryIcons[tip.category] ?? Icons.agriculture_rounded, size: 16, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 6),
                    Text(_categoryLabel(context.l10n, tip.category), style: Theme.of(context).textTheme.labelMedium),
                  ],
                ),
                const SizedBox(height: 6),
                Text(tip.title, style: Theme.of(context).textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(tip.body, style: Theme.of(context).textTheme.bodySmall, maxLines: 3, overflow: TextOverflow.ellipsis),
                if (tip.readMoreUrl != null) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => launchUrl(Uri.parse(tip.readMoreUrl!), mode: LaunchMode.externalApplication),
                      child: Text(context.l10n.readMore),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
