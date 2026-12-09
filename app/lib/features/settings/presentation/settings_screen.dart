import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_models.dart';
import '../../../core/l10n/domain_labels.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/widgets/form_dialog.dart';
import '../../../core/workspace/workspace_controller.dart';
import '../../../core/workspace/workspace_models.dart';
import 'widgets/ai_settings_section.dart';
import 'widgets/backup_section.dart';
import 'widgets/branding_section.dart';
import 'widgets/farming_tips_section.dart';
import 'widgets/font_section.dart';
import 'widgets/language_section.dart';
import 'widgets/local_reminders_section.dart';
import 'widgets/menu_section.dart';
import 'widgets/mfa_section.dart';
import 'widgets/notification_preferences_card.dart';
import 'widgets/sessions_section.dart';
import 'widgets/whatsapp_section.dart';
import '../../../core/l10n/l10n_context.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final profile = authState is AuthAuthenticated ? authState.profile : null;
    final workspaceState = ref.watch(workspaceControllerProvider);
    final workspace = workspaceState is WorkspaceSelected ? workspaceState.workspace : null;

    final l10n = context.l10n;
    final canManage = workspace != null && workspace.canManage;
    final canNotify = workspace != null && const ['OWNER', 'ADMIN', 'MANAGER', 'STAFF'].contains(workspace.myRole);

    Widget tab(List<Widget> children) => SingleChildScrollView(
      padding: const EdgeInsets.only(top: 16, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final child in children) ...[child, const SizedBox(height: 16)]],
      ),
    );

    final tabs = <(String, Widget)>[
      (l10n.settingsAccountSection, tab([if (profile != null) _AccountCard(profile: profile), const LanguageSection()])),
      (l10n.seFonts, tab([const FontSection()])),
      (l10n.seBranding, tab([const BrandingSection()])),
      (l10n.seMenu, tab([const MenuSection()])),
      (l10n.navNotifications, tab([const NotificationPreferencesCard(), const LocalRemindersSection(), if (canNotify) WhatsAppSection(canManage: workspace.canManage)])),
      if (canManage)
        (l10n.seTabWorkspace, tab([BackupSection(isOwner: workspace.myRole == 'OWNER'), const AiSettingsSection(), const FarmingTipsSection()])),
      (l10n.seTabSecurity, tab([if (profile != null) MfaSection(profile: profile), const SessionsSection()])),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.settingsTitle, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: [for (final t in tabs) Tab(text: t.$1)]),
            Expanded(child: TabBarView(children: [for (final t in tabs) t.$2])),
          ],
        ),
      ),
    );
  }
}

class _AccountCard extends ConsumerWidget {
  const _AccountCard({required this.profile});
  final UserProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.settingsAccountSection, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            _InfoRow(label: context.l10n.seName, value: profile.fullName),
            _InfoRow(label: context.l10n.commonEmail, value: profile.email),
            _InfoRow(label: context.l10n.sePlatformRole, value: enumLabel(context.l10n, profile.globalRole)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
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
