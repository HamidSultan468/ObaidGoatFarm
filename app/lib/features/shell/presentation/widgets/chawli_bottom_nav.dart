import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/notifications/notifications.dart' show unreadCountProvider;
import '../../../../core/theme/chawli_theme.dart';
import '../../../../core/widgets/chawli_3d.dart';
import '../../../../core/widgets/chawli_icons.dart';

/// Fixed bottom navigation of the Chawli design (reference image): 5 tabs
/// (Home, Goat Farm, Connect AI, Notifications, Settings), 3D gold icon on
/// top, name below (sizes measured from the reference), dark green bar with a gold top border and thin
/// dividers. The active tab is a raised gold pill.
class ChawliBottomNav extends ConsumerWidget {
  const ChawliBottomNav({super.key, required this.currentRoute, required this.onSelect});

  final String currentRoute;
  final ValueChanged<String> onSelect;

  static final _tabs = <_Tab>[
    _Tab((l) => l.chwNavHome, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.house, size: s, dark: d), '/dashboard'),
    _Tab((l) => l.chwTabGoat, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.goat, size: s, dark: d), '/goat-farm'),
    _Tab((l) => l.chwNavConnectAi, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.connectAi, size: s, dark: d), '/ai-assistant'),
    _Tab((l) => l.chwNotifHeading, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.bell, size: s, dark: d), '/notifications'),
    _Tab((l) => l.chwNavSettings, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.gear, size: s, dark: d), '/settings'),
  ];

  bool _on(String route) => currentRoute == route || currentRoute.startsWith('$route/');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider).value ?? 0;
    // Measured from the reference image: 62 dp bar, 3 dp side margin, thin
    // gold border, dark green gradient; no divider beside the active pill.
    final divider = Container(width: 1, height: 38, color: const Color(0xFF0F2117), margin: const EdgeInsets.symmetric(horizontal: 0.5));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2D4534), Color(0xFF233829), Color(0xFF1C3427)],
          ),
          border: Border.all(color: ChawliColors.gold.withValues(alpha: 0.85), width: 1.2),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.7), blurRadius: 14, offset: const Offset(0, -4))],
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
                  for (var i = 0; i < _tabs.length; i++) ...[
                    if (i > 0) _on(_tabs[i].route) || _on(_tabs[i - 1].route) ? const SizedBox(width: 2) : divider,
                    Expanded(
                      child: _NavItem(
                        tab: _tabs[i],
                        active: _on(_tabs[i].route),
                        badge: _tabs[i].route == '/notifications' ? unread : 0,
                        onTap: () => onSelect(_tabs[i].route),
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

class _Tab {
  const _Tab(this.label, this.icon, this.route);
  final String Function(AppLocalizations) label;
  final Widget Function(double size, bool dark) icon;
  final String route;
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.tab, required this.active, required this.badge, required this.onTap});

  final _Tab tab;
  final bool active;
  final int badge;
  final VoidCallback onTap;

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

    return Semantics(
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
  }
}
