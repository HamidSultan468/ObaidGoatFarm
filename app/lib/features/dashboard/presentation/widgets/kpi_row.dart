import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/accounting/money_format.dart';
import '../../../../core/analytics/analytics_controller.dart';
import '../../../../core/crops/crops.dart';
import '../../../../core/farm/farm_controller.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_brand_colors.dart';
import 'kpi_card.dart';

const _wideBreakpoint = 900.0;

/// Total Goats, Agriculture (growing) always; Total Income/Total Expenses only for
/// roles that may view financial reports (`canViewFinance` — the backend's
/// `FINANCE_VIEWERS` guard would 403 a STAFF/VIEWER call anyway, so this
/// also avoids firing a request that was never going to succeed). All real:
/// herd count from the Goat Farm overview, active-crop count from
/// Agriculture, income/expenses from the accounting engine's P&L report.
class KpiRow extends ConsumerWidget {
  const KpiRow({super.key, required this.canViewFinance});
  final bool canViewFinance;

  /// Real period-over-period % change from the same trend series the
  /// Financial Report chart plots — null (no badge) when there isn't a
  /// prior period to compare against yet, never a guessed figure.
  String? _trendBadge(AsyncValue<Object?> overviewAsync, String key) {
    final data = overviewAsync.value;
    if (data is! Map<String, dynamic>) return null;
    final trend = (data['trend'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
    if (trend.length < 2) return null;
    final prev = double.tryParse(trend[trend.length - 2][key]?.toString() ?? '') ?? 0;
    final last = double.tryParse(trend[trend.length - 1][key]?.toString() ?? '') ?? 0;
    if (prev <= 0) return null;
    final change = ((last - prev) / prev) * 100;
    final sign = change >= 0 ? '+' : '';
    return '$sign${change.toStringAsFixed(0)}%';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final farmOverview = ref.watch(farmOverviewProvider);
    final cropsSummary = ref.watch(cropsSummaryProvider);
    final brand = AppBrandColors.of(context);

    String count(AsyncValue value, int Function(dynamic) extract) =>
        value.when(data: (v) => '${extract(v)}', loading: () => '—', error: (_, _) => '—');

    final cards = [
      KpiCard(
        label: l10n.kpiTotalGoats,
        value: count(farmOverview, (o) => o.activeAnimals),
        icon: Icons.pets_rounded,
        color: brand.profit,
        imageFile: 'goat.jpg',
        isLoading: farmOverview.isLoading,
        footer: farmOverview.whenOrNull(
          data: (o) => [
            KpiFooterItem(icon: Icons.check_circle_rounded, color: const Color(0xFF1BAF7A), text: l10n.kpiHealthy(o.healthy)),
            KpiFooterItem(icon: Icons.favorite_rounded, color: const Color(0xFFE34948), text: l10n.kpiNeedsAttention(o.needsAttention)),
          ],
        ),
      ),
      KpiCard(
        label: l10n.navCrops,
        value: count(cropsSummary, (s) => s.activeCount),
        subtitle: l10n.kpiGrowing,
        icon: Icons.grass_rounded,
        color: brand.income,
        imageFile: 'wheat.jpg',
        isLoading: cropsSummary.isLoading,
      ),
    ];

    if (canViewFinance) {
      final report = ref.watch(profitAndLossProvider);
      final overview = ref.watch(dashboardFinancialOverviewProvider).whenData((r) => r.data);
      String money(AsyncValue<String> value) => value.when(data: formatCurrency, loading: () => '—', error: (_, _) => '—');
      cards.addAll([
        KpiCard(
          label: l10n.kpiTotalIncome,
          value: money(report.whenData((r) => r.totalIncome)),
          icon: Icons.bar_chart_rounded,
          color: brand.balance,
          isLoading: report.isLoading,
          trend: _trendBadge(overview, 'income'),
        ),
        KpiCard(
          label: l10n.kpiTotalExpenses,
          value: money(report.whenData((r) => r.totalExpense)),
          icon: Icons.account_balance_wallet_rounded,
          color: brand.expense,
          isLoading: report.isLoading,
          risingIsGood: false,
          trend: _trendBadge(overview, 'expense'),
        ),
      ]);
    }

    return KpiGrid(cards: cards);
  }
}

/// Fixed pixel row height rather than an aspect ratio, so card content
/// never overflows as the window width changes.
class KpiGrid extends StatelessWidget {
  const KpiGrid({super.key, required this.cards});
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        // Two across on a phone: the figure scales down to fit (FittedBox).
        final maxCols = constraints.maxWidth > _wideBreakpoint ? 4 : 2;
        final crossAxisCount = cards.length < maxCols ? cards.length : maxCols;
        return GridView(
          padding: EdgeInsets.zero, // no automatic status-bar inset inside a scrolling page
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            mainAxisExtent: MediaQuery.textScalerOf(context).scale(132).clamp(132.0, 230.0),
          ),
          children: cards,
        );
      },
    );
  }
}
