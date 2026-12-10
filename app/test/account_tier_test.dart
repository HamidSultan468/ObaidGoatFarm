import 'package:app/core/auth/account_tier.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/workspace/workspace_models.dart';
import 'package:app/features/settings/presentation/settings_screen.dart';
import 'package:app/features/shell/presentation/sidebar_nav.dart';
import 'package:flutter_test/flutter_test.dart';

Workspace _ws(String role) => Workspace(id: 'w1', name: 'Farm A', slug: 'farm-a', myRole: role);

void main() {
  group('four account tiers from the server roles', () {
    test('platform roles win over the workspace role', () {
      expect(accountTierFor(globalRole: 'SUPER_ADMIN_OWNER', workspaceRole: 'VIEWER'), AccountTier.superAdmin);
      expect(accountTierFor(globalRole: 'ADMIN', workspaceRole: 'STAFF'), AccountTier.admin);
    });

    test('workspace roles map to Admin, Managerial Staff and Client', () {
      expect(accountTierFor(globalRole: 'USER', workspaceRole: 'OWNER'), AccountTier.admin);
      expect(accountTierFor(globalRole: 'USER', workspaceRole: 'ADMIN'), AccountTier.admin);
      for (final role in ['MANAGER', 'ACCOUNTANT', 'STAFF']) {
        expect(accountTierFor(globalRole: 'USER', workspaceRole: role), AccountTier.managerialStaff, reason: role);
      }
      expect(accountTierFor(globalRole: 'USER', workspaceRole: 'VIEWER'), AccountTier.client);
      expect(accountTierFor(globalRole: 'USER'), AccountTier.client, reason: 'no workspace role = least access');
    });

    test('the offline preview login (USER + OWNER) stays an Admin, as before', () {
      expect(accountTierFor(globalRole: 'USER', workspaceRole: 'OWNER'), AccountTier.admin);
    });

    test('access per tier', () {
      expect(AccountTier.superAdmin.canOpenSuperAdminPanel, isTrue);
      expect(AccountTier.admin.canOpenSuperAdminPanel, isFalse);
      expect([for (final t in AccountTier.values) t.canOpenAdminPanel], [true, true, false, false]);
      expect([for (final t in AccountTier.values) t.canOpenStaff], [true, true, true, false]);
      expect(AccountTier.admin.atLeast(AccountTier.managerialStaff), isTrue);
      expect(AccountTier.client.atLeast(AccountTier.managerialStaff), isFalse);
    });

    test('assignable roles cover every non-owner role exactly once', () {
      final all = [for (final roles in assignableRolesByTier.values) ...roles];
      expect(all.toSet(), {'ADMIN', 'MANAGER', 'ACCOUNTANT', 'STAFF', 'VIEWER'});
      for (final entry in assignableRolesByTier.entries) {
        for (final role in entry.value) {
          expect(tierOfWorkspaceRole(role), entry.key, reason: role);
        }
      }
    });
  });

  group('pages each tier may open (router guard)', () {
    String? go(String path, AccountTier tier, {String globalRole = 'USER', String role = 'OWNER'}) =>
        accessRedirect(path: path, tier: tier, globalRole: globalRole, workspace: _ws(role));

    test('Super Admin Panel: Super Admin only', () {
      expect(go('/admin', AccountTier.superAdmin, globalRole: 'SUPER_ADMIN_OWNER'), isNull);
      expect(go('/admin/users', AccountTier.superAdmin, globalRole: 'SUPER_ADMIN_OWNER'), isNull);
      for (final tier in [AccountTier.admin, AccountTier.managerialStaff, AccountTier.client]) {
        expect(go('/admin', tier), '/dashboard', reason: tier.name);
        expect(go('/admin/logs', tier), '/dashboard', reason: tier.name);
      }
    });

    test('Admin Panel: Admin and Super Admin; platform overview only for platform roles', () {
      expect(go('/admin-panel', AccountTier.admin), isNull);
      expect(go('/admin-panel', AccountTier.superAdmin, globalRole: 'SUPER_ADMIN_OWNER'), isNull);
      expect(go('/admin-panel', AccountTier.managerialStaff, role: 'STAFF'), '/dashboard');
      expect(go('/admin-panel', AccountTier.client, role: 'VIEWER'), '/dashboard');
      expect(go('/admin-panel/platform', AccountTier.admin), '/admin-panel', reason: 'a workspace owner is not a platform admin');
      expect(go('/admin-panel/platform/users', AccountTier.admin, globalRole: 'ADMIN'), isNull);
    });

    test('Staff is closed to Clients only', () {
      expect(go('/staff', AccountTier.client, role: 'VIEWER'), '/dashboard');
      expect(go('/staff', AccountTier.managerialStaff, role: 'STAFF'), isNull);
    });

    test('Settings pages follow the same visibility as the list', () {
      expect(go('/settings/themes', AccountTier.client, role: 'VIEWER'), isNull);
      expect(go('/settings/workspace', AccountTier.client, role: 'VIEWER'), '/settings');
      expect(go('/settings/workspace', AccountTier.admin), isNull);
      expect(go('/settings/no-such-page', AccountTier.admin), '/settings');
      expect(go('/settings/admin-panel', AccountTier.admin), '/admin-panel');
      expect(go('/settings/super-admin-panel', AccountTier.admin), '/settings');
    });

    test('ordinary pages are open to every tier', () {
      for (final tier in AccountTier.values) {
        expect(go('/dashboard', tier), isNull);
        expect(go('/goat-farm', tier), isNull);
      }
    });
  });

  group('menus follow the tier', () {
    test('panel entries', () {
      expect([for (final i in tierPanelNavItems(AccountTier.superAdmin)) i.route], ['/admin-panel', '/admin']);
      expect([for (final i in tierPanelNavItems(AccountTier.admin)) i.route], ['/admin-panel']);
      expect(tierPanelNavItems(AccountTier.managerialStaff), isEmpty);
      expect(tierPanelNavItems(AccountTier.client), isEmpty);
    });

    test('Staff hidden from Clients', () {
      expect(tierAllowsRoute(AccountTier.client, '/staff'), isFalse);
      expect(tierAllowsRoute(AccountTier.client, '/goat-farm'), isTrue);
      expect(tierAllowsRoute(AccountTier.managerialStaff, '/staff'), isTrue);
    });

    test('Settings rows per tier', () {
      List<SettingsSection> rows(AccountTier tier, String role) =>
          [for (final s in SettingsSection.values) if (settingsSectionVisible(s, tier: tier, workspace: _ws(role))) s];
      expect(rows(AccountTier.client, 'VIEWER'), isNot(contains(SettingsSection.adminPanel)));
      expect(rows(AccountTier.client, 'VIEWER'), isNot(contains(SettingsSection.workspace)));
      expect(rows(AccountTier.admin, 'OWNER'), containsAll([SettingsSection.adminPanel, SettingsSection.workspace]));
      expect(rows(AccountTier.admin, 'OWNER'), isNot(contains(SettingsSection.superAdminPanel)));
      expect(rows(AccountTier.superAdmin, 'OWNER'), containsAll([SettingsSection.adminPanel, SettingsSection.superAdminPanel]));
      // The ten required items are always there for every tier that may see them.
      for (final tier in AccountTier.values) {
        expect(
          rows(tier, 'VIEWER'),
          containsAll([
            SettingsSection.language,
            SettingsSection.themes,
            SettingsSection.designs,
            SettingsSection.fonts,
            SettingsSection.dayNight,
            SettingsSection.touchMove,
            SettingsSection.dashboard,
            SettingsSection.startup,
          ]),
        );
      }
    });
  });
}
