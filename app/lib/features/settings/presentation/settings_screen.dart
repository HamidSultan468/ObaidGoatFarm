import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/account_tier.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_models.dart';
import '../../../core/l10n/domain_labels.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/tier_label.dart';
import '../../../core/widgets/chawli_3d.dart';
import '../../../core/widgets/chawli_page.dart';
import '../../../core/widgets/form_dialog.dart';
import '../../../core/workspace/workspace_controller.dart';
import '../../../core/workspace/workspace_models.dart';

/// One row of Settings. Each opens its own page (`/settings/<id>`), except
/// the two panels, which open their own screens; Back returns to the list.
enum SettingsSection {
  account('account', Icons.person_rounded),
  language('language', Icons.language_rounded),
  startup('startup', Icons.home_rounded),
  themes('themes', Icons.palette_rounded),
  dayNight('day-night', Icons.brightness_6_rounded),
  designs('designs', Icons.layers_rounded),
  fonts('fonts', Icons.text_fields_rounded),
  dashboard('dashboard', Icons.dashboard_customize_rounded),
  touchMove('touch-move', Icons.pan_tool_alt_rounded),
  menu('menu', Icons.menu_open_rounded),
  branding('branding', Icons.image_rounded),
  notifications('notifications', Icons.notifications_rounded),
  workspace('workspace', Icons.business_rounded),
  security('security', Icons.lock_rounded),
  adminPanel('admin-panel', Icons.admin_panel_settings_rounded),
  superAdminPanel('super-admin-panel', Icons.shield_rounded);

  const SettingsSection(this.id, this.icon);

  final String id;
  final IconData icon;

  static SettingsSection? byId(String? id) => values.where((s) => s.id == id).firstOrNull;

  String get route => switch (this) {
    SettingsSection.adminPanel => '/admin-panel',
    SettingsSection.superAdminPanel => '/admin',
    _ => '/settings/$id',
  };
}

/// Whether [section] is offered to this account (the router applies the same
/// rule, so a hidden page cannot be opened by its address either).
bool settingsSectionVisible(SettingsSection section, {required AccountTier? tier, required Workspace? workspace}) => switch (section) {
  SettingsSection.workspace => workspace?.canManage ?? false,
  SettingsSection.adminPanel => tier?.canOpenAdminPanel ?? false,
  SettingsSection.superAdminPanel => tier?.canOpenSuperAdminPanel ?? false,
  _ => true,
};

String settingsSectionTitle(AppLocalizations l10n, SettingsSection section) => switch (section) {
  SettingsSection.account => l10n.settingsAccountSection,
  SettingsSection.language => l10n.sxLanguages,
  SettingsSection.startup => l10n.sxStartup,
  SettingsSection.themes => l10n.sxThemes,
  SettingsSection.dayNight => l10n.sxDayNight,
  SettingsSection.designs => l10n.sxDesigns,
  SettingsSection.fonts => l10n.seFonts,
  SettingsSection.dashboard => l10n.sxDashboard,
  SettingsSection.touchMove => l10n.sxTouchMove,
  SettingsSection.menu => l10n.seMenu,
  SettingsSection.branding => l10n.seBranding,
  SettingsSection.notifications => l10n.navNotifications,
  SettingsSection.workspace => l10n.seTabWorkspace,
  SettingsSection.security => l10n.seTabSecurity,
  SettingsSection.adminPanel => l10n.navAdminPanel,
  SettingsSection.superAdminPanel => l10n.navSuperAdminPanel,
};

String settingsSectionSubtitle(AppLocalizations l10n, SettingsSection section) => switch (section) {
  SettingsSection.account => l10n.sxAccountSub,
  SettingsSection.language => l10n.sxLanguagesSub,
  SettingsSection.startup => l10n.sxStartupSub,
  SettingsSection.themes => l10n.sxThemesSub,
  SettingsSection.dayNight => l10n.sxDayNightSub,
  SettingsSection.designs => l10n.sxDesignsSub,
  SettingsSection.fonts => l10n.sxFontsSub,
  SettingsSection.dashboard => l10n.sxDashboardSub,
  SettingsSection.touchMove => l10n.sxTouchMoveSub,
  SettingsSection.menu => l10n.sxMenuSub,
  SettingsSection.branding => l10n.sxBrandingSub,
  SettingsSection.notifications => l10n.sxNotificationsSub,
  SettingsSection.workspace => l10n.sxWorkspaceSub,
  SettingsSection.security => l10n.sxSecuritySub,
  SettingsSection.adminPanel => l10n.sxAdminPanelSub,
  SettingsSection.superAdminPanel => l10n.sxSuperAdminPanelSub,
};

/// Lays a Settings page out as one vertical column, centred and no wider
/// than a comfortable reading width on a desktop window.
Widget settingsColumn({required List<Widget> children}) => LayoutBuilder(
  builder: (context, constraints) {
    final side = constraints.maxWidth > 808 ? (constraints.maxWidth - 760) / 2 : 24.0;
    return ListView(padding: EdgeInsets.fromLTRB(side, 24, side, 32), children: children);
  },
);

/// Settings: every item in one vertical list, grouped under short headings.
/// No horizontal tab strip or carousel; each row opens its page.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tier = ref.watch(accountTierProvider);
    final workspaceState = ref.watch(workspaceControllerProvider);
    final workspace = workspaceState is WorkspaceSelected ? workspaceState.workspace : null;

    final groups = <(String, List<SettingsSection>)>[
      (l10n.sxGroupYou, const [SettingsSection.account, SettingsSection.language, SettingsSection.startup]),
      (l10n.sxGroupLook, const [SettingsSection.themes, SettingsSection.dayNight, SettingsSection.designs, SettingsSection.fonts]),
      (l10n.sxGroupLayout, const [SettingsSection.dashboard, SettingsSection.touchMove, SettingsSection.menu, SettingsSection.branding]),
      (l10n.sxGroupWorkspace, const [SettingsSection.notifications, SettingsSection.workspace, SettingsSection.security]),
      (l10n.sxGroupAdmin, const [SettingsSection.adminPanel, SettingsSection.superAdminPanel]),
    ];

    return settingsColumn(
      children: [
        ChawliPageHeader(title: l10n.settingsTitle, subtitle: tier == null ? null : l10n.tierSignedInAs(tierLabel(l10n, tier))),
        for (final (heading, sections) in groups)
          if (sections.where((s) => settingsSectionVisible(s, tier: tier, workspace: workspace)).toList() case final visible when visible.isNotEmpty) ...[
            const SizedBox(height: 12),
            ChawliSectionTitle(heading),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < visible.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _SettingsRow(section: visible[i]),
                  ],
                ],
              ),
            ),
          ],
      ],
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({required this.section});
  final SettingsSection section;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListTile(
      minVerticalPadding: 12,
      leading: Chawli3DIcon(section.icon, size: 26),
      title: Text(settingsSectionTitle(l10n, section)),
      subtitle: Text(settingsSectionSubtitle(l10n, section), maxLines: 2, overflow: TextOverflow.ellipsis),
      onTap: () => context.go(section.route),
    );
  }
}

/// Settings → Account: name, e-mail, platform role and account tier, with
/// password and e-mail changes.
class AccountCard extends ConsumerWidget {
  const AccountCard({super.key, required this.profile});
  final UserProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tier = ref.watch(accountTierProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.settingsAccountSection, style: chawliSectionTitleStyle(Theme.of(context))),
            const SizedBox(height: 16),
            _InfoRow(label: context.l10n.seName, value: profile.fullName),
            _InfoRow(label: context.l10n.commonEmail, value: profile.email),
            _InfoRow(label: context.l10n.sePlatformRole, value: enumLabel(context.l10n, profile.globalRole)),
            if (tier != null) ...[
              _InfoRow(label: context.l10n.apTier, value: tierLabel(context.l10n, tier)),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(tierDescription(context.l10n, tier), style: Theme.of(context).textTheme.bodySmall),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton(
                  onPressed: () => showDialog<void>(context: context, builder: (_) => const _ChangePasswordDialog()),
                  child: Text(context.l10n.seChangePassword),
                ),
                OutlinedButton(
                  onPressed: () => showDialog<void>(context: context, builder: (_) => _ChangeEmailDialog(currentEmail: profile.email)),
                  child: Text(context.l10n.seChangeEmail),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChangePasswordDialog extends ConsumerStatefulWidget {
  const _ChangePasswordDialog();

  @override
  ConsumerState<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends ConsumerState<_ChangePasswordDialog> {
  final _current = TextEditingController();
  final _next = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormDialog(
      title: context.l10n.seChangePassword,
      validate: () {
        if (_current.text.isEmpty) return context.l10n.seEnterCurrentPw;
        if (_next.text.length < 12) return context.l10n.seNewPwShort;
        return null;
      },
      onSubmit: () => ref.read(authRepositoryProvider).changePassword(currentPassword: _current.text, newPassword: _next.text),
      children: [
        TextField(controller: _current, obscureText: true, decoration: InputDecoration(labelText: context.l10n.seCurrentPw)),
        TextField(controller: _next, obscureText: true, decoration: InputDecoration(labelText: context.l10n.seNewPw)),
      ],
    );
  }
}

class _ChangeEmailDialog extends ConsumerStatefulWidget {
  const _ChangeEmailDialog({required this.currentEmail});
  final String currentEmail;

  @override
  ConsumerState<_ChangeEmailDialog> createState() => _ChangeEmailDialogState();
}

class _ChangeEmailDialogState extends ConsumerState<_ChangeEmailDialog> {
  final _newEmail = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _newEmail.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormDialog(
      title: context.l10n.seChangeEmail,
      validate: () {
        if (!_newEmail.text.contains('@')) return context.l10n.seValidEmail;
        if (_password.text.isEmpty) return context.l10n.seEnterCurrentPw;
        return null;
      },
      onSubmit: () async {
        await ref.read(authRepositoryProvider).changeEmail(newEmail: _newEmail.text.trim(), currentPassword: _password.text);
        await ref.read(authControllerProvider.notifier).refreshProfile();
      },
      children: [
        Text(context.l10n.seCurrentEmail(widget.currentEmail), style: Theme.of(context).textTheme.bodySmall),
        TextField(controller: _newEmail, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: context.l10n.seNewEmail)),
        TextField(controller: _password, obscureText: true, decoration: InputDecoration(labelText: context.l10n.seCurrentPw)),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ),
          // Values (names, e-mail addresses) stay on one line: a long address
          // shrinks to fit instead of breaking in the middle of a word.
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(value, maxLines: 1, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
