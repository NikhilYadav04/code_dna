import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ScanLine extends StatefulWidget {
  final Color color;
  final Duration duration;
  final double height;

  const ScanLine({
    super.key,
    this.color = AppColors.cyan,
    this.duration = const Duration(seconds: 4),
    this.height = 120,
  });

  @override
  State<ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<ScanLine>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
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
          painter: _ScanPainter(
              progress: _ctrl.value,
              color: widget.color,
              bandHeight: widget.height),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _ScanPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double bandHeight;

  _ScanPainter({
    required this.progress,
    required this.color,
    required this.bandHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * progress;

    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          color.withValues(alpha: 0.08),
          color.withValues(alpha: 0.18),
          color.withValues(alpha: 0.08),
          Colors.transparent,
        ],
        stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
      ).createShader(
          Rect.fromLTWH(0, y - bandHeight / 2, size.width, bandHeight));

    canvas.drawRect(
      Rect.fromLTWH(0, y - bandHeight / 2, size.width, bandHeight),
      gradientPaint,
    );

    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = 1.2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);

    final sharp = Paint()
      ..color = color.withValues(alpha: 0.9)
      ..strokeWidth = 0.6;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), sharp);
  }

  @override
  bool shouldRepaint(_ScanPainter old) => old.progress != progress;
}
