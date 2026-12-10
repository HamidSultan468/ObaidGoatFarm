import 'package:flutter/material.dart';
import '../../../accounts/presentation/widgets/record_transaction_dialog.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/l10n_context.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accounting/money_format.dart';
import '../../../../core/analytics/analytics_controller.dart';
import '../../../../core/theme/app_brand_colors.dart';
import '../../../../core/widgets/monthly_trend_chart.dart';

String _periodLabel(AppLocalizations l, DashboardTrendPeriod p) => switch (p) {
  DashboardTrendPeriod.thisMonth => l.periodThisMonth,
  DashboardTrendPeriod.last3Months => l.periodLast3Months,
  DashboardTrendPeriod.thisYear => l.periodThisYear,
};

/// Real income/expense/profit trend (the same financial-summary report the
/// Reports screen uses) plus a "Tips" strip of insights computed
/// from that same real data (highest category, period-over-period change —
/// see [_computeTips]; nothing here is fabricated or hardcoded). Shown only
/// to members whose role may view financial reports (see
/// `dashboardFinancialOverviewProvider`'s doc).
class FinancialReportCard extends ConsumerWidget {
  const FinancialReportCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(dashboardTrendPeriodProvider);
    final resultAsync = ref.watch(dashboardFinancialOverviewProvider);
    final brand = AppBrandColors.of(context);
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.show_chart_rounded, size: 20, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.financialOverviewTitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium)),
                const SizedBox(width: 8),
                DropdownButton<DashboardTrendPeriod>(
                  value: period,
                  underline: const SizedBox.shrink(),
                  items: [for (final p in DashboardTrendPeriod.values) DropdownMenuItem(value: p, child: Text(_periodLabel(l10n, p)))],
                  onChanged: (value) {
                    if (value != null) ref.read(dashboardTrendPeriodProvider.notifier).select(value);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            resultAsync.when(
              loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: Center(child: CircularProgressIndicator())),
              error: (error, _) => Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text(l10n.couldNotLoadFinancialReport)),
              data: (result) {
                final trend = (result.data['trend'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
                if (trend.isEmpty) {
                  return Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text(l10n.noActivityPeriod));
                }
                final allZero = trend.every((m) => (double.tryParse('${m['income']}') ?? 0) == 0 && (double.tryParse('${m['expense']}') ?? 0) == 0);
                if (allZero) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.dbChartEmpty, style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => showDialog<void>(context: context, builder: (_) => const RecordTransactionDialog(kind: TransactionKind.income)),
                          icon: const Icon(Icons.add_rounded),
                          label: Text(l10n.qaNewIncome),
                        ),
                      ],
                    ),
                  );
                }
                final tips = _computeTips(l10n, result.data);
                final hasTrendLine = trend.length >= 2;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TrendLegend(color: brand.income, label: l10n.legendIncome),
                        const SizedBox(width: 12),
                        TrendLegend(color: brand.expense, label: l10n.legendExpenses),
                        const SizedBox(width: 12),
                        TrendLegend(color: brand.profit, label: l10n.legendProfit),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // With only one month of real activity there's nothing to
                    // draw a line between — a sparse line chart would just
                    // look broken, so this first month shows the three real
                    // totals as a confident number row instead; the line
                    // chart takes over automatically once there's a second
                    // month to connect to.
                    if (hasTrendLine)
                      MonthlyTrendChart(trend: trend, height: 200)
                    else
                      _SingleMonthTotals(month: trend.first, brand: brand),
                    if (tips.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(l10n.tipsTitle, style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 8),
                      LayoutBuilder(
                        builder: (context, box) => Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          // Full width on a phone, fixed-width tiles otherwise.
                          children: [for (final tip in tips) _TipCard(tip: tip, width: box.maxWidth < 480 ? box.maxWidth : 220)],
                        ),
                      ),
                    ],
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

class _Tip {
  const _Tip(this.icon, this.color, this.title, this.detail);
  final IconData icon;
  final Color color;
  final String title;
  final String detail;
}

double _toDouble(dynamic value) => double.tryParse(value?.toString() ?? '') ?? 0;

/// Every tip here is derived from the same report data already on screen —
/// highest category by amount, and the latest-vs-previous-month change —
/// never a hardcoded or fabricated figure.
List<_Tip> _computeTips(AppLocalizations l10n, Map<String, dynamic> data) {
  final tips = <_Tip>[];
  final pnl = data['profitAndLoss'] as Map<String, dynamic>?;
  final trend = (data['trend'] as List?)?.cast<Map<String, dynamic>>() ?? const [];

  if (pnl != null) {
    final expenses = (pnl['expenses'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
    final income = (pnl['income'] as List?)?.cast<Map<String, dynamic>>() ?? const [];

    if (expenses.isNotEmpty) {
      final top = expenses.reduce((a, b) => _toDouble(a['amount']) >= _toDouble(b['amount']) ? a : b);
      if (_toDouble(top['amount']) > 0) {
        tips.add(_Tip(Icons.trending_down_rounded, Colors.redAccent, l10n.tipBiggestExpense, l10n.tipBiggestExpenseDetail(accountNameLabel(l10n, '${top['name']}'))));
      }
    }
    if (income.isNotEmpty) {
      final top = income.reduce((a, b) => _toDouble(a['amount']) >= _toDouble(b['amount']) ? a : b);
      if (_toDouble(top['amount']) > 0) {
        tips.add(_Tip(Icons.trending_up_rounded, Colors.green, l10n.tipBiggestIncome, l10n.tipBiggestIncomeDetail(accountNameLabel(l10n, '${top['name']}'))));
      }
    }
  }

  if (trend.length >= 2) {
    final last = trend[trend.length - 1];
    final prev = trend[trend.length - 2];
    void addChangeTip(String key, IconData icon, String upTitle, String Function(String) upDetail, String downTitle, String Function(String) downDetail) {
      final prevValue = _toDouble(prev[key]);
      final lastValue = _toDouble(last[key]);
      if (prevValue <= 0) return;
      final change = ((lastValue - prevValue) / prevValue) * 100;
      if (change.abs() < 1) return;
      final percent = change.abs().toStringAsFixed(0);
      tips.add(
        _Tip(
          icon,
          change > 0 ? Colors.orange : Colors.teal,
          change > 0 ? upTitle : downTitle,
          change > 0 ? upDetail(percent) : downDetail(percent),
        ),
      );
    }

    addChangeTip('expense', Icons.bolt_rounded, l10n.tipExpensesUp, l10n.tipExpensesUpDetail, l10n.tipExpensesDown, l10n.tipExpensesDownDetail);
    addChangeTip('income', Icons.insights_rounded, l10n.tipIncomeUp, l10n.tipIncomeUpDetail, l10n.tipIncomeDown, l10n.tipIncomeDownDetail);
  }

  return tips;
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.tip, required this.width});
  final _Tip tip;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tip.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: tip.color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(tip.icon, size: 18, color: tip.color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tip.title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(tip.detail, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A bold, three-number summary for the current month — real data, shown in
/// place of the line chart until a second month exists to draw a line to.
class _SingleMonthTotals extends StatelessWidget {
  const _SingleMonthTotals({required this.month, required this.brand});
  final Map<String, dynamic> month;
  final AppBrandColors brand;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String money(String key) => formatCurrency(month[key]?.toString() ?? '0');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        children: [
          Expanded(child: _BigStat(label: l10n.legendIncome, value: money('income'), color: brand.income)),
          Container(width: 1, height: 48, color: Theme.of(context).dividerColor),
          Expanded(child: _BigStat(label: l10n.legendExpenses, value: money('expense'), color: brand.expense)),
          Container(width: 1, height: 48, color: Theme.of(context).dividerColor),
          Expanded(child: _BigStat(label: l10n.legendProfit, value: money('net'), color: brand.profit)),
        ],
      ),
    );
  }
}

class _BigStat extends StatelessWidget {
  const _BigStat({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Scale the whole amount down to fit its third of the card; an ellipsis would hide the very figure the card is for.
        FittedBox(fit: BoxFit.scaleDown, child: Text(value, maxLines: 1, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color))),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
