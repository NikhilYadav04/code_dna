import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/dna_profile.dart';

class CellularPainter extends CustomPainter {
  final DnaProfile profile;
  final double rotation;
  final double pulse;

  CellularPainter({
    required this.profile,
    required this.rotation,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    _drawBackgroundField(canvas, size);
    _drawMacroHelix(canvas, cx, cy, size);
    _drawNucleotideLabels(canvas, cx, cy, size);
    _drawMicroDetails(canvas, size);
    _drawCenterReticle(canvas, cx, cy);
  }

  void _drawBackgroundField(Canvas canvas, Size size) {
    final rng = Random(7);
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 60; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final r = rng.nextDouble() * 1.2 + 0.3;
      final t = (sin((i * 0.4) + pulse * 2 * pi) + 1) / 2;
      paint.color = AppColors.cyan.withValues(alpha: 0.05 + t * 0.1);
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  void _drawMacroHelix(
      Canvas canvas, double cx, double cy, Size size) {
    final h = size.height * 0.8;
    final w = size.width * 0.4;
    final startY = cy - h / 2;

    final dominantColor = AppColors.forLanguage(profile.dominantLanguage);
    final secondaryColor = profile.languageStats.length > 1
        ? AppColors.forLanguage(profile.languageStats[1].name)
        : AppColors.purple;

    const steps = 60;
    final stepSize = h / steps;

    final strand1 = <Offset>[];
    final strand2 = <Offset>[];

    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final angle = t * 6 * pi + rotation;
      final x1 = cx + (w / 2) * cos(angle);
      final x2 = cx + (w / 2) * cos(angle + pi);
      final y = startY + i * stepSize;
      strand1.add(Offset(x1, y));
      strand2.add(Offset(x2, y));
    }

    _drawHelixStrand(canvas, strand1, dominantColor);
    _drawHelixStrand(canvas, strand2, secondaryColor);

    // Rungs (base pairs)
    for (int i = 0; i <= steps; i += 2) {
      final p1 = strand1[i];
      final p2 = strand2[i];
      final dist = (p1.dx - p2.dx).abs();
      final maxDist = w;
      final brightness = (dist / maxDist).clamp(0.2, 1.0);

      final rungPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            dominantColor.withValues(alpha: brightness * 0.8),
            secondaryColor.withValues(alpha: brightness * 0.8),
          ],
        ).createShader(Rect.fromPoints(p1, p2))
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(p1, p2, rungPaint);

      // Nucleotide spheres
      _drawNucleotide(canvas, p1, dominantColor, 6);
      _drawNucleotide(canvas, p2, secondaryColor, 6);
    }
  }

  void _drawHelixStrand(Canvas canvas, List<Offset> points, Color color) {
    if (points.length < 2) return;

    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    final glow = Paint()
      ..color = color.withValues(alpha: 0.4)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawPath(path, glow);

    final stroke = Paint()
      ..color = color.withValues(alpha: 0.95)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, stroke);
  }

  void _drawNucleotide(
      Canvas canvas, Offset center, Color color, double radius) {
    final glow = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(center, radius * 1.4, glow);

    final fill = Paint()
      ..shader = RadialGradient(
        colors: [Colors.white.withValues(alpha: 0.8), color],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, fill);

    final stroke = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, stroke);
  }

  void _drawNucleotideLabels(
      Canvas canvas, double cx, double cy, Size size) {
    final langs = profile.languageStats.take(4).toList();
    final positions = [
      Offset(cx - size.width * 0.35, cy - size.height * 0.25),
      Offset(cx + size.width * 0.25, cy - size.height * 0.1),
      Offset(cx - size.width * 0.35, cy + size.height * 0.05),
      Offset(cx + size.width * 0.25, cy + size.height * 0.2),
    ];

    for (int i = 0; i < langs.length && i < positions.length; i++) {
      final pos = positions[i];
      final color = AppColors.forLanguage(langs[i].name);

      final boxPaint = Paint()
        ..color = AppColors.background.withValues(alpha: 0.85);
      final boxBorder = Paint()
        ..color = color.withValues(alpha: 0.6)
        ..strokeWidth = 0.8
        ..style = PaintingStyle.stroke;

      final tp = TextPainter(
        text: TextSpan(
          text: '${_codonFor(i)}\n${langs[i].name.toUpperCase()}\n${(langs[i].percentage * 100).toStringAsFixed(1)}%',
          style: TextStyle(
            color: color,
            fontSize: 8,
            letterSpacing: 1.5,
            fontFamily: 'monospace',
            height: 1.4,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final boxRect = Rect.fromCenter(
        center: pos,
        width: tp.width + 16,
        height: tp.height + 12,
      );
      canvas.drawRect(boxRect, boxPaint);
      canvas.drawRect(boxRect, boxBorder);
      tp.paint(canvas,
          Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));

      // Connection line to helix
      final linePaint = Paint()
        ..color = color.withValues(alpha: 0.3)
        ..strokeWidth = 0.6;
      final endX = pos.dx > cx ? boxRect.left : boxRect.right;
      canvas.drawLine(
          Offset(endX, pos.dy), Offset(cx, pos.dy), linePaint);
    }
  }

  String _codonFor(int i) {
    const codons = ['ATG · CGA', 'TAC · GCT', 'GCG · ATA', 'CAT · TGA'];
    return codons[i % codons.length];
  }

  void _drawMicroDetails(Canvas canvas, Size size) {
    // Corner reticles
    final reticlePaint = Paint()
      ..color = AppColors.cyan.withValues(alpha: 0.3)
      ..strokeWidth = 1;

    const margin = 30.0;
    const armLen = 20.0;

    // top-left
    canvas.drawLine(Offset(margin, margin),
        Offset(margin + armLen, margin), reticlePaint);
    canvas.drawLine(Offset(margin, margin),
        Offset(margin, margin + armLen), reticlePaint);
    // top-right
    canvas.drawLine(Offset(size.width - margin, margin),
        Offset(size.width - margin - armLen, margin), reticlePaint);
    canvas.drawLine(Offset(size.width - margin, margin),
        Offset(size.width - margin, margin + armLen), reticlePaint);
    // bottom-left
    canvas.drawLine(Offset(margin, size.height - margin),
        Offset(margin + armLen, size.height - margin), reticlePaint);
    canvas.drawLine(Offset(margin, size.height - margin),
        Offset(margin, size.height - margin - armLen), reticlePaint);
    // bottom-right
    canvas.drawLine(Offset(size.width - margin, size.height - margin),
        Offset(size.width - margin - armLen, size.height - margin),
        reticlePaint);
    canvas.drawLine(Offset(size.width - margin, size.height - margin),
        Offset(size.width - margin, size.height - margin - armLen),
        reticlePaint);

    // Info text top-left
    final tp = TextPainter(
      text: TextSpan(
        text: 'MAGNIFICATION ×4096\nSAMPLE: ${profile.user.login.toUpperCase()}\nSEQUENCE: COMPLETE',
        style: TextStyle(
          color: AppColors.cyan.withValues(alpha: 0.5),
          fontSize: 8,
          letterSpacing: 1.5,
          fontFamily: 'monospace',
          height: 1.6,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, const Offset(60, 40));
  }

  void _drawCenterReticle(Canvas canvas, double cx, double cy) {
    final paint = Paint()
      ..color = AppColors.cyan.withValues(alpha: 0.4)
      ..strokeWidth = 0.8;

    canvas.drawCircle(Offset(cx, cy), 6, paint);
    canvas.drawLine(Offset(cx - 12, cy), Offset(cx - 4, cy), paint);
    canvas.drawLine(Offset(cx + 4, cy), Offset(cx + 12, cy), paint);
    canvas.drawLine(Offset(cx, cy - 12), Offset(cx, cy - 4), paint);
    canvas.drawLine(Offset(cx, cy + 4), Offset(cx, cy + 12), paint);
  }

  @override
  bool shouldRepaint(CellularPainter old) =>
      old.rotation != rotation || old.pulse != pulse;
}
