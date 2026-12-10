import '../auth/account_tier.dart';
import 'generated/app_localizations.dart';

/// The account tier's name in the current language.
String tierLabel(AppLocalizations l10n, AccountTier tier) => switch (tier) {
  AccountTier.superAdmin => l10n.tierSuperAdmin,
  AccountTier.admin => l10n.tierAdmin,
  AccountTier.managerialStaff => l10n.tierManagerialStaff,
  AccountTier.client => l10n.tierClient,
};

/// One line on what the tier may do, in the current language.
String tierDescription(AppLocalizations l10n, AccountTier tier) => switch (tier) {
  AccountTier.superAdmin => l10n.tierSuperAdminDesc,
  AccountTier.admin => l10n.tierAdminDesc,
  AccountTier.managerialStaff => l10n.tierManagerialStaffDesc,
  AccountTier.client => l10n.tierClientDesc,
};
