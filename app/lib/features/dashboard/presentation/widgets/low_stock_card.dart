import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_context.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/farm/farm_format.dart';
import '../../../../core/inventory/inventory.dart';

/// Dashboard widget: real inventory items at or below their configured
/// low-stock threshold — never a fabricated alert.
class LowStockCard extends ConsumerWidget {
  const LowStockCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lowStockAsync = ref.watch(lowStockProvider);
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
                Icon(Icons.inventory_2_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.navInventory, style: Theme.of(context).textTheme.titleMedium)),
                TextButton(onPressed: () => context.go('/inventory'), child: Text(l10n.viewAll)),
              ],
            ),
            const SizedBox(height: 8),
            lowStockAsync.when(
              loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
              error: (error, _) => Text(l10n.couldNotLoadInventory, style: TextStyle(color: scheme.error)),
              data: (items) {
                if (items.isEmpty) {
                  return Text(l10n.allStockHealthy);
                }
                return Column(
                  children: [
                    for (final item in items.take(5))
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: Icon(Icons.warning_amber_rounded, color: scheme.error, size: 18),
                        title: Text(l10n.lowStockItemLow(item.name), overflow: TextOverflow.ellipsis),
                        subtitle: Text(l10n.lowStockSubtitle(trimDecimal(item.quantity), item.unit, trimDecimal(item.lowStockThreshold))),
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
