import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_models.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/chawli_page.dart';
import '../../../core/workspace/workspace_controller.dart';
import '../../../core/workspace/workspace_models.dart';
import 'settings_screen.dart';
import 'widgets/ai_settings_section.dart';
import 'widgets/appearance_sections.dart';
import 'widgets/backup_destinations_section.dart';
import 'widgets/backup_section.dart';
import 'widgets/branding_section.dart';
import 'widgets/farming_tips_section.dart';
import 'widgets/font_section.dart';
import 'widgets/language_section.dart';
import 'widgets/layout_sections.dart';
import 'widgets/local_reminders_section.dart';
import 'widgets/menu_section.dart';
import 'widgets/mfa_section.dart';
import 'widgets/notification_preferences_card.dart';
import 'widgets/sessions_section.dart';
import 'widgets/weather_section.dart';
import 'widgets/whatsapp_section.dart';

/// One Settings page (`/settings/<id>`): its title and its cards stacked
/// vertically. There is no on-screen back arrow; the Back button returns to
/// the Settings list.
class SettingsSectionScreen extends ConsumerWidget {
  const SettingsSectionScreen({super.key, required this.section});

  final SettingsSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final authState = ref.watch(authControllerProvider);
    final profile = authState is AuthAuthenticated ? authState.profile : null;
    final workspaceState = ref.watch(workspaceControllerProvider);
    final workspace = workspaceState is WorkspaceSelected ? workspaceState.workspace : null;
    final canNotify = workspace != null && const ['OWNER', 'ADMIN', 'MANAGER', 'STAFF'].contains(workspace.myRole);

    final cards = <Widget>[
      ...switch (section) {
        SettingsSection.account => [if (profile != null) AccountCard(profile: profile)],
        SettingsSection.language => const [LanguageSection()],
        SettingsSection.startup => const [StartupSection()],
        SettingsSection.themes => const [ThemeSection()],
        SettingsSection.dayNight => const [DayNightSection()],
        SettingsSection.designs => const [DesignSection()],
        SettingsSection.fonts => const [FontFamilySection(), FontSection()],
        SettingsSection.dashboard => [const DashboardCustomizationSection(), if (workspace != null) WeatherSection(canManage: workspace.canManage)],
        SettingsSection.touchMove => const [TouchMoveSection()],
        SettingsSection.menu => const [MenuSection()],
        SettingsSection.branding => const [BrandingSection()],
        SettingsSection.notifications => [
          const NotificationPreferencesCard(),
          const LocalRemindersSection(),
          if (canNotify) WhatsAppSection(canManage: workspace.canManage),
        ],
        SettingsSection.workspace => [
          if (workspace != null && workspace.canManage) ...[
            BackupSection(isOwner: workspace.myRole == 'OWNER'),
            BackupDestinationsSection(isOwner: workspace.myRole == 'OWNER'),
            const AiSettingsSection(),
            const FarmingTipsSection(),
          ],
        ],
        SettingsSection.security => [if (profile != null) MfaSection(profile: profile), const SessionsSection()],
        // The panels have their own screens (see SettingsSection.route).
        SettingsSection.adminPanel || SettingsSection.superAdminPanel => const <Widget>[],
      },
    ];

    return settingsColumn(
      children: [
        ChawliPageHeader(title: settingsSectionTitle(l10n, section), subtitle: settingsSectionSubtitle(l10n, section)),
        for (final card in cards) ...[card, const SizedBox(height: 16)],
      ],
    );
  }
}
