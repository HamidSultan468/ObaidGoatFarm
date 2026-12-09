import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Custom icon shapes for the Chawli design (Material has no goat or wheat).
/// Each one is a [ChawliGlyph] for `Chawli3DIcon.custom`, which renders it as
/// raised 3D gold. Shapes are drawn on a 24x24 grid and scaled.
class ChawliGlyphs {
  ChawliGlyphs._();

  static Widget goat(double size, Color color) => CustomPaint(size: Size.square(size), painter: _GoatPainter(color));
  static Widget wheat(double size, Color color) => CustomPaint(size: Size.square(size), painter: _WheatPainter(color));
  static Widget partlyCloudy(double size, Color color) => CustomPaint(size: Size.square(size), painter: _PartlyCloudyPainter(color));
  static Widget house(double size, Color color) => CustomPaint(size: Size.square(size), painter: _HousePainter(color));
  static Widget calculator(double size, Color color) => CustomPaint(size: Size.square(size), painter: _CalculatorPainter(color));
  static Widget chatBubble(double size, Color color) => CustomPaint(size: Size.square(size), painter: _ChatBubblePainter(color));
  static Widget chip(double size, Color color) => CustomPaint(size: Size.square(size), painter: _ChipPainter(color));
  static Widget bulb(double size, Color color) => CustomPaint(size: Size.square(size), painter: _BulbPainter(color));
  static Widget staff(double size, Color color) => CustomPaint(size: Size.square(size), painter: _StaffPainter(color));
  static Widget bell(double size, Color color) => CustomPaint(size: Size.square(size), painter: _BellPainter(color));
  static Widget bank(double size, Color color) => CustomPaint(size: Size.square(size), painter: _BankPainter(color));
  static Widget pin(double size, Color color) => CustomPaint(size: Size.square(size), painter: _PinPainter(color));
  static Widget bolt(double size, Color color) => CustomPaint(size: Size.square(size), painter: _BoltPainter(color));
  static Widget gear(double size, Color color) => CustomPaint(size: Size.square(size), painter: _GearPainter(color));

  /// Sparkle + chat bubble ("Connect AI").
  static Widget connectAi(double size, Color color) => SizedBox.square(
    dimension: size,
    child: Stack(
      children: [
        Positioned(left: 0, top: 0, child: Icon(Icons.auto_awesome, size: size * 0.6, color: color)),
        Positioned(right: 0, bottom: 0, child: Icon(Icons.textsms_rounded, size: size * 0.62, color: color)),
      ],
    ),
  );
}

abstract class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.color);
  final Color color;

  void draw(Canvas canvas, Paint fill);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    canvas.saveLayer(const Rect.fromLTWH(-2, -2, 28, 28), Paint());
    draw(canvas, Paint()..color = color..isAntiAlias = true);
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter oldDelegate) => oldDelegate.color != color;
}

/// A standing goat facing right (as in the reference): one solid silhouette
/// with a rounded body, four legs, raised tail, beard, ear and a horn that
/// curves back.
class _GoatPainter extends _GlyphPainter {
  const _GoatPainter(super.color);

  @override
  void draw(Canvas canvas, Paint fill) {
    // Shorter legs than the body length; shift down to stay centred.
    canvas.translate(0, 0.7);
    // Long, low body as in the reference: back level with the head, slim
    // tapering legs, the hind leg with a slight hock bend.
    final body = Path()
      ..moveTo(3.6, 9.8)
      ..quadraticBezierTo(9.5, 8.4, 15.6, 8.9)
      ..quadraticBezierTo(16.6, 7.0, 17.6, 5.4)
      ..quadraticBezierTo(18.4, 4.4, 19.6, 4.7)
      ..lineTo(22.6, 7.2)
      ..quadraticBezierTo(22.8, 8.5, 21.8, 8.6)
      ..lineTo(20.3, 8.5)
      ..lineTo(19.8, 10.8)
      ..lineTo(19.0, 9.2)
      ..quadraticBezierTo(18.0, 10.6, 17.8, 12.6)
      ..lineTo(17.3, 14.2)
      ..lineTo(17.0, 18.6)
      ..lineTo(17.3, 19.4)
      ..lineTo(15.8, 19.4)
      ..lineTo(15.8, 15.2)
      ..lineTo(15.3, 15.0)
      ..lineTo(14.9, 19.4)
      ..lineTo(13.7, 19.4)
      ..lineTo(13.8, 14.6)
      ..quadraticBezierTo(11.0, 15.2, 8.6, 14.5)
      ..lineTo(8.4, 19.4)
      ..lineTo(7.1, 19.4)
      ..lineTo(7.0, 15.4)
      ..lineTo(6.5, 15.2)
      ..lineTo(6.1, 16.6)
      ..lineTo(6.0, 19.4)
      ..lineTo(4.7, 19.4)
      ..lineTo(4.8, 16.6)
      ..lineTo(4.3, 14.6)
      ..quadraticBezierTo(3.2, 12.2, 3.6, 9.8)
      ..close();
    canvas.drawPath(body, fill);
    // Raised tail.
    canvas.drawPath(
      Path()
        ..moveTo(3.9, 10.4)
        ..lineTo(2.6, 7.6)
        ..lineTo(5.0, 9.5)
        ..close(),
      fill,
    );
    // Ear.
    canvas.drawPath(
      Path()
        ..moveTo(18.2, 6.0)
        ..lineTo(15.9, 7.3)
        ..lineTo(18.0, 7.2)
        ..close(),
      fill,
    );
    // Horn curving back.
    canvas.drawPath(
      Path()
        ..moveTo(18.8, 5.0)
        ..quadraticBezierTo(18.0, 1.8, 15.4, 2.4),
      Paint()
        ..color = fill.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round,
    );
    // Eye (cut out).
    canvas.drawCircle(const Offset(20.2, 6.3), 0.5, Paint()..blendMode = BlendMode.clear);
  }
}

/// Two wheat ears leaning right (a large one and a smaller one), with grains
/// on both sides of each stalk and fine awns at the top, as in the reference.
class _WheatPainter extends _GlyphPainter {
  const _WheatPainter(super.color);

  void _ear(Canvas canvas, Paint fill, Offset base, double angle, double scale) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angle);
    canvas.scale(scale);
    final line = Paint()
      ..color = fill.color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset.zero, const Offset(0, -19), line..strokeWidth = 1.2);
    for (var i = 0; i < 5; i++) {
      final y = -7.5 - i * 2.5;
      for (final side in [-1.0, 1.0]) {
        canvas.save();
        canvas.translate(side * 1.25, y);
        canvas.rotate(side * 0.5);
        canvas.drawOval(const Rect.fromLTWH(-1.15, -2.4, 2.3, 4.8), fill);
        canvas.restore();
      }
    }
    canvas.drawOval(const Rect.fromLTWH(-1.1, -22.0, 2.2, 4.6), fill);
    // Awns.
    line.strokeWidth = 0.45;
    for (final dx in [-1.6, 1.6]) {
      canvas.drawLine(Offset(dx, -18.5), Offset(dx * 2.2, -23.5), line);
    }
    canvas.restore();
  }

  @override
  void draw(Canvas canvas, Paint fill) {
    _ear(canvas, fill, const Offset(5.0, 22.5), 0.72, 0.92);
    _ear(canvas, fill, const Offset(13.2, 22.5), 0.72, 0.58);
  }
}

/// A house with a chimney on the right and a door cut out.
class _HousePainter extends _GlyphPainter {
  const _HousePainter(super.color);

  @override
  void draw(Canvas canvas, Paint fill) {
    canvas.drawRect(const Rect.fromLTRB(15.6, 3.6, 18.4, 9.5), fill);
    canvas.drawPath(
      Path()
        ..moveTo(12, 2.6)
        ..lineTo(22.6, 11.8)
        ..lineTo(19.8, 11.8)
        ..lineTo(19.8, 21.6)
        ..lineTo(4.2, 21.6)
        ..lineTo(4.2, 11.8)
        ..lineTo(1.4, 11.8)
        ..close(),
      fill,
    );
    canvas.drawRRect(RRect.fromLTRBR(9.9, 14.6, 14.1, 21.8, const Radius.circular(0.5)), Paint()..blendMode = BlendMode.clear);
  }
}

/// A calculator: rounded body, display and a 4 x 3 key grid cut out.
class _CalculatorPainter extends _GlyphPainter {
  const _CalculatorPainter(super.color);

  @override
  void draw(Canvas canvas, Paint fill) {
    canvas.drawRRect(RRect.fromLTRBR(3.6, 1.6, 20.4, 22.4, const Radius.circular(2.4)), fill);
    final clear = Paint()..blendMode = BlendMode.clear;
    canvas.drawRRect(RRect.fromLTRBR(6.2, 4.2, 17.8, 8.6, const Radius.circular(0.8)), clear);
    for (final y in [12.0, 15.4, 18.8]) {
      for (final x in [7.4, 10.5, 13.5, 16.6]) {
        canvas.drawCircle(Offset(x, y), 1.05, clear);
      }
    }
  }
}

/// A round speech bubble with its tail at the bottom left and two lines.
class _ChatBubblePainter extends _GlyphPainter {
  const _ChatBubblePainter(super.color);

  @override
  void draw(Canvas canvas, Paint fill) {
    canvas.drawOval(const Rect.fromLTRB(1.8, 2.6, 22.2, 18.6), fill);
    canvas.drawPath(
      Path()
        ..moveTo(5.0, 14.6)
        ..lineTo(2.8, 21.8)
        ..lineTo(10.6, 17.6)
        ..close(),
      fill,
    );
    final clear = Paint()..blendMode = BlendMode.clear;
    canvas.drawRRect(RRect.fromLTRBR(9.0, 8.0, 15.0, 9.3, const Radius.circular(0.65)), clear);
    canvas.drawRRect(RRect.fromLTRBR(7.4, 11.0, 16.6, 12.3, const Radius.circular(0.65)), clear);
  }
}

/// A chip: thick square frame with a tab on each side and a solid centre.
class _ChipPainter extends _GlyphPainter {
  const _ChipPainter(super.color);

  @override
  void draw(Canvas canvas, Paint fill) {
    canvas.drawRect(const Rect.fromLTRB(4.2, 4.2, 19.8, 19.8), fill);
    canvas.drawRect(const Rect.fromLTRB(6.6, 6.6, 17.4, 17.4), Paint()..blendMode = BlendMode.clear);
    canvas.drawRect(const Rect.fromLTRB(9.4, 9.4, 14.6, 14.6), fill);
    for (final r in const [
      Rect.fromLTRB(10.2, 1.2, 13.8, 4.4),
      Rect.fromLTRB(10.2, 19.6, 13.8, 22.8),
      Rect.fromLTRB(1.2, 10.2, 4.4, 13.8),
      Rect.fromLTRB(19.6, 10.2, 22.8, 13.8),
    ]) {
      canvas.drawRect(r, fill);
    }
  }
}

/// A light bulb with a screw base and five short rays above it.
class _BulbPainter extends _GlyphPainter {
  const _BulbPainter(super.color);

  @override
  void draw(Canvas canvas, Paint fill) {
    const centre = Offset(12, 10.6);
    canvas.drawCircle(centre, 4.9, fill);
    canvas.drawPath(
      Path()
        ..moveTo(8.6, 13.4)
        ..lineTo(15.4, 13.4)
        ..lineTo(14.4, 16.4)
        ..lineTo(9.6, 16.4)
        ..close(),
      fill,
    );
    canvas.drawRRect(RRect.fromLTRBR(9.4, 16.9, 14.6, 18.2, const Radius.circular(0.6)), fill);
    canvas.drawRRect(RRect.fromLTRBR(9.8, 18.7, 14.2, 20.0, const Radius.circular(0.6)), fill);
    canvas.drawRRect(RRect.fromLTRBR(10.8, 20.5, 13.2, 21.8, const Radius.circular(0.6)), fill);
    // Filament loop (cut out).
    canvas.drawArc(
      Rect.fromCircle(center: centre.translate(0, 0.6), radius: 1.6),
      math.pi,
      math.pi,
      false,
      Paint()
        ..blendMode = BlendMode.clear
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75,
    );
    final ray = Paint()
      ..color = fill.color
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    for (final degrees in [-90.0, -135.0, -45.0, 180.0, 0.0]) {
      final a = degrees * math.pi / 180;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(centre + d * 6.6, centre + d * 8.6, ray);
    }
  }
}

/// Sun behind a cloud, with a small gap between them.
class _PartlyCloudyPainter extends _GlyphPainter {
  const _PartlyCloudyPainter(super.color);

  void _cloud(Canvas canvas, Paint paint, double grow) {
    canvas.drawCircle(const Offset(8.4, 15.6), 3.7 + grow, paint);
    canvas.drawCircle(const Offset(12.6, 12.6), 4.6 + grow, paint);
    canvas.drawCircle(const Offset(16.8, 15.6), 3.6 + grow, paint);
    canvas.drawRRect(RRect.fromLTRBR(5.0 - grow, 14.4 - grow, 20.2 + grow, 19.4 + grow, Radius.circular(2.6 + grow)), paint);
  }

  @override
  void draw(Canvas canvas, Paint fill) {
    const sun = Offset(16.0, 8.0);
    canvas.drawCircle(sun, 3.6, fill);
    final ray = Paint()
      ..color = fill.color
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(sun + Offset(math.cos(a), math.sin(a)) * 5.0, sun + Offset(math.cos(a), math.sin(a)) * 6.6, ray);
    }
    _cloud(canvas, Paint()..blendMode = BlendMode.clear, 1.2);
    _cloud(canvas, fill, 0);
  }
}

/// Two people: one in front (left, larger) and one behind (right), with a
/// thin gap separating them.
class _StaffPainter extends _GlyphPainter {
  const _StaffPainter(super.color);

  @override
  void draw(Canvas canvas, Paint fill) {
    canvas.drawCircle(const Offset(16.2, 7.0), 3.3, fill);
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(10.4, 11.8, 22.4, 19.6, topLeft: const Radius.circular(5.6), topRight: const Radius.circular(5.6), bottomLeft: const Radius.circular(1.2), bottomRight: const Radius.circular(1.2)),
      fill,
    );
    final clear = Paint()..blendMode = BlendMode.clear;
    canvas.drawCircle(const Offset(9.0, 8.4), 4.9, clear);
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(0.8, 12.4, 17.2, 22.6, topLeft: const Radius.circular(7.2), topRight: const Radius.circular(7.2), bottomLeft: const Radius.circular(2.0), bottomRight: const Radius.circular(2.0)),
      clear,
    );
    canvas.drawCircle(const Offset(9.0, 8.4), 3.9, fill);
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(1.8, 13.4, 16.2, 21.6, topLeft: const Radius.circular(6.2), topRight: const Radius.circular(6.2), bottomLeft: const Radius.circular(1.2), bottomRight: const Radius.circular(1.2)),
      fill,
    );
  }
}

/// A classic bell: knob, rounded dome, flared rim and the clapper below.
class _BellPainter extends _GlyphPainter {
  const _BellPainter(super.color);

  @override
  void draw(Canvas canvas, Paint fill) {
    canvas.drawCircle(const Offset(12, 3.2), 1.5, fill);
    canvas.drawPath(
      Path()
        ..moveTo(12, 4.2)
        ..cubicTo(7.4, 4.4, 6.4, 8.6, 6.4, 12.6)
        ..quadraticBezierTo(6.2, 15.6, 3.6, 17.4)
        ..lineTo(20.4, 17.4)
        ..quadraticBezierTo(17.8, 15.6, 17.6, 12.6)
        ..cubicTo(17.6, 8.6, 16.6, 4.4, 12, 4.2)
        ..close(),
      fill,
    );
    canvas.drawRRect(RRect.fromLTRBR(2.8, 16.8, 21.2, 18.9, const Radius.circular(1.05)), fill);
    canvas.drawCircle(const Offset(12, 20.4), 2.0, fill);
  }
}

/// A bank building: pediment roof, beam, four columns and a stepped base.
class _BankPainter extends _GlyphPainter {
  const _BankPainter(super.color);

  @override
  void draw(Canvas canvas, Paint fill) {
    canvas.drawPath(
      Path()
        ..moveTo(12, 1.8)
        ..lineTo(22.2, 7.4)
        ..lineTo(1.8, 7.4)
        ..close(),
      fill,
    );
    canvas.drawRect(const Rect.fromLTRB(3.0, 8.2, 21.0, 9.9), fill);
    for (final x in [4.4, 8.6, 13.0, 17.2]) {
      canvas.drawRect(Rect.fromLTRB(x, 10.7, x + 2.4, 17.3), fill);
    }
    canvas.drawRect(const Rect.fromLTRB(3.0, 18.1, 21.0, 19.7), fill);
    canvas.drawRect(const Rect.fromLTRB(1.8, 20.4, 22.2, 22.2), fill);
    // Small round window in the pediment (cut out).
    canvas.drawCircle(const Offset(12, 5.2), 1.0, Paint()..blendMode = BlendMode.clear);
  }
}

/// A map pin (teardrop) with a round hole.
class _PinPainter extends _GlyphPainter {
  const _PinPainter(super.color);

  @override
  void draw(Canvas canvas, Paint fill) {
    const r = 7.0;
    const c = Offset(12, 9.2);
    canvas.drawPath(
      Path()
        ..moveTo(12, 22.4)
        ..cubicTo(9.0, 18.6, 5.0, 14.4, 5.0, 9.2)
        ..arcTo(Rect.fromCircle(center: c, radius: r), math.pi, math.pi, false)
        ..cubicTo(19.0, 14.4, 15.0, 18.6, 12, 22.4)
        ..close(),
      fill,
    );
    canvas.drawCircle(c, 2.8, Paint()..blendMode = BlendMode.clear);
  }
}

/// A slanted lightning bolt with softened corners.
class _BoltPainter extends _GlyphPainter {
  const _BoltPainter(super.color);

  @override
  void draw(Canvas canvas, Paint fill) {
    final path = Path()
      ..moveTo(15.4, 1.6)
      ..lineTo(5.4, 13.6)
      ..lineTo(11.2, 13.6)
      ..lineTo(8.8, 22.4)
      ..lineTo(18.6, 10.0)
      ..lineTo(12.8, 10.0)
      ..close();
    canvas.drawPath(path, fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = fill.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeJoin = StrokeJoin.round,
    );
  }
}

/// A settings gear: eight rounded teeth and a large round hole.
class _GearPainter extends _GlyphPainter {
  const _GearPainter(super.color);

  @override
  void draw(Canvas canvas, Paint fill) {
    const c = Offset(12, 12);
    canvas.drawCircle(c, 7.4, fill);
    for (var i = 0; i < 8; i++) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(i * math.pi / 4);
      canvas.drawRRect(RRect.fromLTRBR(-1.9, -10.8, 1.9, -6.0, const Radius.circular(0.9)), fill);
      canvas.restore();
    }
    canvas.drawCircle(c, 3.4, Paint()..blendMode = BlendMode.clear);
  }
}
