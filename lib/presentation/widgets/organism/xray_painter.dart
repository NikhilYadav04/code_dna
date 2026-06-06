import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/dna_profile.dart';

class XRayPainter extends CustomPainter {
  final DnaProfile profile;
  final double scanProgress;
  final double pulse;

  XRayPainter({
    required this.profile,
    required this.scanProgress,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final scale = profile.bodySize;

    _drawGhostBody(canvas, cx, cy, scale);
    _drawSkull(canvas, cx, cy, scale);
    _drawSpine(canvas, cx, cy, scale);
    _drawRibcage(canvas, cx, cy, scale);
    _drawArmBones(canvas, cx, cy, scale);
    _drawLegBones(canvas, cx, cy, scale);
    _drawLanguageLabels(canvas, cx, cy, scale);
    _drawScanOverlay(canvas, size);
  }

  void _drawGhostBody(Canvas canvas, double cx, double cy, double scale) {
    final paint = Paint()
      ..color = AppColors.cyan.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.drawCircle(Offset(cx, cy - 80 * scale), 38 * scale, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx, cy + 30 * scale),
            width: 90 * scale,
            height: 140 * scale),
        Radius.circular(22 * scale),
      ),
      paint,
    );
  }

  void _drawSkull(Canvas canvas, double cx, double cy, double scale) {
    final color = AppColors.forLanguage(profile.dominantLanguage);
    final bonePaint = _bonePaint(color, 2);
    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final skullCenter = Offset(cx, cy - 80 * scale);
    canvas.drawCircle(skullCenter, 30 * scale, fillPaint);
    canvas.drawCircle(skullCenter, 30 * scale, bonePaint);

    // Eye sockets
    final socketPaint = Paint()
      ..color = AppColors.background
      ..style = PaintingStyle.fill;
    canvas.drawOval(
        Rect.fromCenter(
            center: skullCenter.translate(-10 * scale, -3 * scale),
            width: 10 * scale,
            height: 8 * scale),
        socketPaint);
    canvas.drawOval(
        Rect.fromCenter(
            center: skullCenter.translate(10 * scale, -3 * scale),
            width: 10 * scale,
            height: 8 * scale),
        socketPaint);

    // Nasal cavity
    canvas.drawPath(
      Path()
        ..moveTo(cx, skullCenter.dy + 3 * scale)
        ..lineTo(cx - 3 * scale, skullCenter.dy + 12 * scale)
        ..lineTo(cx + 3 * scale, skullCenter.dy + 12 * scale)
        ..close(),
      bonePaint,
    );

    // Jaw line
    canvas.drawLine(
      Offset(cx - 18 * scale, skullCenter.dy + 20 * scale),
      Offset(cx + 18 * scale, skullCenter.dy + 20 * scale),
      bonePaint,
    );
  }

  void _drawSpine(Canvas canvas, double cx, double cy, double scale) {
    final color =
        _getLangColor(1) ?? AppColors.forLanguage(profile.dominantLanguage);
    final paint = _bonePaint(color, 1.5);
    final segments = 10;
    final startY = cy - 50 * scale;
    final endY = cy + 95 * scale;
    final dy = (endY - startY) / segments;

    for (int i = 0; i < segments; i++) {
      final y = startY + dy * i;
      final vertRect = Rect.fromCenter(
        center: Offset(cx, y + dy / 2),
        width: 12 * scale,
        height: dy * 0.7,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(vertRect, const Radius.circular(2)),
        paint,
      );
    }
  }

  void _drawRibcage(Canvas canvas, double cx, double cy, double scale) {
    final languages = profile.languageStats;
    for (int i = 0; i < 5; i++) {
      final color = i < languages.length
          ? AppColors.forLanguage(languages[i].name)
          : AppColors.cyan;
      final paint = _bonePaint(color, 1.3);

      final y = cy - 40 * scale + i * 14 * scale;
      final w = 70 * scale + i * 3 * scale;

      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, y), width: w, height: 30 * scale),
        pi,
        pi,
        false,
        paint,
      );
    }
  }

  void _drawArmBones(Canvas canvas, double cx, double cy, double scale) {
    for (final side in [-1, 1]) {
      final color = _getLangColor(side == -1 ? 1 : 0) ??
          AppColors.forLanguage(profile.dominantLanguage);
      final paint = _bonePaint(color, 2);
      final jointPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

      final shoulder = Offset(cx + side * 42 * scale, cy - 30 * scale);
      final elbow = Offset(cx + side * 60 * scale, cy + 30 * scale);
      final wrist = Offset(cx + side * 55 * scale, cy + 85 * scale);

      canvas.drawLine(shoulder, elbow, paint);
      canvas.drawLine(elbow, wrist, paint);
      canvas.drawCircle(shoulder, 4 * scale, jointPaint);
      canvas.drawCircle(elbow, 3 * scale, jointPaint);
      canvas.drawCircle(wrist, 3 * scale, jointPaint);

      // finger bones
      for (int i = 0; i < 4; i++) {
        final fx = wrist.dx + side * (i * 3 - 4) * scale;
        final fy = wrist.dy + 12 * scale;
        canvas.drawLine(wrist, Offset(fx, fy), paint);
      }
    }
  }

  void _drawLegBones(Canvas canvas, double cx, double cy, double scale) {
    for (final side in [-1, 1]) {
      final color = _getLangColor(2) ?? AppColors.green;
      final paint = _bonePaint(color, 2.2);
      final jointPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

      final hip = Offset(cx + side * 20 * scale, cy + 95 * scale);
      final knee = Offset(cx + side * 28 * scale, cy + 150 * scale);
      final ankle = Offset(cx + side * 28 * scale, cy + 200 * scale);

      canvas.drawLine(hip, knee, paint);
      canvas.drawLine(knee, ankle, paint);
      canvas.drawCircle(hip, 5 * scale, jointPaint);
      canvas.drawCircle(knee, 4 * scale, jointPaint);
      canvas.drawCircle(ankle, 3 * scale, jointPaint);
    }

    // Pelvis
    final pelvisPaint = _bonePaint(
        _getLangColor(2) ?? AppColors.green, 1.5);
    canvas.drawArc(
      Rect.fromCenter(
          center: Offset(cx, cy + 100 * scale),
          width: 50 * scale,
          height: 20 * scale),
      0,
      pi,
      false,
      pelvisPaint,
    );
  }

  void _drawLanguageLabels(Canvas canvas, double cx, double cy, double scale) {
    final langs = profile.languageStats.take(4).toList();
    final positions = [
      (Offset(cx + 70 * scale, cy - 40 * scale), 'RIBS'),
      (Offset(cx - 70 * scale, cy - 40 * scale), 'RIBS'),
      (Offset(cx + 80 * scale, cy + 30 * scale), 'ARM'),
      (Offset(cx - 80 * scale, cy + 30 * scale), 'ARM'),
    ];

    for (int i = 0; i < langs.length && i < positions.length; i++) {
      final (pos, bone) = positions[i];
      final color = AppColors.forLanguage(langs[i].name);

      final linePaint = Paint()
        ..color = color.withValues(alpha: 0.4)
        ..strokeWidth = 0.8;
      canvas.drawLine(
          pos, pos.translate(pos.dx > cx ? -20 : 20, 0), linePaint);

      final tp = TextPainter(
        text: TextSpan(
          text: '${langs[i].name}\n$bone · ${(langs[i].percentage * 100).round()}%',
          style: TextStyle(
            color: color,
            fontSize: 8,
            letterSpacing: 1,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: pos.dx > cx ? TextAlign.left : TextAlign.right,
      )..layout(maxWidth: 80);
      tp.paint(canvas, pos.translate(pos.dx > cx ? 4 : -tp.width - 4, -6));
    }
  }

  void _drawScanOverlay(Canvas canvas, Size size) {
    final scanY = size.height * scanProgress;
    final bandPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          AppColors.cyan.withValues(alpha: 0.12),
          AppColors.cyan.withValues(alpha: 0.25),
          AppColors.cyan.withValues(alpha: 0.12),
          Colors.transparent,
        ],
        stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
      ).createShader(Rect.fromLTWH(0, scanY - 80, size.width, 160));
    canvas.drawRect(
        Rect.fromLTWH(0, scanY - 80, size.width, 160), bandPaint);

    final linePaint = Paint()
      ..color = AppColors.cyan.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, scanY), Offset(size.width, scanY), linePaint);
  }

  Color? _getLangColor(int index) {
    if (index < profile.languageStats.length) {
      return AppColors.forLanguage(profile.languageStats[index].name);
    }
    return null;
  }

  Paint _bonePaint(Color color, double width) {
    return Paint()
      ..color = color.withValues(alpha: 0.85)
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.8 + pulse * 0.5);
  }

  @override
  bool shouldRepaint(XRayPainter old) =>
      old.scanProgress != scanProgress || old.pulse != pulse;
}
