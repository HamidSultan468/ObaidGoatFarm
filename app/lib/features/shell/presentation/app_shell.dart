import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/accounting/accounting_controller.dart';
import '../../../core/admin/platform_admin.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_models.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/reminders/reminders_controller.dart';
import '../../../core/router/nav_history.dart';
import '../../../core/theme/app_brand_colors.dart';
import '../../../core/theme/chawli_theme.dart';
import '../../../core/widgets/chawli_3d.dart';
import '../../../core/workspace/workspace_controller.dart';
import '../../../core/workspace/workspace_models.dart';
import 'sidebar_nav.dart';
import 'top_bar.dart';
import 'widgets/chawli_bottom_nav.dart';
import 'widgets/history_buttons.dart';
import 'widgets/offline_banner.dart';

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
    ref.watch(recurringAutoRunProvider); // posts due recurring income/expense when the app opens (D076)
    // The Super Admin's theme for all clients (D082): fetched once signed in, then the appearance uses it.
    ref.listen(appConfigProvider, (_, next) => ref.read(platformThemeProvider.notifier).set(next.value));
    final routerState = GoRouterState.of(context);
    final currentRoute = routerState.matchedLocation;
    final location = routerState.uri.toString();
    // Every page the user opens is remembered so Back / Forward can return to it.
    final history = ref.read(navHistoryProvider)..visit(location);
    final canGoBack = history.canGoBack(location);
    final canGoForward = history.canGoForward;
    final profile = widget.profile;
    final child = widget.child;

    void onLogout() => ref.read(authControllerProvider.notifier).logout();
    void onSelect(String route) => context.go(route);

    // Back (the on-screen Back button, Android system Back, Alt+Left, a mouse
    // back button): close the drawer if it is open, otherwise return to the
    // previous page; on Home the system handles it (leaves the app).
    void onBack() {
      final scaffold = scaffoldKey.currentState;
      if (scaffold != null && scaffold.isDrawerOpen) {
        scaffold.closeDrawer();
        return;
      }
      // Null only on Home, where the system itself handles Back (canPop below).
      final target = ref.read(navHistoryProvider).back(location);
      if (target != null) context.go(target);
    }

    // Forward (the on-screen Forward button, Alt+Right, a mouse forward
    // button): the page that Back left, until another page is opened.
    void onForward() {
      final target = ref.read(navHistoryProvider).forward(location);
      if (target != null) context.go(target);
    }

    // Null callbacks dim the buttons (no page in that direction).
    final backAction = canGoBack ? onBack : null;
    final forwardAction = canGoForward ? onForward : null;
    // Read here, above the Scaffold: inside it the keyboard height is already
    // taken out of the page's MediaQuery. While typing, the strip steps aside
    // like the bottom navigation (which the keyboard covers).
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    Widget historyStrip() => keyboardOpen ? const SizedBox.shrink() : HistoryStrip(onBack: backAction, onForward: forwardAction);

    Widget withBack(Widget scaffold) => PopScope(
      // On Home the system may pop (an open drawer closes first, then the app
      // leaves); on every other page Back is handled here.
      canPop: currentRoute == homeRoute,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack();
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true): () {
            if (currentRoute != homeRoute) onBack();
          },
          const SingleActivator(LogicalKeyboardKey.arrowRight, alt: true): onForward,
        },
        // Gives the shortcut a focus to listen on when no field has focus.
        child: Focus(
          autofocus: true,
          child: Listener(
            onPointerDown: (event) {
              if (event.buttons == kBackMouseButton && currentRoute != homeRoute) onBack();
              if (event.buttons == kForwardMouseButton) onForward();
            },
            child: scaffold,
          ),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _wideLayoutBreakpoint;
        final sidebar = SidebarNav(currentRoute: currentRoute, onSelect: onSelect);

        if (isWide) {
          return withBack(Scaffold(
            body: ChawliBackground(
              child: Row(
                children: [
                  sidebar,
                  Expanded(
                    child: Column(
                      children: [
                        const _TestModeBanner(),
                        TopBar(profile: profile, onLogout: onLogout, onBack: backAction, onForward: forwardAction),
                        const OfflineBanner(),
                        Expanded(child: child),
                        const _ConfidentialFooter(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ));
        }

        return withBack(Scaffold(
          key: scaffoldKey,
          drawer: Drawer(
            width: 248,
            child: SidebarNav(
              currentRoute: currentRoute,
              onSelect: (route) {
                scaffoldKey.currentState?.closeDrawer();
                onSelect(route);
              },
            ),
          ),
          // The Chawli home screen draws its own header (logo, title, Login,
          // Search), so the generic top bar and footer are not shown there.
          // Every other module sits on the same leather texture as the home
          // screen, so the whole app reads as one surface. Back / Forward sit
          // just above the bottom navigation on every page (same place on
          // Home), on the same texture.
          body: currentRoute == '/dashboard'
              ? ChawliBackground(
                  child: Column(
                    children: [
                      Expanded(child: OfflineBannerFrame(child: child)),
                      historyStrip(),
                    ],
                  ),
                )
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
                              const OfflineBanner(),
                              Expanded(child: child),
                              const _ConfidentialFooter(),
                              historyStrip(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
          bottomNavigationBar: ChawliBottomNav(currentRoute: currentRoute, onSelect: onSelect),
        ));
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
        color: ChawliColors.palette.isDay ? ChawliColors.cardLo.withValues(alpha: 0.9) : Colors.black.withValues(alpha: 0.45),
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
