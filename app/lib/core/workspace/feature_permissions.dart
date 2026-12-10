import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../l10n/l10n_context.dart';
import '../widgets/chawli_page.dart';

/// The features an owner or admin can turn off per member (D079). The server
/// refuses a turned-off feature on every request; the app also keeps its
/// pages from opening and says why.
const appFeatures = ['GOAT_FARM', 'AGRICULTURE', 'INVENTORY', 'LAND', 'ACCOUNTS', 'REPORTS', 'BACKUP', 'SETTINGS'];

/// The feature a page belongs to, or null for pages every member may open.
/// Settings keeps the member's own account and language pages open, so
/// nobody is locked out of changing their own password or language.
String? featureForRoute(String path) {
  bool under(String base) => path == base || path.startsWith('$base/');
  if (under('/goat-farm') || under('/milk-records')) return 'GOAT_FARM';
  if (under('/crops')) return 'AGRICULTURE';
  if (under('/inventory')) return 'INVENTORY';
  if (under('/land')) return 'LAND';
  if (under('/accounts') || under('/contacts') || under('/invoices')) return 'ACCOUNTS';
  if (under('/reports') || under('/saved-reports')) return 'REPORTS';
  if (under('/settings') && path != '/settings/account' && path != '/settings/language') return 'SETTINGS';
  return null;
}

String featureLabel(AppLocalizations l, String feature) => switch (feature) {
  'GOAT_FARM' => l.pmGoatFarm,
  'AGRICULTURE' => l.pmAgriculture,
  'INVENTORY' => l.pmInventory,
  'LAND' => l.pmLand,
  'ACCOUNTS' => l.pmAccounts,
  'REPORTS' => l.pmReports,
  'BACKUP' => l.pmBackup,
  _ => l.pmSettings,
};

/// Shown instead of a page whose feature is turned off for this member.
class NoPermissionScreen extends StatelessWidget {
  const NoPermissionScreen({super.key, required this.feature, required this.onHome});
  final String feature;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        ChawliPageHeader(title: l10n.pmTitle),
        const SizedBox(height: 16),
        ChawliEmptyState(
          icon: Icons.lock_rounded,
          message: l10n.pmBody(featureLabel(l10n, feature)),
          action: FilledButton.icon(onPressed: onHome, icon: const Icon(Icons.home_rounded), label: Text(l10n.pmGoHome)),
        ),
      ],
    );
  }
}
