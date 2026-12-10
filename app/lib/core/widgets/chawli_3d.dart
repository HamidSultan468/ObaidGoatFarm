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
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [ChawliColors.cardHi, ChawliColors.cardMid, ChawliColors.cardLo],
                stops: [0, 0.42, 1],
              ));
    final glossStrength = gold ? ChawliDesign.depthGloss : ChawliDesign.glossFactor;
    final gloss = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: (gold ? 0.38 : 0.13) * glossStrength),
            Colors.white.withValues(alpha: 0),
            Colors.transparent,
            ChawliColors.shadow(gold ? 0.22 : 0.38),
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
          BoxShadow(color: ChawliColors.shadow(0.75), blurRadius: 16, offset: const Offset(0, 7)),
          BoxShadow(color: ChawliColors.gold.withValues(alpha: (gold ? 0.35 : 0.14) * ChawliDesign.depthGloss), blurRadius: 8),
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
  const Chawli3DIcon(IconData this.icon, {super.key, this.size = 24, this.dark = false, this.accent = ChawliAccent.gold}) : glyph = null;
  const Chawli3DIcon.custom(ChawliGlyph this.glyph, {super.key, this.size = 24, this.dark = false, this.accent = ChawliAccent.gold}) : icon = null;

  final IconData? icon;
  final ChawliGlyph? glyph;
  final double size;
  final bool dark;

  /// Metal of the icon face (gold unless a dashboard element is recoloured).
  final ChawliAccent accent;

  Widget _shape(Color color) => glyph != null ? glyph!(size, color) : Icon(icon, size: size, color: color);

  @override
  Widget build(BuildContext context) {
    final metal = ChawliColors.palette.metal(accent);
    final shadowFactor = ChawliDesign.shadowFactor;
    final face = dark
        ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF7A5718), Color(0xFF4A320A), Color(0xFF2A1C05)],
          )
        : LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: metal.iconFace,
            stops: const [0, 0.3, 0.62, 1],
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
            if (shadowFactor > 0)
              Transform.translate(
                offset: Offset(0, size * 0.09),
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: size * 0.05, sigmaY: size * 0.05),
                  child: _shape(dark ? Colors.black.withValues(alpha: 0.3 * shadowFactor) : metal.dropShadow.withValues(alpha: metal.dropShadow.a * shadowFactor)),
                ),
              ),
            // Edge underneath the face: gives the icon thickness.
            Transform.translate(
              offset: Offset(0, size * 0.04),
              child: _shape(dark ? const Color(0xAAFFF0BE) : metal.iconEdge),
            ),
            // Bevel: a bright rim up-left and a dark rim down-right peek out
            // around the face so the edges read as raised gold relief.
            Transform.translate(
              offset: Offset(-size * 0.022, -size * 0.022),
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: size * 0.012, sigmaY: size * 0.012),
                child: _shape(dark ? const Color(0x66FFF0BE) : metal.bevelLight),
              ),
            ),
            Transform.translate(
              offset: Offset(size * 0.02, size * 0.02),
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: size * 0.012, sigmaY: size * 0.012),
                child: _shape(dark ? const Color(0xFF1E1404) : metal.bevelDark),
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
  const GoldText(this.text, {super.key, required this.style, this.textAlign, this.maxLines, this.accent = ChawliAccent.gold});

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;
  final int? maxLines;

  /// Metal of the lettering (gold unless a dashboard element is recoloured).
  final ChawliAccent accent;

  @override
  Widget build(BuildContext context) {
    Text build(TextStyle s) => Text(text, style: s, textAlign: textAlign, maxLines: maxLines, overflow: maxLines == null ? null : TextOverflow.ellipsis);
    final metal = ChawliColors.palette.metal(accent);
    final raised = ChawliDesign.shadowFactor > 0;
    return Stack(
      // Centred text stays centred when the parent stretches this widget.
      alignment: textAlign == TextAlign.center ? Alignment.topCenter : AlignmentDirectional.topStart,
      children: [
        ExcludeSemantics(
          child: build(
            style.copyWith(color: metal.textBase, shadows: raised ? metal.textShadows : const []),
          ),
        ),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: metal.text,
            stops: const [0, 0.35, 0.65, 1],
          ).createShader(rect),
          child: build(style.copyWith(color: Colors.white, shadows: const [])),
        ),
      ],
    );
  }
}

/// Leather background: the texture cut from the approved reference image
/// (assets/images/leather_bg.jpg), tinted for the active leather theme and
/// Day/Night, covering the whole area. With the texture turned off in
/// Settings -> Designs it is a plain leather-tone gradient.
class ChawliBackground extends StatelessWidget {
  const ChawliBackground({super.key, required this.child});
  final Widget child;

  static const asset = 'assets/images/leather_bg.jpg';

  @override
  Widget build(BuildContext context) {
    final palette = ChawliColors.palette;
    if (!ChawliDesign.texture) {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(palette.bg, palette.cardHi, 0.35)!, palette.bg],
          ),
        ),
        child: child,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.bg,
        image: DecorationImage(
          image: const AssetImage(asset),
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          filterQuality: FilterQuality.medium,
          colorFilter: palette.texture,
        ),
      ),
      child: child,
    );
  }
}
