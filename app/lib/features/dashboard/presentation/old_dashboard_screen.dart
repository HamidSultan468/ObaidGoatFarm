import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/farming_tips/farming_tips.dart';
import '../../../core/l10n/domain_labels.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/chawli_theme.dart';
import '../../../core/widgets/chawli_3d.dart';
import '../../../core/widgets/chawli_page.dart';
import '../../../core/workspace/workspace_controller.dart';
import '../../../core/workspace/workspace_models.dart';
import 'widgets/dashboard_layout_grid.dart';

/// The full widget dashboard, kept as its own screen (Menu -> Old Dashboard)
/// next to the new reference Home: key figures (income, expense, goats,
/// crops), the financial chart, a farming-tip strip, top expenses, recent
/// transactions, and the Goat Farm, Agriculture, Milk, low-stock, weather and
/// Top 3 Businesses widgets. Every widget shows real data, and the layout
/// (drag, resize, hide) is the same saved layout as before.
class OldDashboardScreen extends ConsumerWidget {
  const OldDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final workspaceState = ref.watch(workspaceControllerProvider);
    final workspace = workspaceState is WorkspaceSelected ? workspaceState.workspace : null;
    return ChawliBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ChawliPageHeader(title: l10n.navOldDashboard, subtitle: l10n.odSubtitle, icon: Icons.space_dashboard_rounded),
            const SizedBox(height: 16),
            if (workspace == null)
              ChawliEmptyState(icon: Icons.space_dashboard_rounded, message: l10n.odNoWorkspace)
            else ...[
              const OldDashboardTipsStrip(),
              const SizedBox(height: 16),
              DashboardLayoutGrid(workspace: workspace),
            ],
          ],
        ),
      ),
    );
  }
}

/// The tips strip: the real farming tips saved in Settings -> Workspace (the
/// newest active tip of each category), or the built-in tip while none exists.
class OldDashboardTipsStrip extends ConsumerWidget {
  const OldDashboardTipsStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tips = ref.watch(topThreeFarmingTipsProvider);
    final saved = [...(tips.value ?? const <FarmingTip>[])]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_rounded, size: 20, color: ChawliColors.goldHi),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.odTipTitle, style: chawliSectionTitleStyle(theme))),
              ],
            ),
            const SizedBox(height: 8),
            if (saved.isEmpty) ...[
              Text(l10n.chwTipsLine1, style: theme.textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(l10n.chwTipsLine2, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 6),
              Text(l10n.odTipEmpty, style: theme.textTheme.bodySmall?.copyWith(color: ChawliColors.muted)),
            ] else
              for (final tip in saved) ...[
                Text('${enumLabel(l10n, tip.category)} · ${tip.title}', style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(tip.body, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}
