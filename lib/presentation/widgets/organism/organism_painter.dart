import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/dna_profile.dart';

class OrganismPainter extends CustomPainter {
  final DnaProfile profile;
  final double breatheScale;
  final double glowPulse;

  OrganismPainter({
    required this.profile,
    required this.breatheScale,
    required this.glowPulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final baseScale = profile.bodySize * breatheScale;
    final dominantColor =
        AppColors.forLanguage(profile.dominantLanguage);

    _drawAura(canvas, cx, cy, baseScale, dominantColor);
    _drawBody(canvas, cx, cy, baseScale, dominantColor);
    _drawHead(canvas, cx, cy, baseScale, dominantColor);
    _drawNeuralNet(canvas, cx, cy, baseScale, dominantColor);
    _drawCircuits(canvas, cx, cy, baseScale);
    _drawLanguageBadges(canvas, size, cx, cy, baseScale);
  }

  void _drawAura(Canvas canvas, double cx, double cy, double scale,
      Color dominantColor) {
    final intensity = profile.auraIntensity;
    for (int i = 3; i >= 1; i--) {
      final paint = Paint()
        ..color = dominantColor
            .withOpacity(0.04 * i * intensity * (0.8 + glowPulse * 0.2))
        ..maskFilter =
            MaskFilter.blur(BlurStyle.normal, 40.0 * i * scale);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: 160 * scale * i * 0.6,
          height: 220 * scale * i * 0.6,
        ),
        paint,
      );
    }
  }

  void _drawBody(Canvas canvas, double cx, double cy, double scale,
      Color color) {
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withOpacity(0.25),
          AppColors.surface.withOpacity(0.6),
          AppColors.background.withOpacity(0.8),
        ],
      ).createShader(Rect.fromCenter(
          center: Offset(cx, cy + 20 * scale),
          width: 120 * scale,
          height: 200 * scale))
      ..style = PaintingStyle.fill;

    final bodyOutline = Paint()
      ..color = color.withOpacity(0.6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    final torsoRect = Rect.fromCenter(
      center: Offset(cx, cy + 30 * scale),
      width: 80 * scale,
      height: 130 * scale,
    );
    final torsoRRect =
        RRect.fromRectAndRadius(torsoRect, Radius.circular(20 * scale));

    canvas.drawRRect(torsoRRect, bodyPaint);
    canvas.drawRRect(torsoRRect, bodyOutline);

    _drawArm(canvas, cx - 55 * scale, cy - 10 * scale, scale, color, false);
    _drawArm(canvas, cx + 55 * scale, cy - 10 * scale, scale, color, true);
    _drawLegs(canvas, cx, cy, scale, color);
  }

  void _drawArm(Canvas canvas, double x, double y, double scale,
      Color color, bool isRight) {
    final paint = Paint()
      ..color = color.withOpacity(0.5)
      ..strokeWidth = 14 * scale
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final glowPaint = Paint()
      ..color = color.withOpacity(0.2)
      ..strokeWidth = 20 * scale
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final dir = isRight ? 1 : -1;
    final p1 = Offset(x, y);
    final p2 = Offset(x + dir * 20 * scale, y + 50 * scale);
    final p3 = Offset(x + dir * 15 * scale, y + 100 * scale);

    final path = Path()
      ..moveTo(p1.dx, p1.dy)
      ..quadraticBezierTo(p2.dx, p2.dy, p3.dx, p3.dy);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);

    final handPaint = Paint()
      ..color = color.withOpacity(0.6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(p3, 8 * scale, handPaint);
  }

  void _drawLegs(Canvas canvas, double cx, double cy, double scale,
      Color color) {
    final paint = Paint()
      ..color = color.withOpacity(0.5)
      ..strokeWidth = 14 * scale
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final glowPaint = Paint()
      ..color = color.withOpacity(0.2)
      ..strokeWidth = 22 * scale
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    for (final side in [-1, 1]) {
      final hip = Offset(cx + side * 28 * scale, cy + 95 * scale);
      final knee = Offset(cx + side * 35 * scale, cy + 145 * scale);
      final foot = Offset(cx + side * 30 * scale, cy + 190 * scale);

      final path = Path()
        ..moveTo(hip.dx, hip.dy)
        ..quadraticBezierTo(knee.dx, knee.dy, foot.dx, foot.dy);

      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, paint);
    }
  }

  void _drawHead(Canvas canvas, double cx, double cy, double scale,
      Color color) {
    final headY = cy - 80 * scale;

    final headGlow = Paint()
      ..color = color.withOpacity(0.15 + glowPulse * 0.1)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 20 * scale);
    canvas.drawCircle(Offset(cx, headY), 38 * scale, headGlow);

    final headPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withOpacity(0.3),
          AppColors.surface.withOpacity(0.7),
        ],
      ).createShader(Rect.fromCircle(
          center: Offset(cx, headY), radius: 35 * scale));
    canvas.drawCircle(Offset(cx, headY), 35 * scale, headPaint);

    final headOutline = Paint()
      ..color = color.withOpacity(0.8)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset(cx, headY), 35 * scale, headOutline);

    _drawEyes(canvas, cx, headY, scale, color);
    _drawNeck(canvas, cx, cy, headY, scale, color);
  }

  void _drawEyes(Canvas canvas, double cx, double headY, double scale,
      Color color) {
    for (final side in [-1, 1]) {
      final ex = cx + side * 11 * scale;
      final ey = headY - 4 * scale;

      canvas.drawCircle(
          Offset(ex, ey),
          6 * scale,
          Paint()
            ..color = AppColors.background
            ..style = PaintingStyle.fill);

      canvas.drawCircle(
          Offset(ex, ey),
          4 * scale,
          Paint()
            ..color = color.withOpacity(0.9)
            ..maskFilter =
                MaskFilter.blur(BlurStyle.normal, 3 * scale));

      canvas.drawCircle(
          Offset(ex, ey),
          2 * scale,
          Paint()
            ..color = Colors.white.withOpacity(0.9));
    }
  }

  void _drawNeck(Canvas canvas, double cx, double cy, double headY,
      double scale, Color color) {
    final paint = Paint()
      ..color = color.withOpacity(0.4)
      ..strokeWidth = 16 * scale
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
        Offset(cx, headY + 35 * scale),
        Offset(cx, cy - 65 * scale),
        paint);
  }

  void _drawNeuralNet(Canvas canvas, double cx, double cy, double scale,
      Color color) {
    final paint = Paint()
      ..color = color.withOpacity(0.25)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    final nodePaint = Paint()
      ..color = color.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    final nodes = [
      Offset(cx, cy - 20 * scale),
      Offset(cx - 20 * scale, cy + 10 * scale),
      Offset(cx + 20 * scale, cy + 10 * scale),
      Offset(cx, cy + 40 * scale),
      Offset(cx - 15 * scale, cy + 60 * scale),
      Offset(cx + 15 * scale, cy + 60 * scale),
    ];

    for (int i = 0; i < nodes.length; i++) {
      for (int j = i + 1; j < nodes.length; j++) {
        canvas.drawLine(nodes[i], nodes[j], paint);
      }
    }
    for (final n in nodes) {
      canvas.drawCircle(n, 2.5 * scale, nodePaint);
    }
  }

  void _drawCircuits(Canvas canvas, double cx, double cy, double scale) {
    final paint = Paint()
      ..color = AppColors.cyan.withOpacity(0.12)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    final lines = [
      [Offset(cx - 40 * scale, cy - 30 * scale), Offset(cx - 70 * scale, cy - 30 * scale)],
      [Offset(cx - 70 * scale, cy - 30 * scale), Offset(cx - 70 * scale, cy + 10 * scale)],
      [Offset(cx + 40 * scale, cy - 30 * scale), Offset(cx + 70 * scale, cy - 30 * scale)],
      [Offset(cx + 70 * scale, cy - 30 * scale), Offset(cx + 70 * scale, cy + 10 * scale)],
    ];

    for (final l in lines) {
      canvas.drawLine(l[0], l[1], paint);
      canvas.drawCircle(l[1], 2 * scale, paint..style = PaintingStyle.fill);
      paint.style = PaintingStyle.stroke;
    }
  }

  void _drawLanguageBadges(Canvas canvas, Size size, double cx, double cy,
      double scale) {
    final langs = profile.languageStats.take(4).toList();
    final angles = [
      -pi / 4, pi / 4, -3 * pi / 4, 3 * pi / 4
    ];
    final radius = 130 * scale;

    for (int i = 0; i < langs.length && i < angles.length; i++) {
      final angle = angles[i];
      final bx = cx + radius * cos(angle);
      final by = cy + radius * sin(angle);
      final color = AppColors.forLanguage(langs[i].name);

      final bgPaint = Paint()
        ..color = color.withOpacity(0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(bx, by), width: 70, height: 24),
              const Radius.circular(12)),
          bgPaint);

      final borderPaint = Paint()
        ..color = color.withOpacity(0.6)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(bx, by), width: 70, height: 24),
              const Radius.circular(12)),
          borderPaint);

      final pct = (langs[i].percentage * 100).round();
      final tp = TextPainter(
        text: TextSpan(
          text: '${langs[i].name} $pct%',
          style: TextStyle(
            color: color,
            fontSize: 9,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
          canvas, Offset(bx - tp.width / 2, by - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(OrganismPainter old) =>
      old.breatheScale != breatheScale || old.glowPulse != glowPulse;
}
