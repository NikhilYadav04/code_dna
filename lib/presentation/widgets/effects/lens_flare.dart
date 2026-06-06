import 'dart:math';
import 'package:flutter/material.dart';

class LensFlare extends StatefulWidget {
  final Offset position;
  final Color color;
  final double size;

  const LensFlare({
    super.key,
    required this.position,
    required this.color,
    this.size = 200,
  });

  @override
  State<LensFlare> createState() => _LensFlareState();
}

class _LensFlareState extends State<LensFlare>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => CustomPaint(
          painter: _LensFlarePainter(
            position: widget.position,
            color: widget.color,
            flareSize: widget.size,
            rotation: _ctrl.value * 2 * pi,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _LensFlarePainter extends CustomPainter {
  final Offset position;
  final Color color;
  final double flareSize;
  final double rotation;

  _LensFlarePainter({
    required this.position,
    required this.color,
    required this.flareSize,
    required this.rotation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(position.dx, position.dy);

    final core = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, flareSize * 0.15);
    canvas.drawCircle(Offset.zero, flareSize * 0.15, core);

    final glow = Paint()
      ..color = color.withValues(alpha: 0.2)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, flareSize * 0.4);
    canvas.drawCircle(Offset.zero, flareSize * 0.5, glow);

    canvas.rotate(rotation);
    final rayPaint = Paint()
      ..color = color.withValues(alpha: 0.25)
      ..strokeWidth = 1.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    for (int i = 0; i < 6; i++) {
      final angle = i * pi / 3;
      final x1 = cos(angle) * flareSize * 0.05;
      final y1 = sin(angle) * flareSize * 0.05;
      final x2 = cos(angle) * flareSize * 0.8;
      final y2 = sin(angle) * flareSize * 0.8;
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), rayPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_LensFlarePainter old) => old.rotation != rotation;
}
