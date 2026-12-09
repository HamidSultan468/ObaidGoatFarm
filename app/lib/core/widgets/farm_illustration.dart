import 'package:flutter/material.dart';

/// A small vector farm scene (sky, hill, sun, goat silhouette) built from
/// plain Flutter primitives — used as decorative chrome on the dashboard
/// hero banner and the Goat Farm card. Purely illustrative, never a stand-in
/// for real data.
class FarmIllustration extends StatelessWidget {
  const FarmIllustration({super.key, this.borderRadius = 16});
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF7DD3FC), Color(0xFFBBF7D0)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: Stack(
          children: [
            Positioned(top: 10, right: 16, child: Icon(Icons.wb_sunny_rounded, color: Colors.amber.shade300, size: 28)),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 28,
              child: Container(color: const Color(0xFF4ADE80)),
            ),
            const Positioned(left: 14, bottom: 6, child: Icon(Icons.pets_rounded, color: Colors.white, size: 30)),
            const Positioned(left: 40, bottom: 4, child: Icon(Icons.pets_rounded, color: Colors.white70, size: 22)),
            const Positioned(right: 18, bottom: 2, child: Icon(Icons.agriculture_rounded, color: Colors.white, size: 26)),
          ],
        ),
      ),
    );
  }
}
