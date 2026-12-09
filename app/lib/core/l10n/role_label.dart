import 'generated/app_localizations.dart';

/// A role enum value ("OWNER") shown in the current language — never a
/// hardcoded or fabricated label; an unknown value is shown as received.
String roleLabel(AppLocalizations l10n, String role) => switch (role) {
  'OWNER' => l10n.roleOwner,
  'ADMIN' => l10n.roleAdmin,
  'MANAGER' => l10n.roleManager,
  'ACCOUNTANT' => l10n.roleAccountant,
  'STAFF' => l10n.roleStaff,
  'VIEWER' => l10n.roleViewer,
  'SUPER_ADMIN_OWNER' => l10n.roleSuperAdmin,
  _ => role,
};
