import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error.dart';
import '../../../core/auth/account_tier.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_models.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/role_label.dart';
import '../../../core/l10n/tier_label.dart';
import '../../../core/theme/chawli_theme.dart';
import '../../../core/widgets/chawli_3d.dart';
import '../../../core/widgets/chawli_page.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/workspace/workspace_controller.dart';
import '../../../core/workspace/workspace_models.dart';
import '../../settings/presentation/widgets/settings_card.dart';
import '../../staff/presentation/widgets/invite_member_dialog.dart';
import '../../staff/presentation/widgets/member_tile.dart';

IconData tierIcon(AccountTier tier) => switch (tier) {
  AccountTier.superAdmin => Icons.shield_rounded,
  AccountTier.admin => Icons.admin_panel_settings_rounded,
  AccountTier.managerialStaff => Icons.badge_rounded,
  AccountTier.client => Icons.person_rounded,
};

/// Admin Panel (`/admin-panel`, Admin and Super Admin): the signed-in
/// account's tier, what each of the four tiers may do, the workspace's people
/// grouped by tier (roles changeable by those who manage the workspace; the
/// server checks every change), and the way to the platform console. All
/// sections stacked vertically.
class AdminPanelScreen extends ConsumerWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tier = ref.watch(accountTierProvider);
    final auth = ref.watch(authControllerProvider);
    final workspaceState = ref.watch(workspaceControllerProvider);
    if (tier == null || auth is! AuthAuthenticated || workspaceState is! WorkspaceSelected) {
      return const Center(child: CircularProgressIndicator());
    }
    final workspace = workspaceState.workspace;
    final members = ref.watch(workspaceMembersProvider(workspace.id));
    final globalRole = auth.profile.globalRole;
    final isPlatformViewer = globalRole == 'ADMIN' || globalRole == 'SUPER_ADMIN_OWNER';

    int countOf(AccountTier t) => members.value?.where((m) => tierOfWorkspaceRole(m.role) == t).length ?? 0;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        ChawliPageHeader(title: l10n.navAdminPanel, subtitle: l10n.apSubtitle(workspace.name)),
        const SizedBox(height: 8),
        SettingsCard(
          icon: Icons.verified_user_rounded,
          title: l10n.apYourAccess,
          children: [
            SettingsInfoLine(label: l10n.apTier, value: tierLabel(l10n, tier)),
            SettingsInfoLine(label: l10n.apWorkspaceRole, value: roleLabel(l10n, workspace.myRole ?? 'VIEWER')),
            if (globalRole != 'USER') SettingsInfoLine(label: l10n.sePlatformRole, value: roleLabel(l10n, globalRole)),
            const SizedBox(height: 4),
            Text(tierDescription(l10n, tier), style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        const SizedBox(height: 16),
        SettingsCard(
          icon: Icons.stairs_rounded,
          title: l10n.apTiers,
          help: l10n.apTiersHelp,
          children: [
            for (final t in AccountTier.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                minVerticalPadding: 10,
                leading: Chawli3DIcon(tierIcon(t), size: 26),
                title: Text(tierLabel(l10n, t)),
                subtitle: Text(tierDescription(l10n, t)),
                // Super Admin is a platform role, not a workspace membership.
                trailing: t == AccountTier.superAdmin || !members.hasValue
                    ? null
                    : Text(
                        '${countOf(t)}',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(color: ChawliColors.gold, fontSize: 18, fontWeight: FontWeight.w700),
                      ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        SettingsCard(
          icon: Icons.groups_rounded,
          title: l10n.apPeople,
          help: workspace.canManage ? l10n.apPeopleHelpManage : l10n.apPeopleHelpView,
          children: [
            if (workspace.canManage)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.icon(
                  onPressed: () => showInviteMemberDialog(context, ref, workspace.id),
                  icon: const Icon(Icons.person_add_alt_rounded),
                  label: Text(l10n.stInvite),
                ),
              ),
            members.when(
              loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
              error: (error, _) => SizedBox(
                height: 200,
                child: ErrorRetryView(
                  message: apiErrorMessage(error, l10n.stLoadFailed),
                  onRetry: () => ref.invalidate(workspaceMembersProvider(workspace.id)),
                  busy: members.isLoading,
                ),
              ),
              data: (list) {
                if (list.isEmpty) return Padding(padding: const EdgeInsets.only(top: 12), child: Text(l10n.apNoMembers));
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final t in const [AccountTier.admin, AccountTier.managerialStaff, AccountTier.client])
                      if (list.any((m) => tierOfWorkspaceRole(m.role) == t)) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 16, bottom: 4),
                          child: ChawliSectionTitle(tierLabel(l10n, t)),
                        ),
                        for (final member in list.where((m) => tierOfWorkspaceRole(m.role) == t))
                          WorkspaceMemberTile(
                            workspaceId: workspace.id,
                            member: member,
                            showTier: true,
                            canManage: workspace.canManage && member.userId != auth.profile.id && member.role != 'OWNER',
                          ),
                      ],
                  ],
                );
              },
            ),
          ],
        ),
        if (isPlatformViewer) ...[
          const SizedBox(height: 16),
          SettingsCard(
            icon: Icons.shield_rounded,
            title: l10n.apPlatform,
            help: tier.canOpenSuperAdminPanel ? l10n.apPlatformSuperHelp : l10n.apPlatformAdminHelp,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: tier.canOpenSuperAdminPanel
                    ? FilledButton.icon(onPressed: () => context.go('/admin'), icon: const Icon(Icons.shield_rounded), label: Text(l10n.navSuperAdminPanel))
                    : OutlinedButton.icon(
                        onPressed: () => context.go('/admin-panel/platform'),
                        icon: const Icon(Icons.visibility_rounded),
                        label: Text(l10n.amPlatformOverview),
                      ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
