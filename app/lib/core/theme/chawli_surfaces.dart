import 'package:flutter/material.dart';

import 'chawli_theme.dart';

/// A rounded-rectangle border that paints the Chawli 3D rim: a metallic gold
/// gradient (light at the top, dark at the bottom) plus a faint inner sheen
/// along the top edge. Used by ThemeData for cards, dialogs, sheets, chips,
/// menus and buttons, so every Material surface gets the same bevel as the
/// dashboard's Chawli3D widget without changing any screen code.
class ChawliBevelBorder extends RoundedRectangleBorder {
  const ChawliBevelBorder({super.borderRadius = BorderRadius.zero, this.width = 1.3, this.onGold = false, this.sheen = true, this.surface = false});

  /// Rim thickness.
  final double width;

  /// True for gold-filled controls: the rim is a light gold highlight instead
  /// of the gold-on-leather gradient.
  final bool onGold;

  /// Whether the soft top highlight is drawn inside the rim.
  final bool sheen;

  /// Leather relief for flat-filled Material surfaces (cards, dialogs,
  /// sheets, menus): a soft light band along the top and a thin shade along
  /// the bottom edge, so a flat fill reads as the raised leather of the
  /// dashboard's Chawli3D panels. Sized in pixels, so it stays at the edges
  /// (inside the padding) on tall surfaces and never dims the content.
  final bool surface;

  static LinearGradient get _rimOnLeather => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [ChawliColors.goldHi, ChawliColors.gold, ChawliColors.goldLo],
    stops: [0, 0.45, 1],
  );

  static LinearGradient get _rimOnGold => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [const Color(0xFFFFF1C4), ChawliColors.goldBorderOnGold, const Color(0xFFB08A2E)],
    stops: [0, 0.4, 1],
  );

  @override
  BorderSide get side => BorderSide(color: ChawliColors.gold, width: width);

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(width);

  @override
  ShapeBorder scale(double t) => ChawliBevelBorder(borderRadius: borderRadius * t, width: width * t, onGold: onGold, sheen: sheen, surface: surface);

  /// Buttons merge their `side` into the shape (and the theme passes
  /// [BorderSide.none] so no flat outline is drawn on top); the bevel keeps
  /// its own rim width, and a wider explicit side only thickens it.
  @override
  ChawliBevelBorder copyWith({BorderSide? side, BorderRadiusGeometry? borderRadius}) => ChawliBevelBorder(
    borderRadius: borderRadius ?? this.borderRadius,
    width: side != null && side.width > width ? side.width : width,
    onGold: onGold,
    sheen: sheen,
    surface: surface,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is ChawliBevelBorder) {
      return ChawliBevelBorder(
        borderRadius: BorderRadiusGeometry.lerp(a.borderRadius, borderRadius, t)!,
        width: a.width + (width - a.width) * t,
        onGold: t < 0.5 ? a.onGold : onGold,
        sheen: t < 0.5 ? a.sheen : sheen,
        surface: t < 0.5 ? a.surface : surface,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is ChawliBevelBorder) {
      return ChawliBevelBorder(
        borderRadius: BorderRadiusGeometry.lerp(borderRadius, b.borderRadius, t)!,
        width: width + (b.width - width) * t,
        onGold: t < 0.5 ? onGold : b.onGold,
        sheen: t < 0.5 ? sheen : b.sheen,
        surface: t < 0.5 ? surface : b.surface,
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty || width <= 0) return;
    final outer = borderRadius.resolve(textDirection).toRRect(rect);
    final gloss = ChawliDesign.glossFactor;
    if (surface && rect.height > 24 && ChawliDesign.depth != ChawliDepth.flat) {
      final h = rect.height;
      final topEnd = (64 / h).clamp(0.05, 0.45);
      final bottomStart = (1 - 12 / h).clamp(0.55, 0.99);
      final relief = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: 0.075 * gloss), Colors.white.withValues(alpha: 0), Colors.transparent, ChawliColors.shadow(0.3)],
          stops: [0, topEnd, bottomStart, 1],
        ).createShader(rect);
      canvas.drawRRect(outer, relief);
    }
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..shader = (onGold ? _rimOnGold : _rimOnLeather).createShader(rect);
    canvas.drawRRect(outer.deflate(width / 2), rim);

    if (!sheen || gloss == 0) return;
    // A one-pixel light line just inside the top of the rim (the bevel
    // catch-light). It fades out by mid-height so it never sits over text.
    final inner = outer.deflate(width + 0.6);
    if (inner.width <= 0 || inner.height <= 0) return;
    final light = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white.withValues(alpha: (onGold ? 0.55 : 0.22) * (onGold ? 1 : gloss)), Colors.white.withValues(alpha: 0)],
        stops: const [0, 0.5],
      ).createShader(rect);
    canvas.drawRRect(inner, light);
  }

  @override
  bool operator ==(Object other) =>
      other is ChawliBevelBorder && other.borderRadius == borderRadius && other.width == width && other.onGold == onGold && other.sheen == sheen && other.surface == surface;

  @override
  int get hashCode => Object.hash(borderRadius, width, onGold, sheen, surface);
}

/// Background layers for themed buttons: a raised metallic gradient that
/// turns into a pressed-in (inverted, darker) gradient while the button is
/// held, so every button gives clear tactile feedback. Buttons paint their
/// shape border *behind* the child, so the bevel rim is drawn here, on top of
/// the gradient. Drawn with [Ink] so the ripple stays visible.
class ChawliButtonBackgrounds {
  ChawliButtonBackgrounds._();

  /// Corner radius of themed buttons (matches the card radius).
  static const double radius = 12;

  static const _goldRaised = [Color(0xFFF6D891), Color(0xFFE4BE73), Color(0xFFC79A48)];
  static const _goldPressed = [Color(0xFFB8893A), Color(0xFFD2A658), Color(0xFFE4BE73)];
  static List<Color> get _leatherRaised => [ChawliColors.cardHi, ChawliColors.cardMid, ChawliColors.cardLo];
  static List<Color> get _leatherPressed => [ChawliColors.palette.leatherPressedLo, ChawliColors.cardLo, ChawliColors.cardMid];

  static Widget gold(BuildContext context, Set<WidgetState> states, Widget? child) =>
      _layer(states, raised: _goldRaised, pressed: _goldPressed, onGold: true, child: child);

  /// Segmented buttons: the selected segment is raised gold, the others
  /// raised leather (the segmented control draws the outer gold border and
  /// clips each segment to it).
  static Widget segment(BuildContext context, Set<WidgetState> states, Widget? child) {
    final selected = states.contains(WidgetState.selected);
    final down = states.contains(WidgetState.pressed);
    final colors = selected ? (down ? _goldPressed : _goldRaised) : (down ? _leatherPressed : _leatherRaised);
    return Ink(
      decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors, stops: const [0, 0.5, 1])),
      child: child,
    );
  }

  static Widget leather(BuildContext context, Set<WidgetState> states, Widget? child) =>
      _layer(states, raised: _leatherRaised, pressed: _leatherPressed, onGold: false, child: child);

  static Widget _layer(Set<WidgetState> states, {required List<Color> raised, required List<Color> pressed, required bool onGold, Widget? child}) {
    final disabled = states.contains(WidgetState.disabled);
    final down = states.contains(WidgetState.pressed);
    final colors = (down ? pressed : raised).map((c) => disabled ? c.withValues(alpha: 0.4) : c).toList();
    return Ink(
      decoration: ShapeDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors, stops: const [0, 0.5, 1]),
        shape: ChawliBevelBorder(
          borderRadius: const BorderRadius.all(Radius.circular(radius)),
          width: 1.2,
          onGold: onGold,
          // Pressed: the catch-light disappears, as if pushed into the surface.
          sheen: !down && !disabled,
        ),
      ),
      child: child,
    );
  }
}

/// Tab indicator: a raised metallic gold pill behind the selected tab (the
/// same surface as the dashboard's active pills), inset from the tab edges.
class ChawliTabIndicator extends Decoration {
  const ChawliTabIndicator();

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _ChawliTabIndicatorPainter();
}

class _ChawliTabIndicatorPainter extends BoxPainter {
  static const _border = ChawliBevelBorder(borderRadius: BorderRadius.all(Radius.circular(10)), width: 1, onGold: true);

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null) return;
    final rect = offset & size;
    final pill = Rect.fromLTRB(rect.left + 2, rect.top + 6, rect.right - 2, rect.bottom - 6);
    if (pill.isEmpty) return;
    final rrect = RRect.fromRectAndRadius(pill, const Radius.circular(10));
    canvas.drawRRect(
      rrect.shift(const Offset(0, 2)),
      Paint()
        ..color = ChawliColors.shadow(0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: ChawliButtonBackgrounds._goldRaised,
        ).createShader(pill),
    );
    _border.paint(canvas, pill, textDirection: configuration.textDirection);
  }
}
