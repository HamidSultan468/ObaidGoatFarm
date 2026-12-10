import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/admin/admin_controller.dart';
import '../../../core/admin/platform_admin.dart';
import '../../../core/api/api_error.dart';
import '../../../core/l10n/date_l10n.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/chawli_theme.dart';
import '../../../core/widgets/chawli_page.dart';
import '../../../core/widgets/date_field.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/widgets/form_dialog.dart';
import '../../settings/presentation/widgets/appearance_sections.dart' show themeName;

/// Super Admin only (D082). Every change here needs MFA on the account, like
/// the other owner operations; the server says so when it is missing.

Future<void> _run(BuildContext context, Future<void> Function() action, {required String done, required String failed}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    messenger.showSnackBar(SnackBar(content: Text(done)));
  } catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, failed))));
  }
}

/// Client licences: create a client, set its expiry, block or reopen it.
class LicensesSection extends ConsumerWidget {
  const LicensesSection({super.key});

  String _status(AppLocalizations l, ClientLicense license) => switch (license.problem) {
    'BLOCKED' => l.saStatusBlocked,
    'EXPIRED' => l.saStatusExpired,
    _ => l.saStatusActive,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final licensesAsync = ref.watch(licensesProvider);
    final repository = ref.read(platformAdminRepositoryProvider);

    Future<void> change(ClientLicense license, {String? status, DateTime? expiresAt}) => _run(
      context,
      () async {
        await repository.updateLicense(license.id, status: status, expiresAt: expiresAt);
        ref.invalidate(licensesProvider);
      },
      done: l10n.saLicenseSaved,
      failed: l10n.saLicenseFailed,
    );

    return ListView(
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            onPressed: () => showDialog<void>(context: context, builder: (_) => const _AddLicenseDialog()),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.saAddClient),
          ),
        ),
        const SizedBox(height: 12),
        licensesAsync.when(
          loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
          error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, l10n.saLoadFailed), onRetry: () => ref.invalidate(licensesProvider), busy: licensesAsync.isLoading),
          data: (licenses) => licenses.isEmpty
              ? ChawliEmptyState(icon: Icons.verified_user_rounded, message: l10n.saNoLicenses)
              : Column(
                  children: [
                    for (final license in licenses)
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: Text(license.clientName, style: Theme.of(context).textTheme.titleMedium)),
                                  Chip(label: Text(_status(l10n, license))),
                                ],
                              ),
                              if (license.workspaceName != null) Text(license.workspaceName!),
                              Text(l10n.saEndsOn(formatDateL10n(l10n.localeName, license.expiresAt)), style: Theme.of(context).textTheme.bodySmall),
                              Wrap(
                                alignment: WrapAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () async {
                                      final picked = await showDatePicker(context: context, initialDate: license.expiresAt, firstDate: DateTime(2020), lastDate: DateTime(2100));
                                      if (picked != null) await change(license, expiresAt: picked);
                                    },
                                    icon: const Icon(Icons.event_rounded),
                                    label: Text(l10n.saExtend),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => change(license, status: license.isBlocked ? 'ACTIVE' : 'BLOCKED'),
                                    icon: Icon(license.isBlocked ? Icons.lock_open_rounded : Icons.block_rounded),
                                    label: Text(license.isBlocked ? l10n.saReopen : l10n.saBlock),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _AddLicenseDialog extends ConsumerStatefulWidget {
  const _AddLicenseDialog();

  @override
  ConsumerState<_AddLicenseDialog> createState() => _AddLicenseDialogState();
}

class _AddLicenseDialogState extends ConsumerState<_AddLicenseDialog> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _notes = TextEditingController();
  String? _workspaceId;
  DateTime? _expiry = DateTime.now().add(const Duration(days: 365));

  @override
  void dispose() {
    for (final c in [_name, _email, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final workspaces = ref.watch(adminWorkspacesControllerProvider).value ?? const [];
    return FormDialog(
      title: l10n.saAddClient,
      submitLabel: l10n.commonSave,
      fallbackError: l10n.saLicenseFailed,
      validate: () {
        if (_name.text.trim().isEmpty) return l10n.saNeedName;
        if (_expiry == null) return l10n.saNeedExpiry;
        return null;
      },
      onSubmit: () async {
        await ref.read(platformAdminRepositoryProvider).createLicense(
          clientName: _name.text.trim(),
          expiresAt: _expiry!,
          contactEmail: _email.text.trim(),
          workspaceId: _workspaceId,
          notes: _notes.text.trim(),
        );
        ref.invalidate(licensesProvider);
      },
      children: [
        TextField(controller: _name, decoration: InputDecoration(labelText: l10n.saClientName)),
        TextField(controller: _email, keyboardType: TextInputType.emailAddress, textDirection: TextDirection.ltr, decoration: InputDecoration(labelText: l10n.saClientEmail)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String?>(
          initialValue: _workspaceId,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.saClientWorkspace),
          items: [
            DropdownMenuItem<String?>(value: null, child: Text(l10n.saNoWorkspace)),
            for (final w in workspaces) DropdownMenuItem<String?>(value: w.id, child: Text(w.name, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (value) => setState(() => _workspaceId = value),
        ),
        DateField(label: l10n.saExpiry, value: _expiry, onChanged: (d) => setState(() => _expiry = d), firstDate: DateTime(2020), lastDate: DateTime(2100)),
        TextField(controller: _notes, decoration: InputDecoration(labelText: l10n.saNotes), maxLines: 2),
      ],
    );
  }
}

/// The platform's default AI key and model, and the WhatsApp version.
class ProviderSettingsSection extends ConsumerWidget {
  const ProviderSettingsSection({super.key});

  static const _keys = ['AI_ANTHROPIC_API_KEY', 'AI_ANTHROPIC_MODEL', 'WHATSAPP_GRAPH_VERSION'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settingsAsync = ref.watch(platformSettingsProvider);
    final repository = ref.read(platformAdminRepositoryProvider);
    (String, String) names(String key) => switch (key) {
      'AI_ANTHROPIC_API_KEY' => (l10n.saSettingAiKey, l10n.saSettingAiKeyHelp),
      'AI_ANTHROPIC_MODEL' => (l10n.saSettingAiModel, l10n.saSettingAiModelHelp),
      _ => (l10n.saSettingWhatsapp, l10n.saSettingWhatsappHelp),
    };

    return settingsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, l10n.saLoadFailed), onRetry: () => ref.invalidate(platformSettingsProvider), busy: settingsAsync.isLoading),
      data: (settings) => ListView(
        children: [
          for (final setting in settings.where((s) => _keys.contains(s.key)))
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(names(setting.key).$1, style: Theme.of(context).textTheme.titleMedium),
                    Text(names(setting.key).$2, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Text(
                      setting.isSet ? (setting.shown ?? '') : l10n.saNotSet,
                      textDirection: setting.isSet ? TextDirection.ltr : null,
                      style: TextStyle(color: setting.isSet ? ChawliColors.goldHi : ChawliColors.muted, fontWeight: FontWeight.w700),
                    ),
                    Wrap(
                      alignment: WrapAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () => showDialog<void>(context: context, builder: (_) => _SettingDialog(setting: setting, title: names(setting.key).$1)),
                          icon: const Icon(Icons.edit_rounded),
                          label: Text(setting.isSet ? l10n.saChange : l10n.saSet),
                        ),
                        if (setting.isSet)
                          TextButton.icon(
                            onPressed: () => _run(
                              context,
                              () async {
                                await repository.clearSetting(setting.key);
                                ref.invalidate(platformSettingsProvider);
                              },
                              done: l10n.saSettingSaved,
                              failed: l10n.saSettingFailed,
                            ),
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: Text(l10n.saClear),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SettingDialog extends ConsumerStatefulWidget {
  const _SettingDialog({required this.setting, required this.title});
  final PlatformSettingInfo setting;
  final String title;

  @override
  ConsumerState<_SettingDialog> createState() => _SettingDialogState();
}

class _SettingDialogState extends ConsumerState<_SettingDialog> {
  final _value = TextEditingController();

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormDialog(
      title: widget.title,
      submitLabel: l10n.commonSave,
      fallbackError: l10n.saSettingFailed,
      validate: () => _value.text.trim().isEmpty ? l10n.saNeedName : null,
      onSubmit: () async {
        await ref.read(platformAdminRepositoryProvider).setSetting(widget.setting.key, _value.text.trim());
        ref.invalidate(platformSettingsProvider);
      },
      children: [
        TextField(
          controller: _value,
          obscureText: widget.setting.isSecret,
          autocorrect: false,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(labelText: l10n.saValue),
        ),
      ],
    );
  }
}

/// The leather colour for all clients: one of the three, or none (each client keeps its own).
class ThemeManagementSection extends ConsumerWidget {
  const ThemeManagementSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settingsAsync = ref.watch(platformSettingsProvider);
    final repository = ref.read(platformAdminRepositoryProvider);

    Future<void> save(Future<void> Function() action) => _run(
      context,
      () async {
        await action();
        ref.invalidate(platformSettingsProvider);
        ref.invalidate(appConfigProvider);
      },
      done: l10n.saSettingSaved,
      failed: l10n.saSettingFailed,
    );

    return settingsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, l10n.saLoadFailed), onRetry: () => ref.invalidate(platformSettingsProvider), busy: settingsAsync.isLoading),
      data: (settings) {
        final theme = settings.where((s) => s.key == 'APP_THEME').firstOrNull;
        final force = settings.where((s) => s.key == 'APP_THEME_FORCE').firstOrNull;
        final current = theme?.isSet == true ? theme!.shown : null;
        return ListView(
          children: [
            Text(l10n.saThemeHelp, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Card(
              child: RadioGroup<String?>(
                groupValue: current,
                onChanged: (value) => save(() => value == null ? repository.clearSetting('APP_THEME') : repository.setSetting('APP_THEME', value)),
                child: Column(
                  children: [
                    RadioListTile<String?>(value: null, title: Text(l10n.saThemeNone)),
                    for (final variant in ChawliThemeVariant.values) RadioListTile<String?>(value: variant.name, title: Text(themeName(l10n, variant))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: SwitchListTile(
                title: Text(l10n.saThemeForce),
                value: force?.shown == '1',
                onChanged: current == null ? null : (value) => save(() => repository.setSetting('APP_THEME_FORCE', value ? '1' : '0')),
              ),
            ),
          ],
        );
      },
    );
  }
}
