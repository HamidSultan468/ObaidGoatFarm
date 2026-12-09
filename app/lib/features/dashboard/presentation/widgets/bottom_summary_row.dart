import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/accounting/money_format.dart';
import '../../../../core/crops/crops.dart';
import '../../../../core/household/household.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/land/land.dart';
import '../../../../core/milk_records/milk_records.dart';
import '../../../../core/workspace/workspace_models.dart';

/// A row of compact real-data summary cards under the main dashboard grid —
/// quick links into Accounts, Land, Agriculture, Milk Records and more, each
/// showing a live figure with a "View Details" link. Scoped to modules this
/// app actually has (no "Sell/Buy" card — there is no such feature — and no
/// "Recent Activity" card, since `recent_transactions` is already a full
/// dashboard widget covering that).
class BottomSummaryRow extends ConsumerWidget {
  const BottomSummaryRow({super.key, required this.workspace});
  final Workspace workspace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final cards = <Widget>[];

    if (workspace.canViewFinance) {
      final balance = ref.watch(liquidBalanceProvider);
      cards.add(
        _SummaryTile(
          icon: Icons.account_balance_wallet_rounded,
          color: const Color(0xFF2F6FED),
          label: l10n.navAccounts,
          value: balance.when(data: formatCurrency, loading: () => '—', error: (_, _) => '—'),
          onTap: () => context.go('/accounts'),
        ),
      );
    }

    if (workspace.canManage) {
      final household = ref.watch(householdSummaryProvider);
      cards.add(
        _SummaryTile(
          icon: Icons.groups_rounded,
          color: const Color(0xFF14B8A6),
          label: l10n.navHouseholdAccounts,
          value: household.when(data: (v) => l10n.summaryHouseholdNet(formatCurrency(v.net)), loading: () => '—', error: (_, _) => '—'),
          onTap: () => context.go('/household'),
        ),
      );
    }

    final parcels = ref.watch(landParcelsProvider);
    cards.add(
      _SummaryTile(
        icon: Icons.landscape_rounded,
        color: const Color(0xFF22A559),
        label: l10n.summaryLandManagement,
        value: parcels.when(data: (v) => l10n.summaryPlots(v.length), loading: () => '—', error: (_, _) => '—'),
        onTap: () => context.go('/land'),
      ),
    );

    final milk = ref.watch(milkSummaryProvider);
    cards.add(
      _SummaryTile(
        icon: Icons.water_drop_rounded,
        color: const Color(0xFF8B5CF6),
        label: l10n.summaryMilkRecord,
        value: milk.when(data: (v) => l10n.summaryLitersPerDay(v.averagePerDay.toString()), loading: () => '—', error: (_, _) => '—'),
        onTap: () => context.go('/milk-records'),
      ),
    );

    cards.add(
      _SummaryTile(
        icon: Icons.inventory_2_rounded,
        color: const Color(0xFFF59E0B),
        label: l10n.navInventory,
        value: l10n.summaryOpen,
        onTap: () => context.go('/inventory'),
      ),
    );

    final cropsSummary = ref.watch(cropsSummaryProvider);
    cards.add(
      _SummaryTile(
        icon: Icons.grass_rounded,
        color: const Color(0xFFEC4899),
        label: l10n.navCrops,
        value: cropsSummary.when(data: (s) => l10n.summaryGrowing(s.activeCount), loading: () => '—', error: (_, _) => '—'),
        onTap: () => context.go('/crops'),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // Six cards sit as an even 3x2 block on a wide screen rather than
        // five across with one stranded on a second row.
        final cols = constraints.maxWidth > 1100
            ? (cards.length == 6 ? 3 : 5)
            : (constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 560 ? 2 : 1));
        return GridView(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: 12, crossAxisSpacing: 12, mainAxisExtent: 92),
          children: cards,
        );
      },
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({required this.icon, required this.color, required this.label, required this.value, required this.onTap});
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5), overflow: TextOverflow.ellipsis),
                    Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16), overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            context.l10n.viewDetails,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 3),
                        Icon(Icons.arrow_forward_rounded, size: 13, color: Theme.of(context).colorScheme.primary),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
