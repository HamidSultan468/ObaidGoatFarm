import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/chawli_theme.dart';

/// The Chawli logo as a 3D coin: turns around its vertical axis once every
/// [period] (6 s by default), with a gold rim, both faces readable and a soft
/// shadow underneath. Stands still when the device asks to remove animations.
/// With [spin] false it is shown flat, facing front (0°), as in the home
/// header of the reference image. [size] is the coin's width; the coin is
/// slightly oval, like the picture cut from the reference.
class CoinLogo extends StatefulWidget {
  const CoinLogo({super.key, this.size = 64, this.period = const Duration(seconds: 6), this.spin = true});

  final double size;
  final Duration period;
  final bool spin;

  /// The coin cut from the approved reference image (transparent PNG).
  static const asset = 'assets/images/coin_logo.png';

  /// Height / width of [asset].
  static const aspect = 392 / 432;

  @override
  State<CoinLogo> createState() => _CoinLogoState();
}

class _CoinLogoState extends State<CoinLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: widget.period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.spin || MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final height = size * CoinLogo.aspect;
    if (!widget.spin) {
      return Semantics(
        label: 'Chawli Smart Farms',
        image: true,
        child: SizedBox(
          width: size,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.elliptical(size / 2, height / 2)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.7), blurRadius: size * 0.08, offset: Offset(0, size * 0.05))],
            ),
            child: Image.asset(CoinLogo.asset, fit: BoxFit.fill, filterQuality: FilterQuality.high),
          ),
        ),
      );
    }
    final thickness = size * 0.05;
    final oval = BorderRadius.all(Radius.elliptical(size / 2, height / 2));
    return Semantics(
      label: 'Chawli Smart Farms',
      image: true,
      child: SizedBox(
        width: size,
        height: height + size * 0.16,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // Soft contact shadow under the coin (does not turn).
            Positioned(
              bottom: 0,
              child: Container(
                width: size * 0.7,
                height: size * 0.12,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: size * 0.14, spreadRadius: size * 0.01)],
                ),
              ),
            ),
            SizedBox(
              width: size,
              height: height,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final angle = _controller.value * 2 * math.pi;
                  final facingFront = math.cos(angle) >= 0;
                  Matrix4 turn(double z) => Matrix4.identity()
                    ..setEntry(3, 2, 0.0022)
                    ..rotateY(angle)
                    ..translateByDouble(0.0, 0.0, z, 1.0);

                  Widget rim(double z) => Transform(
                    alignment: Alignment.center,
                    transform: turn(z),
                    child: Container(
                      width: size,
                      height: height,
                      decoration: BoxDecoration(
                        borderRadius: oval,
                        gradient: const LinearGradient(colors: [ChawliColors.goldLo, ChawliColors.goldHi, ChawliColors.goldLo]),
                      ),
                    ),
                  );

                  Widget face(bool front) => Transform(
                    alignment: Alignment.center,
                    // The back face is the same picture turned half a circle, so it reads correctly.
                    transform: front ? turn(thickness) : (turn(thickness)..rotateY(math.pi)),
                    child: SizedBox(
                      width: size,
                      height: height,
                      child: Image.asset(CoinLogo.asset, fit: BoxFit.fill, filterQuality: FilterQuality.high),
                    ),
                  );

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      for (final z in [-thickness, -thickness / 2, 0.0, thickness / 2]) rim(z),
                      face(facingFront),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
