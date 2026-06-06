import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class GradientBorderField extends StatefulWidget {
  final Widget child;
  final double borderWidth;
  final double borderRadius;
  final bool active;

  const GradientBorderField({
    super.key,
    required this.child,
    this.borderWidth = 1.5,
    this.borderRadius = 4,
    this.active = true,
  });

  @override
  State<GradientBorderField> createState() => _GradientBorderFieldState();
}

class _GradientBorderFieldState extends State<GradientBorderField>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) => CustomPaint(
        painter: _BorderPainter(
          angle: _ctrl.value * 2 * pi,
          width: widget.borderWidth,
          radius: widget.borderRadius,
          active: widget.active,
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}

class _BorderPainter extends CustomPainter {
  final double angle;
  final double width;
  final double radius;
  final bool active;

  _BorderPainter({
    required this.angle,
    required this.width,
    required this.radius,
    required this.active,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );

    final colors = active
        ? [
            AppColors.cyan,
            AppColors.purple,
            AppColors.green,
            AppColors.cyan,
          ]
        : [
            AppColors.cyan.withValues(alpha: 0.3),
            AppColors.purple.withValues(alpha: 0.3),
            AppColors.cyan.withValues(alpha: 0.3),
          ];

    final paint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * pi,
        transform: GradientRotation(angle),
        colors: colors,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    canvas.drawRRect(rect, paint);

    if (active) {
      final glow = Paint()
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: 2 * pi,
          transform: GradientRotation(angle),
          colors: colors
              .map((c) => c.withValues(alpha: 0.4))
              .toList(),
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * 3
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawRRect(rect, glow);
    }
  }

  @override
  bool shouldRepaint(_BorderPainter old) => old.angle != angle;
}
