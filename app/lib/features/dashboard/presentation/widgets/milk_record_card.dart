import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_context.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/milk_records/milk_records.dart';

/// Dashboard widget: real milk-yield summary (total + average per day) over
/// the last 30 days, from `MilkRecord` rows — never a fabricated figure.
class MilkRecordCard extends ConsumerWidget {
  const MilkRecordCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(milkSummaryProvider);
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
                Icon(Icons.water_drop_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.summaryMilkRecord, style: Theme.of(context).textTheme.titleMedium)),
                TextButton(onPressed: () => context.go('/milk-records'), child: Text(l10n.viewAll)),
              ],
            ),
            const SizedBox(height: 8),
            summaryAsync.when(
              loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
              error: (error, _) => Text(l10n.couldNotLoadMilkRecords, style: TextStyle(color: scheme.error)),
              data: (summary) {
                if (summary.recordCount == 0) {
                  return Text(l10n.noMilkRecords30d);
                }
                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.litersValue(summary.averagePerDay.toString()), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                          Text(l10n.milkAvgPerDay, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.litersValue(summary.totalLiters.toString()), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                          Text(l10n.milkTotal30d, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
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
