import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class HeartbeatPainter extends CustomPainter {
  final double progress;
  final double bpm;

  HeartbeatPainter({required this.progress, required this.bpm});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cy = h / 2;

    final bgPaint = Paint()
      ..color = AppColors.heartbeat.withOpacity(0.05)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    final linePaint = Paint()
      ..color = AppColors.heartbeat.withOpacity(0.8)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = AppColors.heartbeat.withOpacity(0.3)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final path = _buildEcgPath(size, progress, bpm);
    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, linePaint);

    final dotX = w * progress;
    canvas.drawCircle(
        Offset(dotX, cy),
        4,
        Paint()
          ..color = AppColors.heartbeat
          ..maskFilter =
              const MaskFilter.blur(BlurStyle.normal, 6));
  }

  Path _buildEcgPath(Size size, double progress, double bpm) {
    final path = Path();
    final w = size.width;
    final h = size.height;
    final cy = h / 2;
    final amplitude = h * 0.38;
    final cycles = max(1, (bpm / 40).round());

    path.moveTo(0, cy);

    final steps = 300;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = t * w;
      final y = _ecgY(t * cycles % 1, cy, amplitude);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      if (t > progress) break;
    }

    return path;
  }

  double _ecgY(double t, double cy, double amplitude) {
    if (t < 0.1) return cy;
    if (t < 0.15) return cy - amplitude * 0.15 * sin((t - 0.1) / 0.05 * pi);
    if (t < 0.2) return cy + amplitude * 0.1 * sin((t - 0.15) / 0.05 * pi);
    if (t < 0.25) return cy;
    if (t < 0.28) return cy - amplitude * (t - 0.25) / 0.03;
    if (t < 0.32) return cy - amplitude + amplitude * (t - 0.28) / 0.04 * 2;
    if (t < 0.36) return cy + amplitude * 0.4 * (1 - (t - 0.32) / 0.04);
    if (t < 0.5) return cy - amplitude * 0.08 * sin((t - 0.36) / 0.14 * pi);
    return cy;
  }

  @override
  bool shouldRepaint(HeartbeatPainter old) => old.progress != progress;
}
