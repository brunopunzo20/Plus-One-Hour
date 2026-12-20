import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/fictional_time.dart';
import 'clock_skins.dart';

/// Disegna il quadrante a 25 ore.
/// Angolo 0 è in alto; il giro completo è il giorno fittizio di 25 ore.
class ClockPainter extends CustomPainter {
  ClockPainter({required this.time, required this.palette});

  final FictionalTime time;
  final ClockPalette palette;

  static const int _slots = FictionalTime.hoursPerDay;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;

    _paintFace(canvas, center, r);
    _paintTicks(canvas, center, r);
    _paintProgressRing(canvas, center, r);
    _paintPlusOneArc(canvas, center, r);
    _paintNumerals(canvas, center, r);
    _paintHands(canvas, center, r);
  }

  void _paintFace(Canvas canvas, Offset c, double r) {
    final faceR = r * 0.92;
    final paint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.3),
        radius: 0.6,
        colors: [palette.faceCenter, palette.faceEdge],
      ).createShader(Rect.fromCircle(center: c, radius: faceR));
    canvas.drawCircle(c, faceR, paint);
    canvas.drawCircle(
      c,
      faceR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = palette.tick.withValues(alpha: 0.08),
    );
  }

  void _paintTicks(Canvas canvas, Offset c, double r) {
    for (var h = 0; h < _slots; h++) {
      final fraction = h / _slots;
      final major = h % 6 == 0;
      final isPlus = h == _slots - 1;
      final inner = r * (major ? 0.70 : 0.78);
      final outer = r * 0.86;
      final paint = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = major ? 2 : 1
        ..color = isPlus
            ? palette.accent
            : palette.tick.withValues(alpha: major ? 0.6 : 0.2);
      canvas.drawLine(
        _polar(c, inner, fraction),
        _polar(c, outer, fraction),
        paint,
      );
    }
  }

  void _paintProgressRing(Canvas canvas, Offset c, double r) {
    final rect = Rect.fromCircle(center: c, radius: r * 0.97);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * time.dayFraction,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = palette.accent.withValues(alpha: 0.85),
    );
  }

  /// Evidenzia la tacca 24: l'arco tra la 24ª e la 25ª ora.
  void _paintPlusOneArc(Canvas canvas, Offset c, double r) {
    final rect = Rect.fromCircle(center: c, radius: r * 0.86);
    final start = -math.pi / 2 + 2 * math.pi * (_slots - 1) / _slots;
    final sweep = 2 * math.pi / _slots;
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = palette.accent
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  void _paintNumerals(Canvas canvas, Offset c, double r) {
    for (final h in const [0, 6, 12, 18, 24]) {
      final pos = _polar(c, r * 0.58, h / _slots);
      final tp = TextPainter(
        text: TextSpan(
          text: '$h',
          style: TextStyle(
            color: h == 24 ? palette.accent : palette.numeral,
            fontSize: r * 0.075,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }
  }

  void _paintHands(Canvas canvas, Offset c, double r) {
    final micros = time.fictionalMicros;
    const hourMicros = 3600 * 1000000;
    const minuteMicros = 60 * 1000000;

    final hourFraction = time.dayFraction;
    final minuteFraction = (micros % hourMicros) / hourMicros;
    final secondFraction = (micros % minuteMicros) / minuteMicros;

    final hourPaint = Paint()
      ..strokeWidth = r * 0.025
      ..strokeCap = StrokeCap.round
      ..color = palette.hand;
    final minutePaint = Paint()
      ..strokeWidth = r * 0.013
      ..strokeCap = StrokeCap.round
      ..color = palette.hand.withValues(alpha: 0.9);
    final secondPaint = Paint()
      ..strokeWidth = r * 0.007
      ..strokeCap = StrokeCap.round
      ..color = palette.accent;

    canvas.drawLine(c, _polar(c, r * 0.46, hourFraction), hourPaint);
    canvas.drawLine(c, _polar(c, r * 0.66, minuteFraction), minutePaint);
    canvas.drawLine(
      _polar(c, -r * 0.08, secondFraction),
      _polar(c, r * 0.76, secondFraction),
      secondPaint,
    );
    canvas.drawCircle(c, r * 0.035, Paint()..color = palette.accent);
  }

  static Offset _polar(Offset c, double radius, double fraction) {
    final a = fraction * 2 * math.pi - math.pi / 2;
    return c + Offset(math.cos(a), math.sin(a)) * radius;
  }

  @override
  bool shouldRepaint(ClockPainter old) =>
      old.time != time || old.palette != palette;
}
