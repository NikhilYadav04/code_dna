import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class CrtScanlines extends StatefulWidget {
  final double opacity;
  final double lineSpacing;
  final bool animated;

  const CrtScanlines({
    super.key,
    this.opacity = 0.04,
    this.lineSpacing = 3.0,
    this.animated = true,
  });

  @override
  State<CrtScanlines> createState() => _CrtScanlinesState();
}

class _CrtScanlinesState extends State<CrtScanlines>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
    if (widget.animated) _ctrl.repeat();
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
          painter: _CrtPainter(
            opacity: widget.opacity,
            spacing: widget.lineSpacing,
            shift: _ctrl.value,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _CrtPainter extends CustomPainter {
  final double opacity;
  final double spacing;
  final double shift;

  _CrtPainter({
    required this.opacity,
    required this.spacing,
    required this.shift,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: opacity)
      ..strokeWidth = 1;

    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    final bandPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          AppColors.cyan.withValues(alpha: 0.03),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(
          0, shift * size.height - 80, size.width, 160));
    canvas.drawRect(
      Rect.fromLTWH(0, shift * size.height - 80, size.width, 160),
      bandPaint,
    );

    final vignette = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 1.2,
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: 0.6),
        ],
        stops: const [0.6, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      vignette,
    );
  }

  @override
  bool shouldRepaint(_CrtPainter old) => old.shift != shift;
}
