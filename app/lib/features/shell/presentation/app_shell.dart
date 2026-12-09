import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_models.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/reminders/reminders_controller.dart';
import '../../../core/theme/app_brand_colors.dart';
import '../../../core/theme/chawli_theme.dart';
import '../../../core/widgets/chawli_3d.dart';
import '../../../core/workspace/workspace_controller.dart';
import '../../../core/workspace/workspace_models.dart';
import 'sidebar_nav.dart';
import 'top_bar.dart';
import 'widgets/chawli_bottom_nav.dart';

/// Below this width the fixed sidebar becomes a drawer (NFR-4.7 — the
/// dashboard must work on phone-width viewports, not just desktop).
const _wideLayoutBreakpoint = 900.0;

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.child, required this.profile});

  final Widget child;
  final UserProfile profile;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  // Created once per shell lifetime — NOT inside build(). A key recreated on
  // every rebuild makes Flutter treat the Scaffold as a brand-new widget
  // (GlobalKey identity changed), unmounting it mid-animation, so the drawer
  // this key is meant to open/close never visibly opens.
  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    ref.watch(remindersSyncProvider); // schedules free local reminders once per session — see reminders_controller.dart
    final currentRoute = GoRouterState.of(context).matchedLocation;
    final isPlatformAdmin = widget.profile.globalRole == 'SUPER_ADMIN_OWNER' || widget.profile.globalRole == 'ADMIN';
    final profile = widget.profile;
    final child = widget.child;

    void onLogout() => ref.read(authControllerProvider.notifier).logout();
    void onSelect(String route) => context.go(route);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _wideLayoutBreakpoint;
        final sidebar = SidebarNav(currentRoute: currentRoute, onSelect: onSelect, showAdminConsole: isPlatformAdmin);

        if (isWide) {
          return Scaffold(
            body: ChawliBackground(
              child: Row(
                children: [
                  sidebar,
                  Expanded(
                    child: Column(
                      children: [
                        const _TestModeBanner(),
                        TopBar(profile: profile, onLogout: onLogout),
                        Expanded(child: child),
                        const _ConfidentialFooter(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          key: scaffoldKey,
          drawer: Drawer(
            width: 248,
            child: SidebarNav(
              currentRoute: currentRoute,
              showAdminConsole: isPlatformAdmin,
              onSelect: (route) {
                scaffoldKey.currentState?.closeDrawer();
                onSelect(route);
              },
            ),
          ),
          // The Chawli home screen draws its own header (logo, title, Login,
          // Search), so the generic top bar and footer are not shown there.
          // Every other module sits on the same leather texture as the home
          // screen, so the whole app reads as one surface.
          body: currentRoute == '/dashboard'
              ? child
              : ChawliBackground(
                  child: Column(
                    children: [
                      const _TestModeBanner(),
                      // Keeps the top bar below the phone's status bar (the test
                      // banner pads itself, so only pad when it is not shown).
                      Expanded(
                        child: SafeArea(
                          top: !kAutoTestLogin,
                          bottom: false,
                          child: Column(
                            children: [
                              TopBar(profile: profile, onLogout: onLogout, onMenuTap: () => scaffoldKey.currentState?.openDrawer()),
                              Expanded(child: child),
                              const _ConfidentialFooter(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
          bottomNavigationBar: ChawliBottomNav(currentRoute: currentRoute, onSelect: onSelect),
        );
      },
    );
  }
}

/// A full-width strip (never squeezed into the top bar's row, which has no
/// spare room for it on a phone) shown only when this build skips login for
/// testing — see [kAutoTestLogin].
class _TestModeBanner extends StatelessWidget {
  const _TestModeBanner();

  @override
  Widget build(BuildContext context) {
    if (!kAutoTestLogin) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      color: Colors.orange.shade700,
      // Starts below the phone's status bar (clock / battery) instead of under it.
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 6, bottom: 6),
      child: Text(
        context.l10n.testModeBanner,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// A persistent confidentiality strip, shown only for themes that set
/// `AppBrandColors.confidentialFooter` (currently only Luxury Black & Gold) —
/// null everywhere else, so no other theme gains a footer it didn't have.
class _ConfidentialFooter extends ConsumerWidget {
  const _ConfidentialFooter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = AppBrandColors.of(context).confidentialFooter;
    if (accent == null) return const SizedBox.shrink();
    final workspaceState = ref.watch(workspaceControllerProvider);
    final workspaceName = workspaceState is WorkspaceSelected ? workspaceState.workspace.name.toUpperCase() : context.l10n.appTitle.toUpperCase();

    return Container(
      width: double.infinity,
      // A thin dark strip with a gold hairline, matching the leather screens.
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        border: Border(top: BorderSide(color: ChawliColors.gold.withValues(alpha: 0.35))),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        context.l10n.confidentialFooter(workspaceName),
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: accent, fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 1.2),
      ),
    );
  }
}
