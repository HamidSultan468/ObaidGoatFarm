import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import '../theme/chawli_theme.dart';

/// Interface font of the Chawli screens: the condensed Roboto that the
/// reference image uses (Android system family; other platforms fall back
/// to their default sans-serif).
const String kChawliUiFont = 'sans-serif-condensed';

/// PURE 3D surface of the Chawli design: gold border, deep drop shadow,
/// vertical gradient and a glossy highlight on the top half.
class Chawli3D extends StatelessWidget {
  const Chawli3D({
    super.key,
    required this.child,
    this.radius = 14,
    this.gold = false,
    this.pill = false,
    this.padding,
    this.height,
    this.width,
    this.onTap,
    this.semanticLabel,
    this.fill,
  });

  final Widget child;
  final double radius;
  final bool gold;
  final bool pill;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final double? width;
  final VoidCallback? onTap;
  final String? semanticLabel;

  /// Optional custom fill (for example the green search button).
  final Gradient? fill;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(pill ? 999 : radius);
    final background =
        fill ??
        (gold
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                // Measured from the reference image (active tab, pills).
                colors: [Color(0xFFF6D891), Color(0xFFE4BE73), Color(0xFFD2A658)],
                stops: [0, 0.5, 1],
              )
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [ChawliColors.cardHi, ChawliColors.cardMid, ChawliColors.cardLo],
                stops: [0, 0.42, 1],
              ));
    final gloss = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: gold ? 0.38 : 0.13),
            Colors.white.withValues(alpha: 0),
            Colors.transparent,
            Colors.black.withValues(alpha: gold ? 0.22 : 0.38),
          ],
          stops: const [0, 0.46, 0.86, 1],
        ),
      ),
    );

    Widget content = Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(child: IgnorePointer(child: gloss)),
        Padding(padding: padding ?? EdgeInsets.zero, child: child),
      ],
    );

    if (onTap != null) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(borderRadius: borderRadius, onTap: onTap, child: content),
      );
    }

    final surface = Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: background,
        border: Border.all(color: gold ? ChawliColors.goldBorderOnGold : ChawliColors.gold.withValues(alpha: 0.85), width: 1.3),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.75), blurRadius: 16, offset: const Offset(0, 7)),
          BoxShadow(color: ChawliColors.gold.withValues(alpha: gold ? 0.35 : 0.14), blurRadius: 8),
        ],
      ),
      child: ClipRRect(borderRadius: borderRadius, child: content),
    );

    // A given label already describes the whole surface; the visible text
    // inside must not be read a second time ("Login Login").
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      child: semanticLabel != null ? ExcludeSemantics(child: surface) : surface,
    );
  }
}

/// Draws an icon shape in the given colour at the given size.
typedef ChawliGlyph = Widget Function(double size, Color color);

/// A 3D raised gold icon: deep drop shadow, a darker edge underneath for
/// thickness, a bevel rim (light up-left, dark down-right), a gold gradient
/// face, a soft centre light and a glossy highlight on the top half.
/// [dark] gives the stamped dark-bronze version used on gold surfaces.
class Chawli3DIcon extends StatelessWidget {
  const Chawli3DIcon(IconData this.icon, {super.key, this.size = 24, this.dark = false}) : glyph = null;
  const Chawli3DIcon.custom(ChawliGlyph this.glyph, {super.key, this.size = 24, this.dark = false}) : icon = null;

  final IconData? icon;
  final ChawliGlyph? glyph;
  final double size;
  final bool dark;

  Widget _shape(Color color) => glyph != null ? glyph!(size, color) : Icon(icon, size: size, color: color);

  @override
  Widget build(BuildContext context) {
    final face = dark
        ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF7A5718), Color(0xFF4A320A), Color(0xFF2A1C05)],
          )
        : const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF4C8), Color(0xFFF3D585), Color(0xFFD9B45B), Color(0xFF9A7222)],
            stops: [0, 0.3, 0.62, 1],
          );
    Widget masked(Gradient gradient) => ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (rect) => gradient.createShader(rect),
      child: _shape(Colors.white),
    );

    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Deep drop shadow.
            Transform.translate(
              offset: Offset(0, size * 0.09),
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: size * 0.05, sigmaY: size * 0.05),
                child: _shape(Colors.black.withValues(alpha: dark ? 0.3 : 0.9)),
              ),
            ),
            // Edge underneath the face: gives the icon thickness.
            Transform.translate(
              offset: Offset(0, size * 0.04),
              child: _shape(dark ? const Color(0xAAFFF0BE) : const Color(0xFF5E420F)),
            ),
            // Bevel: a bright rim up-left and a dark rim down-right peek out
            // around the face so the edges read as raised gold relief.
            Transform.translate(
              offset: Offset(-size * 0.022, -size * 0.022),
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: size * 0.012, sigmaY: size * 0.012),
                child: _shape(dark ? const Color(0x66FFF0BE) : const Color(0xFFFFF7DA)),
              ),
            ),
            Transform.translate(
              offset: Offset(size * 0.02, size * 0.02),
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: size * 0.012, sigmaY: size * 0.012),
                child: _shape(dark ? const Color(0xFF1E1404) : const Color(0xFF7A5514)),
              ),
            ),
            // Gold face.
            masked(face),
            // Soft centre light: the face bulges slightly (relief, not flat fill).
            masked(
              RadialGradient(
                center: const Alignment(-0.3, -0.45),
                radius: 0.85,
                colors: [Colors.white.withValues(alpha: dark ? 0.12 : 0.28), Colors.white.withValues(alpha: 0)],
              ),
            ),
            // Glossy highlight on the top half.
            masked(
              LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.white.withValues(alpha: dark ? 0.25 : 0.5), Colors.white.withValues(alpha: 0)],
                stops: const [0, 0.5],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gold gradient text with a deep shadow (raised 3D lettering).
class GoldText extends StatelessWidget {
  const GoldText(this.text, {super.key, required this.style, this.textAlign, this.maxLines});

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    Text build(TextStyle s) => Text(text, style: s, textAlign: textAlign, maxLines: maxLines, overflow: maxLines == null ? null : TextOverflow.ellipsis);
    return Stack(
      // Centred text stays centred when the parent stretches this widget.
      alignment: textAlign == TextAlign.center ? Alignment.topCenter : AlignmentDirectional.topStart,
      children: [
        ExcludeSemantics(
          child: build(
            style.copyWith(
              color: const Color(0xFF3A2806),
              shadows: const [
                Shadow(color: Color(0xE6000000), offset: Offset(0, 2.5), blurRadius: 3),
                Shadow(color: Color(0x66000000), offset: Offset(0, 1), blurRadius: 1),
              ],
            ),
          ),
        ),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF0BC), Color(0xFFF0CF78), Color(0xFFD4A947), Color(0xFFB08A2E)],
            stops: [0, 0.35, 0.65, 1],
          ).createShader(rect),
          child: build(style.copyWith(color: Colors.white, shadows: const [])),
        ),
      ],
    );
  }
}

/// Dark green-black leather background: the texture cut from the approved
/// reference image (assets/images/leather_bg.jpg), covering the whole area.
class ChawliBackground extends StatelessWidget {
  const ChawliBackground({super.key, required this.child});
  final Widget child;

  static const asset = 'assets/images/leather_bg.jpg';

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: ChawliColors.bg,
        image: DecorationImage(image: AssetImage(asset), fit: BoxFit.cover, alignment: Alignment.topCenter, filterQuality: FilterQuality.medium),
      ),
      child: child,
    );
  }
}
