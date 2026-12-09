import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_models.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/chawli_theme.dart';
import '../../../core/widgets/chawli_3d.dart';
import '../../../core/widgets/chawli_icons.dart';
import '../../../core/widgets/coin_logo.dart';
import '../../../core/workspace/workspace_controller.dart';
import '../../../core/workspace/workspace_models.dart';
import '../../shell/presentation/widgets/global_search_field.dart';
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

/// Text colours measured from the reference image.
const _cream = Color(0xFFF1E8D2);
const _onGold = Color(0xFF3A2806);
const _textShadow = [Shadow(color: Color(0xCC000000), offset: Offset(0, 1), blurRadius: 1.5)];

/// A line of fixed height whose content shrinks (never overflows) when a
/// language needs more room, so every card keeps the measured size.
Widget _fit(double height, Widget child, {AlignmentGeometry alignment = AlignmentDirectional.centerStart}) => SizedBox(
  height: height,
  child: FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: child),
);

TextStyle _ui(double size, {FontWeight weight = FontWeight.w400, Color color = _cream, double height = 1.15}) => TextStyle(
  fontFamily: kChawliUiFont,
  fontSize: size,
  fontWeight: weight,
  // The reference lettering is Roboto at about 88 % width (semi-condensed).
  fontVariations: [const FontVariation('wdth', 88), FontVariation('wght', weight.value.toDouble())],
  color: color,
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
    return ChawliBackground(
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final fit = _Fit.of(constraints.maxWidth, constraints.maxHeight);
            // The canvas is a measured artboard scaled as one piece, and every
            // label in it is already fitted to its slot; a larger system text
            // size would only push the header title into the login pill, so
            // text inside the canvas keeps the design size.
            final canvas = MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1,
              child: SizedBox(
                width: _L.width,
                height: fit.canvasHeight,
                child: _Canvas(gapScale: fit.gapScale),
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
  const _Fit(this.scale, this.gapScale, {this.scroll = false});
  final double scale;
  final double gapScale;
  final bool scroll;

  double get canvasHeight => _L.height - _L.gaps * (1 - gapScale);

  static _Fit of(double width, double height) {
    // Wider screens (tablets, a resized desktop window) may scale the canvas
    // up as a whole, limited by the height, instead of leaving it phone-sized.
    final byWidth = width / _L.width;
    const fixed = _L.height - _L.gaps;
    var scale = math.min(byWidth, math.max(0.975, height / _L.height));
    var gapScale = ((height / scale - fixed) / _L.gaps).clamp(0.6, 1.0);
    if ((fixed + _L.gaps * gapScale) * scale > height) {
      scale = math.min(byWidth, height / (fixed + _L.gaps * 0.6));
      gapScale = 0.6;
    }
    if (scale < 0.8) return _Fit(byWidth, 1, scroll: true);
    return _Fit(scale, gapScale);
  }
}

class _Canvas extends StatelessWidget {
  const _Canvas({required this.gapScale});
  final double gapScale;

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
          _TabsGrid(gapScale: gapScale),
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
          side: const BorderSide(color: ChawliColors.gold, width: 1.5),
        ),
        icon: const Chawli3DIcon(Icons.account_circle_rounded, size: 40),
        title: Text(
          l10n.chwSignedIn,
          style: const TextStyle(color: ChawliColors.gold, fontWeight: FontWeight.w700),
        ),
        content: Text(
          authState.profile.email,
          textAlign: TextAlign.center,
          style: const TextStyle(color: ChawliColors.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel, style: const TextStyle(color: ChawliColors.muted)),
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
    final authState = ref.watch(authControllerProvider);
    final role = authState is AuthAuthenticated ? authState.profile.globalRole : null;
    final isPlatformAdmin = role == 'SUPER_ADMIN_OWNER' || role == 'ADMIN';
    return Stack(
      children: [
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
            fill: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2B3D2E), Color(0xFF223527), Color(0xFF1A2D21)],
            ),
            semanticLabel: l10n.chwSearch,
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => Dialog(
                insetPadding: const EdgeInsets.fromLTRB(12, 60, 12, 0),
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: GlobalSearchField(showAdminConsole: isPlatformAdmin, autofocus: true),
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

class _TabSpec {
  const _TabSpec(this.label, this.icon, this.route, {this.active = false});
  final String Function(AppLocalizations) label;
  final Widget Function(double size, bool dark) icon;
  final String route;
  final bool active;
}

class _TabsGrid extends StatelessWidget {
  const _TabsGrid({required this.gapScale});
  final double gapScale;

  // Row 1: Goat Farm (active), Agriculture, Domestic Management.
  // Row 2: Staff, Calculator, WhatsApp.
  static final _row1 = [
    _TabSpec((l) => l.chwTabGoat, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.goat, size: s, dark: d), '/goat-farm', active: true),
    _TabSpec((l) => l.chwTabAgri, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.wheat, size: s, dark: d), '/crops'),
    _TabSpec((l) => l.chwTabDomestic, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.house, size: s, dark: d), '/household'),
  ];
  static final _row2 = [
    _TabSpec((l) => l.chwTabStaff, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.staff, size: s, dark: d), '/staff'),
    _TabSpec((l) => l.chwTabCalc, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.calculator, size: s, dark: d), '/calculator'),
    _TabSpec((l) => l.chwTabWhatsapp, (s, d) => Chawli3DIcon.custom(ChawliGlyphs.chatBubble, size: s, dark: d), '/whatsapp'),
  ];

  @override
  Widget build(BuildContext context) {
    Widget row(List<_TabSpec> specs, double height, double iconTop, double iconSize) => SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < specs.length; i++) ...[
            if (i > 0) const SizedBox(width: _L.colGap),
            Expanded(
              child: _TabButton(spec: specs[i], iconTop: iconTop, iconSize: iconSize),
            ),
          ],
        ],
      ),
    );
    return Column(
      children: [
        row(_row1, _L.row1Height, 5, 40),
        SizedBox(height: _L.rowGap * gapScale),
        row(_row2, _L.row2Height, 8, 41),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.spec, required this.iconTop, required this.iconSize});
  final _TabSpec spec;
  final double iconTop;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final active = spec.active;
    final label = spec.label(context.l10n);
    final style = _ui(15.5, weight: FontWeight.w800, height: 0.98);
    return Chawli3D(
      gold: active,
      radius: 10,
      onTap: () => context.go(spec.route),
      semanticLabel: label,
      child: Padding(
        padding: EdgeInsets.fromLTRB(4, iconTop, 4, 4),
        child: Column(
          children: [
            spec.icon(iconSize, active),
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _LabelWidth(
                    child: active
                        ? Text(
                            label,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: style.copyWith(
                              color: _onGold,
                              shadows: const [Shadow(color: Color(0x66FFF6D8), offset: Offset(0, 1))],
                            ),
                          )
                        : GoldText(
                            label,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: style.copyWith(shadows: const []),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gives a tab label the card's inner width (so long names wrap to 2 lines,
/// as in the reference) while the FittedBox above still shrinks it if needed.
class _LabelWidth extends StatelessWidget {
  const _LabelWidth({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(width: (_L.width - 2 * _L.side - 2 * _L.colGap) / 3 - 8, child: child);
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
              _fit(12, Text(subtitle, maxLines: 1, style: _ui(10, color: const Color(0xFFE6D7AE)))),
            ],
          ),
        ),
      ],
    );
  }
}

class _NotificationsCard extends StatelessWidget {
  const _NotificationsCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // SAMPLE DATA: fixed design sample texts, not loaded from the server yet.
    final items = [
      (l10n.chwNotif1Title, l10n.chwNotif1Body),
      (l10n.chwNotif2Title, l10n.chwNotif2Body),
      (l10n.chwNotif3Title, l10n.chwNotif3Body),
      (l10n.chwNotif4Title, l10n.chwNotif4Body),
    ];
    Widget tiles(int i) => SizedBox(
      height: 60.5,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _NotificationTile(title: items[i].$1, body: items[i].$2),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _NotificationTile(title: items[i + 1].$1, body: items[i + 1].$2),
          ),
        ],
      ),
    );
    return Chawli3D(
      radius: 10,
      fill: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF18201C), Color(0xFF111A16), Color(0xFF0E1613)]),
      padding: const EdgeInsetsDirectional.fromSTEB(13.5, 4.5, 14.5, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(icon: const Chawli3DIcon.custom(ChawliGlyphs.bell, size: 28), title: l10n.chwNotifHeading, subtitle: l10n.chwBankSummary),
          const SizedBox(height: 4.75),
          tiles(0),
          const SizedBox(height: 12.75),
          tiles(2),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Chawli3D(
      radius: 8,
      fill: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1E201F), Color(0xFF1A1C1B), Color(0xFF151716)]),
      padding: const EdgeInsetsDirectional.fromSTEB(15, 0, 6, 0),
      onTap: () => context.go('/notifications'),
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

class _BankCard extends StatelessWidget {
  const _BankCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget account(Widget icon, String name, String amount) => SizedBox(
      height: 28,
      child: Row(
        children: [
          SizedBox(width: 22, child: Center(child: icon)),
          const SizedBox(width: 8),
          Expanded(
            child: _fit(28, Text(name, maxLines: 1, style: _ui(16, weight: FontWeight.w500))),
          ),
          // Amounts are digits: always left-to-right.
          Directionality(
            textDirection: TextDirection.ltr,
            child: GoldText(
              amount,
              style: _ui(21.5, weight: FontWeight.w800, height: 1.0).copyWith(shadows: const []),
            ),
          ),
        ],
      ),
    );

    return Chawli3D(
      radius: 10,
      fill: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1B231F), Color(0xFF141C18), Color(0xFF101814)]),
      padding: const EdgeInsetsDirectional.fromSTEB(13.5, 7, 16.5, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(icon: const Chawli3DIcon.custom(ChawliGlyphs.bank, size: 29), title: l10n.chwBankHeading, subtitle: l10n.chwBankSummary),
          const SizedBox(height: 5),
          // SAMPLE DATA: fixed design sample accounts and balances, not real
          // ledger figures. Replace with the accounting engine's bank balances.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 3),
            child: Column(
              children: [
                account(const Chawli3DIcon.custom(ChawliGlyphs.chip, size: 24), 'HDFC •••• 1234', '₹48,240'),
                const SizedBox(height: 2.75),
                account(const Chawli3DIcon.custom(ChawliGlyphs.pin, size: 24), 'SBI •••• 8976', '₹12,500'),
              ],
            ),
          ),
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
                  child: _fit(14, Text(l10n.chwTotalBalance, maxLines: 1, style: _ui(11.5, weight: FontWeight.w500))),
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
                          const Icon(Icons.arrow_forward_rounded, size: 12, color: _onGold),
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

    void openQuickActions() {
      if (workspaceState is! WorkspaceSelected) return;
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: QuickActionsCard(workspaceId: workspaceState.workspace.id),
          ),
        ),
      );
    }

    // SAMPLE DATA: the weather and tip texts are fixed design samples; there
    // is no weather or tips service yet. The Shortcut card is real (opens Quick Actions).
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _InfoCard(
            icon: const Chawli3DIcon.custom(ChawliGlyphs.partlyCloudy, size: 36),
            title: l10n.chwWeather,
            line1: l10n.chwWeatherLine1,
            line2: l10n.chwWeatherLine2,
          ),
        ),
        const SizedBox(width: _L.bottomGap),
        Expanded(
          child: _InfoCard(
            icon: const Chawli3DIcon.custom(ChawliGlyphs.bulb, size: 38),
            title: l10n.chwTips,
            line1: l10n.chwTipsLine1,
            line2: l10n.chwTipsLine2,
          ),
        ),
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
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.title, required this.line1, required this.line2, this.trailingArrow = false, this.onTap});
  final Widget icon;
  final String title;
  final String line1;
  final String line2;
  final bool trailingArrow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Widget line(String text, TextStyle style, {bool arrow = false}) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, maxLines: 1, style: style),
          if (arrow) ...[const SizedBox(width: 2), Icon(Icons.arrow_forward_rounded, size: style.fontSize, color: _cream)],
        ],
      ),
    );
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
