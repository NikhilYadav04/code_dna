import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/dna_profile.dart';

class NeuralNode {
  final Offset position;
  final double radius;
  final int group;

  NeuralNode(this.position, this.radius, this.group);
}

class NeuralPainter extends CustomPainter {
  final DnaProfile profile;
  final double firePulse;
  final double rotation;

  NeuralPainter({
    required this.profile,
    required this.firePulse,
    required this.rotation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 - 20;

    _drawBrainOutline(canvas, cx, cy);
    final nodes = _buildNodes(cx, cy);
    _drawSynapses(canvas, nodes);
    _drawNodes(canvas, nodes);
    _drawFloatingThoughts(canvas, cx, cy, size);
    _drawBrainStem(canvas, cx, cy);
  }

  void _drawBrainOutline(Canvas canvas, double cx, double cy) {
    final color = AppColors.forLanguage(profile.dominantLanguage);

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.15 + firePulse * 0.1)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: 320, height: 280),
        glowPaint);

    final outerPaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final brainPath = _brainPath(cx, cy);
    canvas.drawPath(brainPath, outerPaint);

    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.04)
      ..style = PaintingStyle.fill;
    canvas.drawPath(brainPath, fillPaint);

    // Central divider (hemispheres)
    final dividerPaint = Paint()
      ..color = color.withValues(alpha: 0.25)
      ..strokeWidth = 0.8;
    canvas.drawLine(
        Offset(cx, cy - 120), Offset(cx, cy + 100), dividerPaint);

    // Convolutions (surface folds)
    _drawConvolutions(canvas, cx, cy, color);
  }

  Path _brainPath(double cx, double cy) {
    final path = Path();
    path.moveTo(cx - 150, cy);
    path.cubicTo(cx - 170, cy - 100, cx - 80, cy - 140, cx, cy - 120);
    path.cubicTo(cx + 80, cy - 140, cx + 170, cy - 100, cx + 150, cy);
    path.cubicTo(cx + 140, cy + 90, cx + 60, cy + 130, cx, cy + 110);
    path.cubicTo(cx - 60, cy + 130, cx - 140, cy + 90, cx - 150, cy);
    path.close();
    return path;
  }

  void _drawConvolutions(
      Canvas canvas, double cx, double cy, Color color) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..strokeWidth = 0.7
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 8; i++) {
      final side = i < 4 ? -1 : 1;
      final idx = i % 4;
      final startY = cy - 80 + idx * 40.0;
      final path = Path()
        ..moveTo(cx + side * 20, startY)
        ..quadraticBezierTo(cx + side * 80, startY - 10,
            cx + side * 130, startY + 5)
        ..quadraticBezierTo(cx + side * 100, startY + 20,
            cx + side * 30, startY + 15);
      canvas.drawPath(path, paint);
    }
  }

  List<NeuralNode> _buildNodes(double cx, double cy) {
    final nodes = <NeuralNode>[];
    final rng = Random(42);

    // Central cluster
    for (int i = 0; i < 6; i++) {
      final angle = i * pi / 3 + rotation * 0.3;
      nodes.add(NeuralNode(
        Offset(cx + 30 * cos(angle), cy + 25 * sin(angle)),
        2.5,
        0,
      ));
    }

    // Outer cluster
    for (int i = 0; i < 14; i++) {
      final angle = i * 2 * pi / 14 + rotation * 0.15;
      final r = 80 + rng.nextDouble() * 35;
      nodes.add(NeuralNode(
        Offset(cx + r * cos(angle), cy + r * sin(angle) * 0.75),
        1.8 + rng.nextDouble() * 1.5,
        1,
      ));
    }

    // Far cluster
    for (int i = 0; i < 20; i++) {
      final angle = i * 2 * pi / 20 + rotation * 0.08;
      final r = 130 + rng.nextDouble() * 10;
      nodes.add(NeuralNode(
        Offset(cx + r * cos(angle), cy + r * sin(angle) * 0.75),
        1.2 + rng.nextDouble(),
        2,
      ));
    }

    return nodes;
  }

  void _drawSynapses(Canvas canvas, List<NeuralNode> nodes) {
    const maxDist = 100.0;
    for (int i = 0; i < nodes.length; i++) {
      for (int j = i + 1; j < nodes.length; j++) {
        final a = nodes[i];
        final b = nodes[j];
        final dx = a.position.dx - b.position.dx;
        final dy = a.position.dy - b.position.dy;
        final d = sqrt(dx * dx + dy * dy);
        if (d < maxDist) {
          final t = 1 - d / maxDist;
          final firing =
              ((sin((i + j) * 0.3 + firePulse * 2 * pi) + 1) / 2).clamp(0, 1);
          final paint = Paint()
            ..color = AppColors.cyan
                .withValues(alpha: (t * 0.2 + firing * 0.4).clamp(0, 1))
            ..strokeWidth = 0.5;
          canvas.drawLine(a.position, b.position, paint);
        }
      }
    }
  }

  void _drawNodes(Canvas canvas, List<NeuralNode> nodes) {
    for (final n in nodes) {
      final color = n.group == 0
          ? AppColors.forLanguage(profile.dominantLanguage)
          : n.group == 1
              ? AppColors.purple
              : AppColors.cyan;

      final firing = (sin(n.position.dx * 0.05 + firePulse * 2 * pi) + 1) / 2;
      final glow = Paint()
        ..color = color.withValues(alpha: 0.2 + firing * 0.5)
        ..maskFilter = MaskFilter.blur(
            BlurStyle.normal, 3 + firing * 5);
      canvas.drawCircle(n.position, n.radius * (1 + firing * 0.6), glow);

      final core = Paint()
        ..color = color.withValues(alpha: 0.7 + firing * 0.3);
      canvas.drawCircle(n.position, n.radius, core);
    }
  }

  void _drawFloatingThoughts(Canvas canvas, double cx, double cy, Size size) {
    final repos = profile.topRepos.take(5).toList();
    for (int i = 0; i < repos.length; i++) {
      final t = (firePulse + i * 0.2) % 1.0;
      final angle = (i * 2 * pi / repos.length) + rotation;
      final r = 180 + t * 40;
      final pos = Offset(cx + r * cos(angle), cy + r * sin(angle) * 0.7);

      final opacity = sin(t * pi);
      if (opacity < 0) continue;

      final tp = TextPainter(
        text: TextSpan(
          text: '◈ ${repos[i].name}',
          style: TextStyle(
            color:
                AppColors.cyan.withValues(alpha: (opacity * 0.9).clamp(0, 1)),
            fontSize: 9,
            letterSpacing: 1,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos);
    }
  }

  void _drawBrainStem(Canvas canvas, double cx, double cy) {
    final color = AppColors.forLanguage(profile.dominantLanguage);
    final paint = Paint()
      ..color = color.withValues(alpha: 0.4)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(cx, cy + 110), Offset(cx, cy + 160), paint);

    // Signal dot
    final signalT = firePulse;
    final signalY = cy + 110 + signalT * 50;
    canvas.drawCircle(
        Offset(cx, signalY),
        3,
        Paint()
          ..color = AppColors.cyan
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
  }

  @override
  bool shouldRepaint(NeuralPainter old) =>
      old.firePulse != firePulse || old.rotation != rotation;
}
