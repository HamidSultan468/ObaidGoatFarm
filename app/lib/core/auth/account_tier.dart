import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../workspace/workspace_controller.dart';
import '../workspace/workspace_models.dart';
import 'auth_controller.dart';
import 'auth_models.dart';

/// The four account levels of the app. A tier is derived from the roles the
/// server already enforces (platform GlobalRole + the role in the open
/// workspace); the app uses it to decide what to show, and the server still
/// checks every request on its own, so hiding a control is never the only
/// protection.
///
/// | Tier              | From                                              |
/// |-------------------|---------------------------------------------------|
/// | Super Admin       | GlobalRole SUPER_ADMIN_OWNER                      |
/// | Admin             | GlobalRole ADMIN, or workspace OWNER / ADMIN      |
/// | Managerial Staff  | workspace MANAGER / ACCOUNTANT / STAFF            |
/// | Client            | workspace VIEWER (or no workspace role)           |
enum AccountTier { superAdmin, admin, managerialStaff, client }

AccountTier accountTierFor({required String globalRole, String? workspaceRole}) {
  if (globalRole == 'SUPER_ADMIN_OWNER') return AccountTier.superAdmin;
  if (globalRole == 'ADMIN') return AccountTier.admin;
  return switch (workspaceRole) {
    'OWNER' || 'ADMIN' => AccountTier.admin,
    'MANAGER' || 'ACCOUNTANT' || 'STAFF' => AccountTier.managerialStaff,
    _ => AccountTier.client,
  };
}

/// The tier a workspace role belongs to (for a member list grouped by tier;
/// platform roles are not part of a membership).
AccountTier tierOfWorkspaceRole(String role) => accountTierFor(globalRole: 'USER', workspaceRole: role);

/// Workspace roles an admin can give, in tier order (OWNER is never
/// assignable; it moves only through ownership transfer on the server).
const assignableRolesByTier = <AccountTier, List<String>>{
  AccountTier.admin: ['ADMIN'],
  AccountTier.managerialStaff: ['MANAGER', 'ACCOUNTANT', 'STAFF'],
  AccountTier.client: ['VIEWER'],
};

extension AccountTierAccess on AccountTier {
  /// Super Admin Panel: platform workspaces, users, roles, feature flags.
  bool get canOpenSuperAdminPanel => this == AccountTier.superAdmin;

  /// Admin Panel: people and tiers of the workspace, platform overview.
  bool get canOpenAdminPanel => this == AccountTier.superAdmin || this == AccountTier.admin;

  /// Staff page (members and tasks): everyone except clients.
  bool get canOpenStaff => this != AccountTier.client;

  /// Higher number = more access (for "at least" checks).
  int get rank => switch (this) {
    AccountTier.superAdmin => 3,
    AccountTier.admin => 2,
    AccountTier.managerialStaff => 1,
    AccountTier.client => 0,
  };

  bool atLeast(AccountTier other) => rank >= other.rank;
}

/// The signed-in user's tier in the open workspace; null while signed out.
final accountTierProvider = Provider<AccountTier?>((ref) {
  final auth = ref.watch(authControllerProvider);
  if (auth is! AuthAuthenticated) return null;
  final workspace = ref.watch(workspaceControllerProvider);
  return accountTierFor(globalRole: auth.profile.globalRole, workspaceRole: workspace is WorkspaceSelected ? workspace.workspace.myRole : null);
});
