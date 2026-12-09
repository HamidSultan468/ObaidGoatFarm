import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/auth/auth_models.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/role_label.dart';
import '../../../core/workspace/workspace_controller.dart';
import '../../../core/workspace/workspace_models.dart';
import '../../notifications/presentation/widgets/notification_bell.dart';
import 'widgets/global_search_field.dart';
import 'widgets/language_toggle.dart';
import 'widgets/sync_status.dart';
import 'widgets/workspace_switcher.dart';
import '../../../core/widgets/chawli_3d.dart';

class TopBar extends ConsumerWidget implements PreferredSizeWidget {
  const TopBar({super.key, required this.profile, required this.onLogout, this.onMenuTap});

  final UserProfile profile;
  final VoidCallback onLogout;

  /// Non-null on narrow layouts — shows a menu button that opens the drawer.
  final VoidCallback? onMenuTap;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isPlatformAdmin = profile.globalRole == 'SUPER_ADMIN_OWNER' || profile.globalRole == 'ADMIN';
    final isNarrow = onMenuTap != null;
    final workspaceState = ref.watch(workspaceControllerProvider);
    final workspaceRole = workspaceState is WorkspaceSelected ? workspaceState.workspace.myRole : null;
    final role = roleLabel(l10n, workspaceRole ?? profile.globalRole);
    final scheme = Theme.of(context).colorScheme;

    return Container(
      height: preferredSize.height,
      padding: EdgeInsets.symmetric(horizontal: isNarrow ? 12 : 24),
      // Blends into the page instead of a hard-edged bar; the search field,
      // pills and cards sit on it as light surfaces.
      // Transparent: the leather texture of the page shows through.
      color: Colors.transparent,
      child: Row(
        children: [
          if (isNarrow) ...[
            IconButton(tooltip: l10n.openMenu, icon: const Chawli3DIcon(Icons.menu_rounded, size: 26), onPressed: onMenuTap),
            const SizedBox(width: 4),
          ],
          if (isNarrow) ...[
            // The phone bar is too narrow for an inline field next to the language
            // pill, so search opens as a full-width box (same real search).
            IconButton(
              tooltip: l10n.searchHint,
              icon: const Chawli3DIcon(Icons.search_rounded, size: 26),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (dialogContext) => Dialog(
                  insetPadding: const EdgeInsets.fromLTRB(12, 60, 12, 0),
                  alignment: Alignment.topCenter,
                  child: Padding(padding: const EdgeInsets.all(12), child: GlobalSearchField(showAdminConsole: isPlatformAdmin, autofocus: true)),
                ),
              ),
            ),
            const Spacer(),
            const LanguageToggle(compact: true),
          ] else ...[
            ConstrainedBox(constraints: const BoxConstraints(maxWidth: 340, minWidth: 220), child: GlobalSearchField(showAdminConsole: isPlatformAdmin)),
            const Spacer(),
          ],
          SizedBox(width: isNarrow ? 4 : 12),
          WorkspaceSwitcher(compact: isNarrow),
          const SizedBox(width: 8),
          SyncStatus(compact: isNarrow),
          if (!isNarrow) ...[
            const SizedBox(width: 8),
            Icon(Icons.language_rounded, color: scheme.onSurfaceVariant),
            const SizedBox(width: 8),
            const LanguageToggle(),
          ],
          const SizedBox(width: 8),
          const NotificationBell(),
          if (!isNarrow) ...[
            const SizedBox(width: 12),
            SizedBox(height: 36, child: VerticalDivider(width: 1, color: Theme.of(context).dividerColor)),
            const SizedBox(width: 12),
          ] else
            const SizedBox(width: 8),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') onLogout();
            },
            itemBuilder: (context) => [
              PopupMenuItem(enabled: false, child: Text(profile.email, style: Theme.of(context).textTheme.bodyMedium)),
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
                if (!isNarrow) ...[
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
          ),
        ],
      ),
    );
  }
}
