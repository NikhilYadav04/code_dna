import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class DnaStrand extends StatefulWidget {
  final Color color;
  final double size;
  final double speed;
  const DnaStrand({
    super.key,
    required this.color,
    this.size = 200,
    this.speed = 1.0,
  });

  @override
  State<DnaStrand> createState() => _DnaStrandState();
}

class _DnaStrandState extends State<DnaStrand>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (3000 / widget.speed).round()),
    )..repeat();
    _anim = Tween(begin: 0.0, end: 2 * pi).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => CustomPaint(
        size: Size(widget.size * 0.4, widget.size),
        painter: _DnaPainter(_anim.value, widget.color),
      ),
    );
  }
}

class _DnaPainter extends CustomPainter {
  final double phase;
  final Color color;
  _DnaPainter(this.phase, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final steps = 30;

    final paint1 = Paint()
      ..color = color.withOpacity(0.9)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paint2 = Paint()
      ..color = AppColors.cyan.withOpacity(0.6)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final connectorPaint = Paint()
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final path1 = Path();
    final path2 = Path();

    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final angle = t * 2 * pi + phase;
      final x1 = w / 2 + (w / 2 - 4) * cos(angle);
      final x2 = w / 2 + (w / 2 - 4) * cos(angle + pi);
      final y = t * h;

      if (i == 0) {
        path1.moveTo(x1, y);
        path2.moveTo(x2, y);
      } else {
        path1.lineTo(x1, y);
        path2.lineTo(x2, y);
      }

      if (i % 4 == 0) {
        final brightness = (cos(angle) + 1) / 2;
        connectorPaint.color =
            Color.lerp(color.withOpacity(0.2), AppColors.cyan.withOpacity(0.8),
                brightness)!;
        canvas.drawLine(Offset(x1, y), Offset(x2, y), connectorPaint);
        canvas.drawCircle(Offset(x1, y), 2.5,
            Paint()..color = color.withOpacity(0.9));
        canvas.drawCircle(Offset(x2, y), 2.5,
            Paint()..color = AppColors.cyan.withOpacity(0.7));
      }
    }

    canvas.drawPath(path1, paint1);
    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(_DnaPainter old) => old.phase != phase;
}
