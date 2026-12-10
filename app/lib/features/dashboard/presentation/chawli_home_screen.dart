import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/accounting/accounting_controller.dart';
import '../../../core/accounting/money_format.dart';
import '../../../core/auth/account_tier.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_models.dart';
import '../../../core/farming_tips/farming_tips.dart';
import '../../../core/home/home_alerts.dart';
import '../../../core/inventory/inventory.dart';
import '../../../core/l10n/domain_labels.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/tier_label.dart';
import '../../../core/notifications/notifications.dart';
import '../../../core/layout/home_layout.dart';
import '../../../core/layout/tab_layout.dart';
import '../../../core/theme/chawli_theme.dart';
import '../../../core/weather/weather.dart';
import '../../../core/widgets/brand_banner.dart';
import '../../../core/widgets/chawli_3d.dart';
import '../../../core/widgets/chawli_icons.dart';
import '../../../core/widgets/coin_logo.dart';
import '../../../core/workspace/workspace_controller.dart';
import '../../../core/workspace/workspace_models.dart';
import '../../notifications/presentation/widgets/notification_bell.dart';
import '../../shell/presentation/widgets/global_search_field.dart';
import 'widgets/home_detail_dialogs.dart';
import 'widgets/quick_actions_card.dart';

/// Layout measured from the approved reference image (reference/home.jpg,
/// 520 x 1136 px). Every value is reference pixels x 0.75 = dp on a 390 dp
/// wide phone. The canvas runs from the bottom of the status bar to the top
/// of the bottom navigation.
class _L {
  _L._();
  static const double width = 390;
  static const double height = headerHeight + row1Height + row2Height + notifHeight + bankHeight + bottomHeight + gaps;
  static const double side = 29.25;

  // Header (coin | title + Login | Search).
  static const double headerHeight = 73.5;
  static const double coinStart = 24;
  static const double coinWidth = 81;
  static const double titleStart = 113.25;
  static const double titleTop = 14;
  static const double titleSize = 23;
  static const double loginStart = 243.75;
  static const double loginTop = 15.75;
  static const double loginWidth = 65.25;
  static const double loginHeight = 20.25;
  static const double searchStart = 324;
  static const double searchTop = 15.75;
  static const double searchWidth = 40.5;
  static const double searchHeight = 39;

  // Vertical sections (heights) and the gaps between them, top to bottom.
  static const double gapHeaderGrid = 11.25;
  static const double row1Height = 80.25;
  static const double rowGap = 15;
  static const double row2Height = 88.5;
  static const double gapGridNotif = 16.5;
  static const double notifHeight = 180;
  static const double gapNotifBank = 13.5;
  static const double bankHeight = 135.75;
  static const double gapBankBottom = 15.75;
  static const double bottomHeight = 102;
  static const double gapBottomNav = 12;
  static const double colGap = 11;
  static const double bottomGap = 12.75;

  static const double gaps = gapHeaderGrid + rowGap + gapGridNotif + gapNotifBank + gapBankBottom + gapBottomNav;
}

/// Text colours of the reference image, from the active palette (the Night
/// emerald values are the measured ones; Day and the other themes adapt).
Color get _cream => ChawliColors.palette.homeText;
Color get _onGold => ChawliColors.onGold;
List<Shadow> get _textShadow =>
    ChawliDesign.shadowFactor > 0 ? [Shadow(color: ChawliColors.palette.homeTextShadow, offset: const Offset(0, 1), blurRadius: 1.5)] : const [];

/// A line of fixed height whose content shrinks (never overflows) when a
/// language needs more room, so every card keeps the measured size.
Widget _fit(double height, Widget child, {AlignmentGeometry alignment = AlignmentDirectional.centerStart}) => SizedBox(
  height: height,
  child: FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: child),
);

/// [family] null = the reference lettering; otherwise a bundled font the user
/// chose for the tiles (Settings → Dashboard customization).
TextStyle _ui(double size, {FontWeight weight = FontWeight.w400, Color? color, double height = 1.15, String? family}) => TextStyle(
  fontFamily: family ?? kChawliUiFont,
  fontSize: size,
  fontWeight: weight,
  // The reference lettering is Roboto at about 88 % width (semi-condensed).
  fontVariations: family == null ? [const FontVariation('wdth', 88), FontVariation('wght', weight.value.toDouble())] : null,
  color: color ?? _cream,
  height: height,
  shadows: _textShadow,
);

/// Home of the Chawli design, a measured copy of the approved reference
/// image: header (coin logo | title | Login | Search), 2x3 tabs,
/// Notifications, Bank Management and the three bottom cards. The bottom
/// navigation is provided by the app shell. Every visible label is localised
/// (English/Urdu) and mirrors in right-to-left.
///
/// The reference layout is drawn on a 390 x 754.5 dp canvas. When the screen
/// is shorter (tall status bar, gesture bar) the whole canvas is scaled down
/// evenly so every proportion stays the same; on very short screens (landscape)
/// it scrolls instead.
class ChawliHomeScreen extends ConsumerWidget {
  const ChawliHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = ref.watch(homeLayoutProvider);
    final tier = ref.watch(accountTierProvider);
    final rows = layout.rows(_visibleTiles(layout, tier));
    return ChawliBackground(
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final fit = _Fit.of(constraints.maxWidth, constraints.maxHeight, rows: rows.length);
            // The canvas is a measured artboard scaled as one piece, and every
            // label in it is already fitted to its slot; a larger system text
            // size would only push the header title into the login pill, so
            // text inside the canvas keeps the design size.
            final canvas = MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1,
              child: SizedBox(
                width: _L.width,
                height: fit.canvasHeight,
                child: _Canvas(gapScale: fit.gapScale, rows: rows),
              ),
            );
            final box = SizedBox(
              width: _L.width * fit.scale,
              height: fit.canvasHeight * fit.scale,
              child: FittedBox(child: canvas),
            );
            return fit.scroll ? SingleChildScrollView(child: Center(child: box)) : Align(alignment: Alignment.topCenter, child: box);
          },
        ),
      ),
    );
  }
}

/// How the measured canvas fits the space between the status bar and the
/// bottom navigation. Cards always keep their exact proportions. On a shorter
/// screen the whole canvas is first scaled down a little (at most 2.5 %, so
/// the side margins stay close to the reference), then the gaps between the
/// sections shrink (to no less than 60 %); only after that does the scale go
/// further down. Very short screens (landscape) scroll instead.
class _Fit {
  const _Fit(this.scale, this.gapScale, this.canvasHeight, {this.scroll = false});
  final double scale;
  final double gapScale;
  final double canvasHeight;
  final bool scroll;

  /// [rows] = tile rows on Home (2 in the reference; more when the user made
  /// tiles larger, fewer when there are fewer tiles).
  static _Fit of(double width, double height, {int rows = 2}) {
    // Wider screens (tablets, a resized desktop window) may scale the canvas
    // up as a whole, limited by the height, instead of leaving it phone-sized.
    final byWidth = width / _L.width;
    final fixed = _L.height - _L.gaps + _gridHeight(rows) - (_L.row1Height + _L.row2Height);
    final gaps = _L.gaps + _L.rowGap * (math.max(rows, 1) - 2);
    var scale = math.min(byWidth, math.max(0.975, height / (fixed + gaps)));
    var gapScale = ((height / scale - fixed) / gaps).clamp(0.6, 1.0);
    if ((fixed + gaps * gapScale) * scale > height) {
      scale = math.min(byWidth, height / (fixed + gaps * 0.6));
      gapScale = 0.6;
    }
    if (scale < 0.8) return _Fit(byWidth, 1, fixed + gaps, scroll: true);
    return _Fit(scale, gapScale, fixed + gaps * gapScale);
  }
}

/// Height of tile row [index]: the reference's two rows, then the second
/// row's height for every further row.
double _rowHeight(int index) => index == 0 ? _L.row1Height : _L.row2Height;

/// Total height of [rows] tile rows, without the gaps between them.
double _gridHeight(int rows) {
  var total = 0.0;
  for (var i = 0; i < rows; i++) {
    total += _rowHeight(i);
  }
  return total;
}

class _Canvas extends StatelessWidget {
  const _Canvas({required this.gapScale, required this.rows});
  final double gapScale;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    SizedBox gap(double value) => SizedBox(height: value * gapScale);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _L.side),
      child: Column(
        children: [
          // The header spans the full canvas width (its positions are measured from the edges).
          const SizedBox(
            height: _L.headerHeight,
            child: OverflowBox(minWidth: _L.width, maxWidth: _L.width, child: _Header()),
          ),
          gap(_L.gapHeaderGrid),
          _TabsGrid(gapScale: gapScale, rows: rows),
          gap(_L.gapGridNotif),
          const SizedBox(height: _L.notifHeight, child: _NotificationsCard()),
          gap(_L.gapNotifBank),
          const SizedBox(height: _L.bankHeight, child: _BankCard()),
          gap(_L.gapBankBottom),
          const SizedBox(height: _L.bottomHeight, child: _BottomCards()),
          gap(_L.gapBottomNav),
        ],
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  /// The header "Login" pill. On this screen the user is always signed in
  /// (the router only shows it to signed-in users), so it offers Logout;
  /// logging out returns to the Login screen.
  Future<void> _onLoginPill(BuildContext context, WidgetRef ref) async {
    final authState = ref.read(authControllerProvider);
    if (authState is! AuthAuthenticated) {
      context.go('/login');
      return;
    }
    final l10n = context.l10n;
    final logout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: ChawliColors.cardMid,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: ChawliColors.gold, width: 1.5),
        ),
        icon: const Chawli3DIcon(Icons.account_circle_rounded, size: 40),
        title: Text(
          l10n.chwSignedIn,
          style: TextStyle(color: ChawliColors.gold, fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              authState.profile.email,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: TextStyle(color: ChawliColors.text),
            ),
            if (ref.read(accountTierProvider) case final tier?) ...[
              const SizedBox(height: 8),
              Text(
                l10n.tierSignedInAs(tierLabel(l10n, tier)),
                textAlign: TextAlign.center,
                style: TextStyle(color: ChawliColors.gold, fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel, style: TextStyle(color: ChawliColors.muted)),
          ),
          FilledButton.icon(onPressed: () => Navigator.pop(dialogContext, true), icon: const Icon(Icons.logout_rounded), label: Text(l10n.chwLogout)),
        ],
      ),
    );
    if (logout == true) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Stack(
      children: [
        // The banner picture from Settings -> Logo & pictures (nothing until one is uploaded).
        const HomeBannerBackdrop(),
        // Coin logo, flat and facing front; tapping it opens the full menu (drawer).
        PositionedDirectional(
          start: _L.coinStart,
          top: 0,
          child: GestureDetector(
            onTap: () => Scaffold.maybeOf(context)?.openDrawer(),
            child: const CoinLogo(size: _L.coinWidth, spin: false),
          ),
        ),
        // Brand name (shown as-is in every language). Its lines start at the
        // coin side, so in right-to-left the header is an exact mirror.
        const PositionedDirectional(
          start: _L.titleStart,
          top: _L.titleTop,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The reference sets the short first line wider (letter-spaced).
              GoldText(
                'CHAWLI',
                style: TextStyle(fontFamily: 'Roboto', fontSize: _L.titleSize, fontWeight: FontWeight.w900, height: 1.0, letterSpacing: 2.6),
              ),
              GoldText(
                'SMART FARMS',
                style: TextStyle(fontFamily: 'Roboto', fontSize: _L.titleSize, fontWeight: FontWeight.w900, height: 1.0, letterSpacing: -0.2),
              ),
            ],
          ),
        ),
        PositionedDirectional(
          start: _L.loginStart,
          top: _L.loginTop,
          width: _L.loginWidth,
          height: _L.loginHeight,
          child: Chawli3D(
            gold: true,
            pill: true,
            onTap: () => _onLoginPill(context, ref),
            semanticLabel: l10n.chwLogin,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Chawli3DIcon(Icons.account_circle_outlined, size: 15, dark: true),
                    const SizedBox(width: 3),
                    Text(
                      l10n.chwLogin,
                      style: _ui(13, weight: FontWeight.w700, color: _onGold).copyWith(shadows: const []),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        PositionedDirectional(
          start: _L.searchStart,
          top: _L.searchTop,
          width: _L.searchWidth,
          height: _L.searchHeight,
          child: Chawli3D(
            radius: 6,
            fill: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: ChawliColors.palette.search),
            semanticLabel: l10n.chwSearch,
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => Dialog(
                insetPadding: const EdgeInsets.fromLTRB(12, 60, 12, 0),
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: GlobalSearchField(autofocus: true),
                ),
              ),
            ),
            child: const Center(child: Chawli3DIcon(Icons.search_rounded, size: 29)),
          ),
        ),
      ],
    );
  }
}

class HomeTileSpec {
  const HomeTileSpec(this.label, this.glyph);
  final String Function(AppLocalizations) label;
  final ChawliGlyph glyph;
}

/// The Home tiles by route; their order, size and colour come from the
/// user's saved [HomeLayout] (Settings → Dashboard customization).
final homeTileSpecs = <String, HomeTileSpec>{
  '/goat-farm': HomeTileSpec((l) => l.chwTabGoat, ChawliGlyphs.goat),
  '/crops': HomeTileSpec((l) => l.chwTabAgri, ChawliGlyphs.wheat),
  '/household': HomeTileSpec((l) => l.chwTabDomestic, ChawliGlyphs.house),
  '/staff': HomeTileSpec((l) => l.chwTabStaff, ChawliGlyphs.staff),
  '/calculator': HomeTileSpec((l) => l.chwTabCalc, ChawliGlyphs.calculator),
  '/whatsapp': HomeTileSpec((l) => l.chwTabWhatsapp, ChawliGlyphs.chatBubble),
};

/// The tiles this account sees, in the user's order (Client accounts have no
/// Staff page, so no Staff tile).
List<String> _visibleTiles(HomeLayout layout, AccountTier? tier) => [
  for (final route in layout.arrange(homeTileRoutes))
    if (homeTileSpecs.containsKey(route) && (route != '/staff' || (tier?.canOpenStaff ?? true))) route,
];

class _TabsGrid extends ConsumerWidget {
  const _TabsGrid({required this.gapScale, required this.rows});
  final double gapScale;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = ref.watch(homeLayoutProvider);
    final canMove = ref.watch(touchMoveTabsProvider);
    const inner = _L.width - 2 * _L.side;

    // A tile's width follows its chosen size exactly (a third, a half or the
    // whole row, gaps included), so a small tile stays small even when it is
    // alone in a row; the rest of that row stays open.
    double width(HomeTileSize size) => (inner + _L.colGap) * size.units / 6 - _L.colGap;

    Widget row(int index) {
      final routes = rows[index];
      final first = index == 0;
      return SizedBox(
        height: _rowHeight(index),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < routes.length; i++) ...[
              if (i > 0) const SizedBox(width: _L.colGap),
              SizedBox(
                width: width(layout.sizeOf(routes[i])),
                child: _TabButton(
                  route: routes[i],
                  spec: homeTileSpecs[routes[i]]!,
                  iconTop: first ? 5 : 8,
                  iconSize: first ? 40 : 41,
                  labelWidth: width(layout.sizeOf(routes[i])) - 8,
                  accent: layout.accentOf(routes[i]),
                  fontFamily: layout.font.family,
                  fontScale: layout.fontScale,
                  canMove: canMove,
                  onDropped: (moved) => ref.read(homeLayoutProvider.notifier).move(moved, routes[i]),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) SizedBox(height: _L.rowGap * gapScale),
          row(i),
        ],
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.route,
    required this.spec,
    required this.iconTop,
    required this.iconSize,
    required this.labelWidth,
    required this.accent,
    required this.fontFamily,
    required this.fontScale,
    required this.canMove,
    required this.onDropped,
  });

  final String route;
  final HomeTileSpec spec;
  final double iconTop;
  final double iconSize;

  /// The label's line width (long names wrap to two lines, as in the reference).
  final double labelWidth;
  final ChawliAccent accent;
  final String? fontFamily;
  final double fontScale;

  /// Touch to move tabs: a long press picks the tile up, dropping it on
  /// another tile moves it there.
  final bool canMove;
  final ValueChanged<String> onDropped;

  @override
  Widget build(BuildContext context) {
    final label = spec.label(context.l10n);
    final style = _ui(15.5 * fontScale, weight: FontWeight.w800, height: 0.98, family: fontFamily);
    final tile = Chawli3D(
      radius: 10,
      onTap: () => context.go(route),
      semanticLabel: label,
      child: Padding(
        padding: EdgeInsets.fromLTRB(4, iconTop, 4, 4),
        child: Column(
          children: [
            Chawli3DIcon.custom(spec.glyph, size: iconSize, accent: accent),
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: labelWidth,
                    child: GoldText(label, textAlign: TextAlign.center, maxLines: 2, accent: accent, style: style.copyWith(shadows: const [])),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (!canMove) return tile;
    return LayoutBuilder(
      builder: (context, constraints) => DragTarget<String>(
        onWillAcceptWithDetails: (details) => details.data != route,
        onAcceptWithDetails: (details) => onDropped(details.data),
        builder: (context, candidates, _) => LongPressDraggable<String>(
          data: route,
          feedback: Material(
            type: MaterialType.transparency,
            child: SizedBox(width: constraints.maxWidth, height: constraints.maxHeight, child: Opacity(opacity: 0.85, child: tile)),
          ),
          childWhenDragging: Opacity(opacity: 0.35, child: tile),
          // A gold ring shows where the tile will land.
          child: candidates.isEmpty
              ? tile
              : DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: ChawliColors.goldHi, width: 2),
                  ),
                  child: tile,
                ),
        ),
      ),
    );
  }
}

/// Section heading: 3D gold icon + bold gold title, small cream subtitle.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.icon, required this.title, required this.subtitle});
  final Widget icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        icon,
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fit(
                18,
                GoldText(
                  title,
                  maxLines: 1,
                  style: _ui(17.5, weight: FontWeight.w800, height: 1.1).copyWith(shadows: const []),
                ),
              ),
              const SizedBox(height: 2),
              _fit(12, Text(subtitle, maxLines: 1, style: _ui(10, color: ChawliColors.palette.homeSubtitle))),
            ],
          ),
        ),
      ],
    );
  }
}

/// A centred message that fills the space of the card's tiles (loading, error, empty).
class _HomeMessage extends StatelessWidget {
  const _HomeMessage({required this.text, this.icon, this.onTap});
  final String text;
  final Widget? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Chawli3D(
      radius: 8,
      fill: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: ChawliColors.palette.tile),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      onTap: onTap,
      semanticLabel: text,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[icon!, const SizedBox(width: 8)],
              Text(text, maxLines: 1, style: _ui(14, weight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Home's Notifications card: the real unread notifications of this farm
/// (vaccinations due, kidding, leases, tasks, approvals...) and real
/// low-stock inventory items, four at most. Nothing is invented: with none
/// it says "No new notifications".
class _NotificationsCard extends ConsumerWidget {
  const _NotificationsCard();

  Future<void> _open(BuildContext context, WidgetRef ref, HomeAlert alert) async {
    final notification = alert.notification;
    if (notification == null) {
      context.go(alert.fallbackRoute);
      return;
    }
    await openNotification(context, ref, notification);
    if (notification.link == null && context.mounted) context.go(alert.fallbackRoute);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notes = ref.watch(notificationListProvider(true));
    final low = ref.watch(lowStockProvider);
    final alerts = buildHomeAlerts(l10n, notes.value ?? const [], low.value ?? const []);
    final loading = alerts.isEmpty && notes.isLoading && !notes.hasValue;
    final failed = alerts.isEmpty && notes.hasError && !notes.hasValue;

    Widget slot(int i) => Expanded(
      child: i < alerts.length
          ? _NotificationTile(title: alerts[i].title, body: alerts[i].body, onTap: () => _open(context, ref, alerts[i]))
          : const SizedBox.shrink(),
    );
    Widget tiles(int i) => SizedBox(
      height: 60.5,
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [slot(i), const SizedBox(width: 12), slot(i + 1)]),
    );
    const bodyHeight = 60.5 * 2 + 12.75;
    final Widget body;
    if (alerts.isNotEmpty) {
      body = Column(children: [tiles(0), const SizedBox(height: 12.75), tiles(2)]);
    } else if (loading) {
      body = SizedBox(height: bodyHeight, child: _HomeMessage(text: l10n.homeNotifLoading));
    } else if (failed) {
      body = SizedBox(
        height: bodyHeight,
        child: _HomeMessage(
          text: l10n.homeNotifError,
          onTap: () {
            ref.invalidate(notificationListProvider(true));
            ref.invalidate(lowStockProvider);
          },
        ),
      );
    } else {
      body = SizedBox(
        height: bodyHeight,
        child: _HomeMessage(text: l10n.homeNoNotifications, icon: const Chawli3DIcon.custom(ChawliGlyphs.bell, size: 22), onTap: () => context.go('/notifications')),
      );
    }
    return Chawli3D(
      radius: 10,
      fill: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: ChawliColors.palette.panel),
      padding: const EdgeInsetsDirectional.fromSTEB(13.5, 4.5, 14.5, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(icon: const Chawli3DIcon.custom(ChawliGlyphs.bell, size: 28), title: l10n.chwNotifHeading, subtitle: l10n.homeNotifSubtitle),
          const SizedBox(height: 4.75),
          body,
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.title, required this.body, required this.onTap});
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Chawli3D(
      radius: 8,
      fill: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: ChawliColors.palette.tile),
      padding: const EdgeInsetsDirectional.fromSTEB(15, 0, 6, 0),
      onTap: onTap,
      semanticLabel: '$title: $body',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _fit(
            19,
            GoldText(
              title,
              maxLines: 1,
              style: _ui(16.5, weight: FontWeight.w800, height: 1.1).copyWith(shadows: const []),
            ),
          ),
          const SizedBox(height: 5),
          _fit(13, Text(body, maxLines: 1, style: _ui(10))),
        ],
      ),
    );
  }
}

/// Home's Bank Management card: the farm's real bank accounts (Accounts,
/// kind Bank) with their real ledger balances, and the exact total of all of
/// them. The last 4 digits show only when the owner entered them.
class _BankCard extends ConsumerWidget {
  const _BankCard();

  /// "HBL •••• 1234" (the digits stay left-to-right inside Urdu text).
  String _label(AppLocalizations l10n, BankLine line) {
    final name = accountNameLabel(l10n, line.account.name);
    final last = line.account.lastFour;
    return last == null ? name : '$name \u2066•••• $last\u2069';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final summary = ref.watch(bankSummaryProvider);

    Widget account(Widget icon, String name, String amount) => SizedBox(
      height: 28,
      child: Row(
        children: [
          SizedBox(width: 22, child: Center(child: icon)),
          const SizedBox(width: 8),
          Expanded(
            child: _fit(28, Text(name, maxLines: 1, style: _ui(16, weight: FontWeight.w500))),
          ),
          // Amounts are digits: always left-to-right. A very large amount shrinks instead of pushing the name out.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: GoldText(
                  amount,
                  style: _ui(21.5, weight: FontWeight.w800, height: 1.0).copyWith(shadows: const []),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    // The two account rows take 28 + 2.75 + 28 of height; a message uses the same space.
    Widget message(String text, {VoidCallback? onTap}) => SizedBox(
      height: 58.75,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: _fit(28, Text(text, maxLines: 1, style: _ui(15, weight: FontWeight.w500)), alignment: AlignmentDirectional.centerStart),
        ),
      ),
    );

    final BankSummary? data = summary.value;
    final Widget rows;
    if (data != null && data.lines.isNotEmpty) {
      rows = Column(
        children: [
          account(const Chawli3DIcon.custom(ChawliGlyphs.chip, size: 24), _label(l10n, data.lines[0]), formatCurrencyCompact(data.lines[0].balance)),
          const SizedBox(height: 2.75),
          if (data.lines.length > 1)
            account(const Chawli3DIcon.custom(ChawliGlyphs.pin, size: 24), _label(l10n, data.lines[1]), formatCurrencyCompact(data.lines[1].balance))
          else
            const SizedBox(height: 28),
        ],
      );
    } else if (data != null) {
      rows = message(l10n.homeBankNone, onTap: () => context.go('/accounts'));
    } else if (summary.hasError) {
      final noAccess = summary.error is DioException && (summary.error! as DioException).response?.statusCode == 403;
      rows = message(noAccess ? l10n.homeBankNoAccess : l10n.homeBankError, onTap: noAccess ? null : () => ref.invalidate(bankSummaryProvider));
    } else {
      rows = message(l10n.homeBankLoading);
    }

    final count = data?.lines.length ?? 0;
    final totalLabel = count > 2 ? l10n.homeBankTotalCount(count) : l10n.chwTotalBalance;

    return Chawli3D(
      radius: 10,
      fill: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: ChawliColors.palette.panelAlt),
      padding: const EdgeInsetsDirectional.fromSTEB(13.5, 7, 16.5, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(icon: const Chawli3DIcon.custom(ChawliGlyphs.bank, size: 29), title: l10n.chwBankHeading, subtitle: l10n.chwBankSummary),
          const SizedBox(height: 5),
          Padding(padding: const EdgeInsetsDirectional.only(start: 3), child: rows),
          Container(
            height: 1,
            margin: const EdgeInsetsDirectional.only(start: 3, top: 0.75, bottom: 1.75),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [ChawliColors.gold.withValues(alpha: 0.15), ChawliColors.gold.withValues(alpha: 0.7), ChawliColors.gold.withValues(alpha: 0.15)],
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4, bottom: 2),
                  child: _fit(
                    16,
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(totalLabel, maxLines: 1, style: _ui(11.5, weight: FontWeight.w500)),
                        if (data != null && data.lines.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          // Amounts are digits: always left-to-right.
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: GoldText(formatCurrencyCompact(data.total), style: _ui(14.5, weight: FontWeight.w800, height: 1.0).copyWith(shadows: const [])),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 94.5,
                height: 20.25,
                child: Chawli3D(
                  gold: true,
                  pill: true,
                  onTap: () => context.go('/accounts'),
                  semanticLabel: l10n.chwViewDetails,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.chwViewDetails,
                            style: _ui(11, weight: FontWeight.w700, color: _onGold).copyWith(shadows: const []),
                          ),
                          const SizedBox(width: 3),
                          // Material mirrors this arrow itself in right-to-left (Urdu).
                          Icon(Icons.arrow_forward_rounded, size: 12, color: _onGold),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BottomCards extends ConsumerWidget {
  const _BottomCards();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final workspaceState = ref.watch(workspaceControllerProvider);
    final canManage = workspaceState is WorkspaceSelected && workspaceState.workspace.canManage;
    final weatherOn = ref.watch(weatherOnProvider);
    final forecast = ref.watch(weatherForecastProvider);
    final tips = ref.watch(topThreeFarmingTipsProvider);

    void openQuickActions() {
      if (workspaceState is! WorkspaceSelected) return;
      showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        builder: (_) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: QuickActionsCard(workspaceId: workspaceState.workspace.id),
          ),
        ),
      );
    }

    // Weather: real forecast for the location chosen in Settings (hidden when the switch there is off).
    final weatherCard = _weatherCard(context, ref, l10n, forecast, canManage);

    // Tips: the newest real tip saved in Settings -> Workspace; the built-in tip while none is saved.
    final saved = [...(tips.value ?? const <FarmingTip>[])]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final tip = saved.isEmpty ? null : saved.first;
    final tipsCard = _InfoCard(
      icon: const Chawli3DIcon.custom(ChawliGlyphs.bulb, size: 38),
      title: l10n.chwTips,
      line1: tip?.title ?? l10n.chwTipsLine1,
      line2: tip?.body ?? l10n.chwTipsLine2,
      ellipsis: tip != null,
      onTap: () => showTipsDialog(context, saved),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (weatherOn) ...[
          Expanded(child: weatherCard),
          const SizedBox(width: _L.bottomGap),
        ],
        Expanded(child: tipsCard),
        const SizedBox(width: _L.bottomGap),
        Expanded(
          child: _InfoCard(
            icon: const Chawli3DIcon.custom(ChawliGlyphs.bolt, size: 36),
            title: l10n.chwShortcut,
            line1: l10n.chwShortcutLine1,
            line2: l10n.chwShortcutLine2,
            trailingArrow: true,
            onTap: openQuickActions,
          ),
        ),
      ],
    );
  }

  Widget _weatherCard(BuildContext context, WidgetRef ref, AppLocalizations l10n, AsyncValue<WeatherForecast?> forecast, bool canManage) {
    const glyph = Chawli3DIcon.custom(ChawliGlyphs.partlyCloudy, size: 36);
    final data = forecast.value;
    if (data != null) {
      return _InfoCard(
        icon: Chawli3DIcon(weatherIcon(data.current.condition), size: 34),
        title: l10n.chwWeather,
        line1: l10n.homeWeatherLine(temperatureLabel(data.current.temperatureC), weatherConditionLabel(l10n, data.current.condition)),
        line2: l10n.homeWeatherHumidity(data.current.humidityPercent),
        onTap: () => showWeatherDialog(context, data),
      );
    }
    if (forecast.hasError) {
      return _InfoCard(
        icon: glyph,
        title: l10n.chwWeather,
        line1: l10n.homeWeatherUnavailable,
        line2: l10n.homeWeatherRetry,
        onTap: () => ref.invalidate(weatherForecastProvider),
      );
    }
    if (forecast.isLoading) {
      return _InfoCard(icon: glyph, title: l10n.chwWeather, line1: l10n.homeWeatherLoading, line2: '');
    }
    // Loaded, but the workspace has no location yet.
    return _InfoCard(
      icon: glyph,
      title: l10n.chwWeather,
      line1: l10n.homeWeatherNoLocation,
      line2: canManage ? l10n.homeWeatherSetIn : l10n.homeWeatherAskOwner,
      onTap: canManage ? () => context.go('/settings/dashboard') : null,
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.title, required this.line1, required this.line2, this.trailingArrow = false, this.ellipsis = false, this.onTap});
  final Widget icon;
  final String title;
  final String line1;
  final String line2;
  final bool trailingArrow;

  /// Real, free text (a saved tip): long lines end with "..." instead of shrinking to nothing.
  final bool ellipsis;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Widget line(String text, TextStyle style, {bool arrow = false}) {
      if (ellipsis) return Center(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: style));
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, maxLines: 1, style: style),
            if (arrow) ...[const SizedBox(width: 2), Icon(Icons.arrow_forward_rounded, size: style.fontSize, color: _cream)],
          ],
        ),
      );
    }

    return Chawli3D(
      radius: 10,
      padding: const EdgeInsets.fromLTRB(4, 7, 4, 0),
      onTap: onTap,
      semanticLabel: '$title: $line1, $line2',
      child: Column(
        children: [
          SizedBox(height: 34, child: Center(child: icon)),
          const SizedBox(height: 3),
          _fit(
            18,
            GoldText(
              title,
              maxLines: 1,
              style: _ui(17.5, weight: FontWeight.w800, height: 1.05).copyWith(shadows: const []),
            ),
            alignment: Alignment.center,
          ),
          const SizedBox(height: 3),
          SizedBox(height: 13, child: line(line1, _ui(11, weight: FontWeight.w500, height: 1.2))),
          const SizedBox(height: 3),
          SizedBox(
            height: 12,
            child: line(line2, _ui(9.5, weight: FontWeight.w500, height: 1.2), arrow: trailingArrow),
          ),
        ],
      ),
    );
  }
}
