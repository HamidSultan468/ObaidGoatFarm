import 'package:flutter/material.dart';

/// Shows [child] (the round logo) turning slowly and endlessly. Honours the
/// device's "remove animations" accessibility setting by standing still.
class SpinningLogo extends StatefulWidget {
  const SpinningLogo({super.key, required this.child, this.size = 104, this.period = const Duration(seconds: 16)});
  final Widget child;
  final double size;
  final Duration period;

  @override
  State<SpinningLogo> createState() => _SpinningLogoState();
}

class _SpinningLogoState extends State<SpinningLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: widget.period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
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
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: RotationTransition(
        turns: _controller,
        child: ClipOval(child: widget.child),
      ),
    );
  }
}
