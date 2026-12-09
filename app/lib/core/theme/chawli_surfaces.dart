import 'package:flutter/material.dart';

import 'chawli_theme.dart';

/// A rounded-rectangle border that paints the Chawli 3D rim: a metallic gold
/// gradient (light at the top, dark at the bottom) plus a faint inner sheen
/// along the top edge. Used by ThemeData for cards, dialogs, sheets, chips,
/// menus and buttons, so every Material surface gets the same bevel as the
/// dashboard's Chawli3D widget without changing any screen code.
class ChawliBevelBorder extends RoundedRectangleBorder {
  const ChawliBevelBorder({super.borderRadius = BorderRadius.zero, this.width = 1.3, this.onGold = false, this.sheen = true});

  /// Rim thickness.
  final double width;

  /// True for gold-filled controls: the rim is a light gold highlight instead
  /// of the gold-on-leather gradient.
  final bool onGold;

  /// Whether the soft top highlight is drawn inside the rim.
  final bool sheen;

  static const _rimOnLeather = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [ChawliColors.goldHi, ChawliColors.gold, ChawliColors.goldLo],
    stops: [0, 0.45, 1],
  );

  static const _rimOnGold = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFF1C4), ChawliColors.goldBorderOnGold, ChawliColors.goldLo],
    stops: [0, 0.4, 1],
  );

  @override
  BorderSide get side => BorderSide(color: ChawliColors.gold, width: width);

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(width);

  @override
  ShapeBorder scale(double t) => ChawliBevelBorder(borderRadius: borderRadius * t, width: width * t, onGold: onGold, sheen: sheen);

  /// Buttons merge their `side` into the shape (and the theme passes
  /// [BorderSide.none] so no flat outline is drawn on top); the bevel keeps
  /// its own rim width, and a wider explicit side only thickens it.
  @override
  ChawliBevelBorder copyWith({BorderSide? side, BorderRadiusGeometry? borderRadius}) => ChawliBevelBorder(
    borderRadius: borderRadius ?? this.borderRadius,
    width: side != null && side.width > width ? side.width : width,
    onGold: onGold,
    sheen: sheen,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is ChawliBevelBorder) {
      return ChawliBevelBorder(
        borderRadius: BorderRadiusGeometry.lerp(a.borderRadius, borderRadius, t)!,
        width: a.width + (width - a.width) * t,
        onGold: t < 0.5 ? a.onGold : onGold,
        sheen: t < 0.5 ? a.sheen : sheen,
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
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty || width <= 0) return;
    final outer = borderRadius.resolve(textDirection).toRRect(rect);
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..shader = (onGold ? _rimOnGold : _rimOnLeather).createShader(rect);
    canvas.drawRRect(outer.deflate(width / 2), rim);

    if (!sheen) return;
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
        colors: [Colors.white.withValues(alpha: onGold ? 0.55 : 0.22), Colors.white.withValues(alpha: 0)],
        stops: const [0, 0.5],
      ).createShader(rect);
    canvas.drawRRect(inner, light);
  }

  @override
  bool operator ==(Object other) =>
      other is ChawliBevelBorder && other.borderRadius == borderRadius && other.width == width && other.onGold == onGold && other.sheen == sheen;

  @override
  int get hashCode => Object.hash(borderRadius, width, onGold, sheen);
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
  static const _leatherRaised = [ChawliColors.cardHi, ChawliColors.cardMid, ChawliColors.cardLo];
  static const _leatherPressed = [Color(0xFF0E1411), ChawliColors.cardLo, ChawliColors.cardMid];

  static Widget gold(BuildContext context, Set<WidgetState> states, Widget? child) =>
      _layer(states, raised: _goldRaised, pressed: _goldPressed, onGold: true, child: child);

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
