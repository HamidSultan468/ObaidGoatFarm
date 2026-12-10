import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/layout/tab_layout.dart';
import '../../../../core/notifications/notifications.dart' show unreadCountProvider;
import '../../../../core/theme/chawli_theme.dart';
import '../../../../core/widgets/chawli_3d.dart';
import '../../../../core/widgets/chawli_icons.dart';

/// The bottom navigation tabs in their built-in order (the same routes as
/// [bottomNavRoutes]); Settings lists them to reorder.
final chawliNavTabs = <ChawliNavTab>[
  ChawliNavTab((l) => l.chwNavHome, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.house, size: s, dark: d), '/dashboard'),
  ChawliNavTab((l) => l.chwTabGoat, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.goat, size: s, dark: d), '/goat-farm'),
  ChawliNavTab((l) => l.chwNavConnectAi, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.connectAi, size: s, dark: d), '/ai-assistant'),
  ChawliNavTab((l) => l.chwNotifHeading, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.bell, size: s, dark: d), '/notifications'),
  ChawliNavTab((l) => l.chwNavSettings, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.gear, size: s, dark: d), '/settings'),
];

/// Fixed bottom navigation of the Chawli design (reference image): 5 tabs
/// (Home, Goat Farm, Connect AI, Notifications, Settings), 3D gold icon on
/// top, name below (sizes measured from the reference), dark green bar with a gold top border and thin
/// dividers. The active tab is a raised gold pill. The order is the user's
/// (Settings -> Touch to move tabs); with that switch on, a long press picks a
/// tab up and dropping it on another tab moves it there.
class ChawliBottomNav extends ConsumerWidget {
  const ChawliBottomNav({super.key, required this.currentRoute, required this.onSelect});

  final String currentRoute;
  final ValueChanged<String> onSelect;


  bool _on(String route) => currentRoute == route || currentRoute.startsWith('$route/');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider).value ?? 0;
    final tabs = arrangeByOrder(chawliNavTabs, (tab) => tab.route, ref.watch(navTabOrderProvider));
    final canMove = ref.watch(touchMoveTabsProvider);
    // Measured from the reference image: 62 dp bar, 3 dp side margin, thin
    // gold border, dark green gradient; no divider beside the active pill.
    final divider = Container(width: 1, height: 38, color: ChawliColors.palette.navDivider, margin: const EdgeInsets.symmetric(horizontal: 0.5));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: ChawliColors.palette.nav,
          ),
          border: Border.all(color: ChawliColors.gold.withValues(alpha: 0.85), width: 1.2),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
          boxShadow: [BoxShadow(color: ChawliColors.shadow(0.7), blurRadius: 14, offset: const Offset(0, -4))],
        ),
        // As in the reference, the bar's lower edge runs into the gesture
        // area: only the part of the inset that would cover the labels is added.
        child: Padding(
          padding: EdgeInsets.only(bottom: math.max(0, MediaQuery.viewPaddingOf(context).bottom - 10)),
          child: SizedBox(
            height: 58,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(3, 4.5, 3, 4.5),
              child: Row(
                children: [
                  for (var i = 0; i < tabs.length; i++) ...[
                    if (i > 0) _on(tabs[i].route) || _on(tabs[i - 1].route) ? const SizedBox(width: 2) : divider,
                    Expanded(
                      child: _NavItem(
                        tab: tabs[i],
                        active: _on(tabs[i].route),
                        badge: tabs[i].route == '/notifications' ? unread : 0,
                        onTap: () => onSelect(tabs[i].route),
                        canMove: canMove,
                        onDropped: (moved) => ref.read(navTabOrderProvider.notifier).move(moved, tabs[i].route),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ChawliNavTab {
  const ChawliNavTab(this.label, this.icon, this.route);
  final String Function(AppLocalizations) label;
  final Widget Function(double size, bool dark) icon;
  final String route;
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.tab, required this.active, required this.badge, required this.onTap, required this.canMove, required this.onDropped});

  final ChawliNavTab tab;
  final bool active;
  final int badge;
  final VoidCallback onTap;
  final bool canMove;
  final ValueChanged<String> onDropped;

  @override
  Widget build(BuildContext context) {
    final label = tab.label(context.l10n);
    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Badge(isLabelVisible: badge > 0, label: Text(badge > 99 ? '99+' : '$badge'), child: tab.icon(30, active)),
        const SizedBox(height: 1),
        // Side padding keeps neighbouring labels apart when a long label
        // (Urdu, or a large system text size) is scaled down to fit.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: active ? ChawliColors.onGold : ChawliColors.cream,
                height: 1.1,
              ),
            ),
          ),
        ),
      ],
    );

    final item = Semantics(
      button: true,
      selected: active,
      // The label names the tab (with the unread count, which the badge only
      // shows visually); the visible text below must not be announced twice,
      // so the children are excluded and the tap action is given here.
      label: badge > 0 ? '$label, $badge' : label,
      onTap: onTap,
      excludeSemantics: true,
      child: active
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Chawli3D(gold: true, radius: 7, onTap: onTap, child: content),
            )
          : InkWell(borderRadius: BorderRadius.circular(7), onTap: onTap, child: content),
    );
    if (!canMove) return item;
    return LayoutBuilder(
      builder: (context, constraints) => DragTarget<String>(
        onWillAcceptWithDetails: (details) => details.data != tab.route,
        onAcceptWithDetails: (details) => onDropped(details.data),
        builder: (context, candidates, _) => LongPressDraggable<String>(
          data: tab.route,
          feedback: Material(
            type: MaterialType.transparency,
            child: SizedBox(width: constraints.maxWidth, height: constraints.maxHeight, child: Opacity(opacity: 0.85, child: content)),
          ),
          childWhenDragging: Opacity(opacity: 0.35, child: item),
          child: candidates.isEmpty
              ? item
              : DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(7), border: Border.all(color: ChawliColors.goldHi, width: 2)),
                  child: item,
                ),
        ),
      ),
    );
  }
}
