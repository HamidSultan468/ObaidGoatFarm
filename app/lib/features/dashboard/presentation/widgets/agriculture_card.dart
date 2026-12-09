import 'package:flutter/material.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/crops/crops.dart';
import '../../../../core/farm/farm_format.dart';

/// Dashboard widget: real active-crop count and a short list, from the
/// Crops module — never fabricated.
class AgricultureCard extends ConsumerWidget {
  const AgricultureCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cropsAsync = ref.watch(cropsProvider('GROWING'));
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
                Icon(Icons.grass_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.navCrops, style: Theme.of(context).textTheme.titleMedium)),
                TextButton(onPressed: () => context.go('/land'), child: Text(l10n.viewAll)),
              ],
            ),
            const SizedBox(height: 8),
            cropsAsync.when(
              loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
              error: (error, _) => Text(l10n.couldNotLoadCrops, style: TextStyle(color: scheme.error)),
              data: (crops) {
                if (crops.isEmpty) {
                  return Text(l10n.noCropsGrowing);
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.agricultureGrowingCount(crops.length), style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 8),
                    for (final crop in crops.take(4))
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: const Icon(Icons.grass_rounded, size: 18),
                        title: Text(crop.name, overflow: TextOverflow.ellipsis),
                        subtitle: Text('${trimDecimal(crop.areaValue)} ${areaUnitLabel(l10n, crop.areaUnit)}${crop.landParcelName != null ? ' · ${crop.landParcelName}' : ''}'),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
