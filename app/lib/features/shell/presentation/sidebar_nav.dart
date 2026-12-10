import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/account_tier.dart';
import '../../../core/branding/branding.dart';
import '../../../core/feature_flags/feature_flags.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/menu/menu_prefs.dart';
import '../../../core/notifications/notifications.dart';
import '../../../core/theme/app_brand_colors.dart';
import '../../../core/widgets/brand_image.dart';
import '../../../core/widgets/spinning_logo.dart';
import '../../../core/workspace/workspace_controller.dart';
import '../../../core/workspace/workspace_models.dart';
import '../../../core/theme/chawli_theme.dart';
import '../../../core/widgets/chawli_3d.dart';

class SidebarNavItem {
  const SidebarNavItem({required this.icon, required this.labelOf, required this.route, this.featureFlag});
  final IconData icon;
  final String Function(AppLocalizations) labelOf;
  final String route;

  /// When set, a Super Admin-disabled flag of this key hides this item — see FeatureFlagsService.FEATURE_FLAG_KEYS (backend).
  final String? featureFlag;

  String label(BuildContext context) => labelOf(AppLocalizations.of(context)!);
}

/// Main menu: the core tabs in the owner's order, plus the reference
/// design's Reports, Inventory, Land Records, AI Assistant, Help and About.
/// Every entry is a real, built, data-backed screen. The Old Dashboard (the
/// full widget dashboard), Milk Records and Saved Reports have their own menu
/// entries (2026-12-11), so each opens straight from the menu, not only from
/// search; the new Home stays the Dashboard entry.
const sidebarNavItems = <SidebarNavItem>[
  SidebarNavItem(icon: Icons.dashboard_rounded, labelOf: _navDashboard, route: '/dashboard'),
  SidebarNavItem(icon: Icons.space_dashboard_rounded, labelOf: _navOldDashboard, route: '/old-dashboard'),
  SidebarNavItem(icon: Icons.pets_rounded, labelOf: _navGoatFarm, route: '/goat-farm'),
  SidebarNavItem(icon: Icons.water_drop_rounded, labelOf: _navMilkRecords, route: '/milk-records', featureFlag: 'milk_records'),
  SidebarNavItem(icon: Icons.grass_rounded, labelOf: _navCrops, route: '/crops', featureFlag: 'crops'),
  SidebarNavItem(icon: Icons.home_rounded, labelOf: _navHouseholdAccounts, route: '/household', featureFlag: 'household_accounts'),
  SidebarNavItem(icon: Icons.folder_copy_rounded, labelOf: _navMyRecords, route: '/records'),
  SidebarNavItem(icon: Icons.document_scanner_rounded, labelOf: _navScanner, route: '/scanner'),
  SidebarNavItem(icon: Icons.groups_rounded, labelOf: _navStaff, route: '/staff'),
  SidebarNavItem(icon: Icons.people_alt_rounded, labelOf: _navContacts, route: '/contacts'),
  SidebarNavItem(icon: Icons.account_balance_rounded, labelOf: _navAccounts, route: '/accounts'),
  SidebarNavItem(icon: Icons.receipt_long_rounded, labelOf: _navInvoices, route: '/invoices'),
  SidebarNavItem(icon: Icons.insights_rounded, labelOf: _navReports, route: '/reports'),
  SidebarNavItem(icon: Icons.bookmark_rounded, labelOf: _navSavedReports, route: '/saved-reports'),
  SidebarNavItem(icon: Icons.inventory_2_rounded, labelOf: _navInventory, route: '/inventory', featureFlag: 'inventory'),
  SidebarNavItem(icon: Icons.landscape_rounded, labelOf: _navLandRecords, route: '/land'),
  SidebarNavItem(icon: Icons.settings_rounded, labelOf: _navSettings, route: '/settings'),
  SidebarNavItem(icon: Icons.notifications_rounded, labelOf: _navNotifications, route: '/notifications'),
  SidebarNavItem(icon: Icons.smart_toy_rounded, labelOf: _navAiAssistant, route: '/ai-assistant', featureFlag: 'ai_assistant'),
  SidebarNavItem(icon: Icons.calculate_rounded, labelOf: _navCalculator, route: '/calculator'),
  SidebarNavItem(icon: Icons.help_outline_rounded, labelOf: _navHelp, route: '/help'),
  SidebarNavItem(icon: Icons.info_outline_rounded, labelOf: _navAbout, route: '/about'),
];

/// Admin Panel (Admin and Super Admin): people and tiers of the workspace.
const adminPanelNavItem = SidebarNavItem(icon: Icons.admin_panel_settings_rounded, labelOf: _navAdminPanel, route: '/admin-panel');

/// Super Admin Panel (Super Admin only): the platform console.
const adminConsoleNavItem = SidebarNavItem(icon: Icons.shield_rounded, labelOf: _navSuperAdminPanel, route: '/admin');

/// The panels [tier] may open, shown after the main menu.
List<SidebarNavItem> tierPanelNavItems(AccountTier? tier) => [
  if (tier?.canOpenAdminPanel ?? false) adminPanelNavItem,
  if (tier?.canOpenSuperAdminPanel ?? false) adminConsoleNavItem,
];

/// Whether [tier] may open a main-menu page (Client accounts have no Staff page).
bool tierAllowsRoute(AccountTier? tier, String route) => route != '/staff' || (tier?.canOpenStaff ?? true);

// Top-level tear-offs (not closures) so the nav item lists above can stay const.
String _navDashboard(AppLocalizations l10n) => l10n.navDashboard;
String _navOldDashboard(AppLocalizations l10n) => l10n.navOldDashboard;
String _navHouseholdAccounts(AppLocalizations l10n) => l10n.navHouseholdAccounts;
String _navMyRecords(AppLocalizations l10n) => l10n.navMyRecords;
String _navScanner(AppLocalizations l10n) => l10n.navScanner;
String _navGoatFarm(AppLocalizations l10n) => l10n.navGoatFarm;
String _navCrops(AppLocalizations l10n) => l10n.navCrops;
String _navLandRecords(AppLocalizations l10n) => l10n.navLandRecords;
String _navInventory(AppLocalizations l10n) => l10n.navInventory;
String _navMilkRecords(AppLocalizations l10n) => l10n.navMilkRecords;
String _navContacts(AppLocalizations l10n) => l10n.navContacts;
String _navAccounts(AppLocalizations l10n) => l10n.navAccounts;
String _navInvoices(AppLocalizations l10n) => l10n.navInvoices;
String _navReports(AppLocalizations l10n) => l10n.navReports;
String _navSavedReports(AppLocalizations l10n) => l10n.navSavedReports;
String _navAiAssistant(AppLocalizations l10n) => l10n.navAiAssistant;
String _navNotifications(AppLocalizations l10n) => l10n.navNotifications;
String _navCalculator(AppLocalizations l10n) => l10n.navCalculator;
String _navStaff(AppLocalizations l10n) => l10n.navStaff;
String _navHelp(AppLocalizations l10n) => l10n.navHelp;
String _navAbout(AppLocalizations l10n) => l10n.navAbout;
String _navSettings(AppLocalizations l10n) => l10n.navSettings;
String _navAdminPanel(AppLocalizations l10n) => l10n.navAdminPanel;
String _navSuperAdminPanel(AppLocalizations l10n) => l10n.navSuperAdminPanel;

class SidebarNav extends ConsumerWidget {
  const SidebarNav({super.key, required this.currentRoute, required this.onSelect});

  final String currentRoute;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(menuPrefsProvider);
    final tier = ref.watch(accountTierProvider);
    final items = [
      ...prefs
          .arrange(sidebarNavItems, (item) => item.route)
          .where((item) => !prefs.isHidden(item.route) && tierAllowsRoute(tier, item.route) && (item.featureFlag == null || isFeatureEnabled(ref, item.featureFlag!))),
      ...tierPanelNavItems(tier),
    ];
    final brand = AppBrandColors.of(context);
    final workspaceState = ref.watch(workspaceControllerProvider);
    final workspaceName = workspaceState is WorkspaceSelected ? workspaceState.workspace.name : context.l10n.appTitle;
    final unread = ref.watch(unreadCountProvider).value ?? 0;

    // Same leather texture as the screens, edged with a thin gold line.
    return Container(
      width: 248,
      decoration: BoxDecoration(
        border: BorderDirectional(end: BorderSide(color: ChawliColors.gold.withValues(alpha: 0.6), width: 1.2)),
      ),
      child: ChawliBackground(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SidebarHeader(workspaceName: workspaceName, flatBadge: brand.kpiSurface != null, badgeColor: brand.profit),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                children: [
                  for (final item in items)
                    _NavTile(
                      item: item,
                      isActive: currentRoute == item.route || currentRoute.startsWith('${item.route}/'),
                      badgeCount: item.route == '/notifications' ? unread : 0,
                      glow: brand.sidebarEnd != null,
                      onTap: () => onSelect(item.route),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Logo (the client's `logo.png` when supplied, otherwise a paw badge),
/// the workspace name and the one-line product subtitle, centered.
class _SidebarHeader extends ConsumerWidget {
  const _SidebarHeader({required this.workspaceName, required this.flatBadge, required this.badgeColor});
  final String workspaceName;
  final bool flatBadge;
  final Color badgeColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branding = ref.watch(brandingProvider).value;
    final monogram = branding?.monogram;
    // An uploaded logo wins, then the owner's monogram, then the bundled emblem.
    final showMonogram = !(branding?.has(BrandSlot.logo) ?? false) && monogram != null && monogram.isNotEmpty;
    // The outlined-KPI themes (currently only Luxury Black & Gold) use a flat
    // single-accent badge instead of this blue gradient, so the placeholder
    // logo stays on-brand with a gold/black palette.
    final placeholder = Container(
      decoration: BoxDecoration(
        // Raised metallic gold badge with dark text (never white on gold).
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF6D891), Color(0xFFE4BE73), Color(0xFFC79A48)],
        ),
        border: Border.all(color: ChawliColors.goldBorderOnGold, width: 1.2),
        boxShadow: [BoxShadow(color: ChawliColors.shadow(0.6), blurRadius: 10, offset: const Offset(0, 4))],
        borderRadius: BorderRadius.circular(18),
      ),
      child: monogram == null || monogram.isEmpty
          ? Icon(Icons.pets_rounded, color: ChawliColors.onGold, size: 34)
          : Center(
              child: Text(
                monogram,
                textDirection: TextDirection.ltr,
                style: TextStyle(color: ChawliColors.onGold, fontWeight: FontWeight.w800, fontSize: monogram.length > 2 ? 24 : 30, letterSpacing: 1),
              ),
            ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Column(
        children: [
          showMonogram
              ? SizedBox(width: 88, height: 88, child: placeholder)
              : SpinningLogo(
                  child: BrandImage('logo.jpg', fit: BoxFit.cover, fallback: placeholder),
                ),
          const SizedBox(height: 12),
          Text(
            workspaceName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: ChawliColors.goldHi, fontWeight: FontWeight.w800, fontSize: 18, height: 1.2),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.appSubtitle,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: ChawliColors.muted, fontSize: 12.5, height: 1.3),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.item, required this.isActive, required this.badgeCount, required this.glow, required this.onTap});

  final SidebarNavItem item;
  final bool isActive;
  final int badgeCount;
  final bool glow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Active: raised gold pill with dark text (as the bottom navigation);
    // inactive: 3D gold icon with cream text.
    final activeColor = ChawliColors.gold;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: isActive ? Border.all(color: ChawliColors.goldBorderOnGold) : null,
          boxShadow: isActive ? [BoxShadow(color: ChawliColors.shadow(0.7), blurRadius: 10, offset: const Offset(0, 4))] : null,
        ),
        child: Material(
          color: isActive ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  isActive ? Icon(item.icon, color: ChawliColors.onGold, size: 22) : Chawli3DIcon(item.icon, size: 22),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      item.label(context),
                      // Two lines before any ellipsis: "Reports & Analytics"
                      // and longer Urdu labels stay readable.
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isActive ? ChawliColors.onGold : ChawliColors.cream,
                        fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                        fontSize: 14,
                        height: 1.25,
                      ),
                    ),
                  ),
                  if (badgeCount > 0)
                    Container(
                      constraints: const BoxConstraints(minWidth: 20),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFFE53935), borderRadius: BorderRadius.circular(10)),
                      child: Text(
                        badgeCount > 99 ? '99+' : '$badgeCount',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
