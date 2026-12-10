import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/auth/account_tier.dart';
import '../../../core/auth/auth_models.dart';
import '../../../core/l10n/tier_label.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/role_label.dart';
import '../../../core/workspace/workspace_controller.dart';
import '../../../core/workspace/workspace_models.dart';
import '../../notifications/presentation/widgets/notification_bell.dart';
import 'widgets/global_search_field.dart';
import 'widgets/history_buttons.dart';
import 'widgets/language_toggle.dart';
import 'widgets/sync_status.dart';
import 'widgets/workspace_switcher.dart';
import '../../../core/widgets/chawli_3d.dart';

/// Inner width a wide top bar needs for Back / Forward, the inline search
/// field and the named controls (workspace name, account name and role).
const _fullBarWidth = 1080.0;

class TopBar extends ConsumerWidget implements PreferredSizeWidget {
  const TopBar({super.key, required this.profile, required this.onLogout, this.onMenuTap, this.onBack, this.onForward});

  final UserProfile profile;
  final VoidCallback onLogout;

  /// Non-null on narrow layouts — shows a menu button that opens the drawer.
  final VoidCallback? onMenuTap;

  /// Wide layouts: the Back / Forward history buttons at the start of the
  /// bar (null = no page in that direction, shown dimmed). On narrow layouts
  /// they sit above the bottom navigation instead (`HistoryStrip`).
  final VoidCallback? onBack;
  final VoidCallback? onForward;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isNarrow = onMenuTap != null;
    final workspaceState = ref.watch(workspaceControllerProvider);
    final workspaceRole = workspaceState is WorkspaceSelected ? workspaceState.workspace.myRole : null;
    final tier = ref.watch(accountTierProvider);
    final roleText = roleLabel(l10n, workspaceRole ?? profile.globalRole);
    // Tier first (what this account can do), then the workspace role.
    final role = tier == null ? roleText : '${tierLabel(l10n, tier)} · $roleText';
    final scheme = Theme.of(context).colorScheme;

    // The phone bar (and a narrow desktop window) is too narrow for an inline
    // field, so search opens as a full-width box (same real search).
    final searchButton = IconButton(
      tooltip: l10n.searchHint,
      icon: const Chawli3DIcon(Icons.search_rounded, size: 26),
      onPressed: () => showDialog<void>(
        context: context,
        builder: (dialogContext) => Dialog(
          insetPadding: const EdgeInsets.fromLTRB(12, 60, 12, 0),
          alignment: Alignment.topCenter,
          child: Padding(padding: const EdgeInsets.all(12), child: GlobalSearchField(autofocus: true)),
        ),
      ),
    );

    Widget account({required bool compact}) => PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'logout') onLogout();
      },
      itemBuilder: (context) => [
        PopupMenuItem(enabled: false, child: Text(profile.email, style: Theme.of(context).textTheme.bodyMedium)),
        PopupMenuItem(enabled: false, child: Text(role, style: Theme.of(context).textTheme.bodySmall)),
        const PopupMenuDivider(),
        PopupMenuItem(value: 'logout', child: Text(l10n.logOut)),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            backgroundColor: scheme.primary,
            child: Text(
              profile.fullName.isNotEmpty ? profile.fullName[0].toUpperCase() : '?',
              style: TextStyle(color: scheme.onPrimary, fontWeight: FontWeight.w700),
            ),
          ),
          if (!compact) ...[
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(profile.fullName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                Text(role, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11)),
              ],
            ),
            const Icon(Icons.keyboard_arrow_down_rounded),
          ],
        ],
      ),
    );

    // The controls on the end side: icons only on a phone or a narrow
    // window, with names on a wide one.
    List<Widget> endControls({required bool compact}) => compact
        ? [
            const LanguageToggle(compact: true),
            const SizedBox(width: 4),
            const WorkspaceSwitcher(compact: true),
            const SizedBox(width: 8),
            const SyncStatus(compact: true),
            const SizedBox(width: 8),
            const NotificationBell(),
            const SizedBox(width: 8),
            account(compact: true),
          ]
        : [
            const WorkspaceSwitcher(),
            const SizedBox(width: 8),
            const SyncStatus(),
            const SizedBox(width: 8),
            Icon(Icons.language_rounded, color: scheme.onSurfaceVariant),
            const SizedBox(width: 8),
            const LanguageToggle(),
            const SizedBox(width: 8),
            const NotificationBell(),
            const SizedBox(width: 12),
            SizedBox(height: 36, child: VerticalDivider(width: 1, color: Theme.of(context).dividerColor)),
            const SizedBox(width: 12),
            account(compact: false),
          ];

    // They keep their natural size at the end of the bar; only when they
    // still do not fit (a very narrow screen, a large system text size) do
    // they shrink together, so nothing overflows or is cut off.
    Widget endCluster(List<Widget> children) => Expanded(
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerEnd,
          child: Row(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );

    return Container(
      height: preferredSize.height,
      padding: EdgeInsets.symmetric(horizontal: isNarrow ? 12 : 24),
      // Transparent: the leather texture of the page shows through; the
      // search field, pills and cards sit on it as light surfaces.
      color: Colors.transparent,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (isNarrow) {
            return Row(
              children: [
                IconButton(tooltip: l10n.openMenu, icon: const Chawli3DIcon(Icons.menu_rounded, size: 26), onPressed: onMenuTap),
                const SizedBox(width: 4),
                searchButton,
                const SizedBox(width: 4),
                endCluster(endControls(compact: true)),
              ],
            );
          }
          // Room for Back / Forward, the inline search field and the named
          // controls; a narrower desktop window gets the phone's icon set.
          final roomy = constraints.maxWidth >= _fullBarWidth;
          return Row(
            children: [
              HistoryButtons(compact: true, onBack: onBack, onForward: onForward),
              const SizedBox(width: 16),
              if (roomy)
                ConstrainedBox(constraints: const BoxConstraints(maxWidth: 340, minWidth: 220), child: const GlobalSearchField())
              else
                searchButton,
              const SizedBox(width: 12),
              endCluster(endControls(compact: !roomy)),
            ],
          );
        },
      ),
    );
  }
}
