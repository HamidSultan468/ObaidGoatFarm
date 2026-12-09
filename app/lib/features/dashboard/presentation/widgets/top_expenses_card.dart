import 'package:fl_chart/fl_chart.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/analytics/analytics_controller.dart';

const _sliceColors = [Color(0xFF2F6FED), Color(0xFFE5484D), Color(0xFF22A559), Color(0xFFF59E0B), Color(0xFF8B5CF6), Color(0xFF14B8A6)];

double _toDouble(dynamic value) => double.tryParse(value?.toString() ?? '') ?? 0;

/// Dashboard widget: a donut chart of this period's expense categories —
/// the same `financial-summary` report data `FinancialReportCard` already
/// fetches (`result.data.profitAndLoss.expenses`), just visualized
/// differently. Never fabricated.
class TopExpensesCard extends ConsumerWidget {
  const TopExpensesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultAsync = ref.watch(dashboardFinancialOverviewProvider);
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
                Icon(Icons.pie_chart_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.topExpensesTitle, style: Theme.of(context).textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 8),
            resultAsync.when(
              loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
              error: (error, _) => Text(l10n.couldNotLoadExpenses, style: TextStyle(color: scheme.error)),
              data: (result) {
                final pnl = result.data['profitAndLoss'] as Map<String, dynamic>?;
                final expenses = ((pnl?['expenses'] as List?) ?? const []).cast<Map<String, dynamic>>();
                final sorted = [...expenses]..sort((a, b) => _toDouble(b['amount']).compareTo(_toDouble(a['amount'])));
                final top = sorted.where((e) => _toDouble(e['amount']) > 0).take(_sliceColors.length).toList();
                if (top.isEmpty) {
                  return Text(l10n.noExpensesPeriod);
                }
                final total = top.fold<double>(0, (sum, e) => sum + _toDouble(e['amount']));
                return Row(
                  children: [
                    SizedBox(
                      height: 120,
                      width: 120,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 32,
                          sections: [
                            for (var i = 0; i < top.length; i++)
                              PieChartSectionData(value: _toDouble(top[i]['amount']), color: _sliceColors[i % _sliceColors.length], showTitle: false, radius: 24),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < top.length; i++)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                children: [
                                  Container(width: 10, height: 10, decoration: BoxDecoration(color: _sliceColors[i % _sliceColors.length], shape: BoxShape.circle)),
                                  const SizedBox(width: 6),
                                  Expanded(child: Text(accountNameLabel(l10n, top[i]['name']?.toString() ?? ''), overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall)),
                                  Text(
                                    total > 0 ? '${(_toDouble(top[i]['amount']) / total * 100).round()}%' : '—',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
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
