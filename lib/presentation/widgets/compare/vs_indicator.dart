import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class VsIndicator extends StatefulWidget {
  final double size;
  const VsIndicator({super.key, this.size = 80});

  @override
  State<VsIndicator> createState() => _VsIndicatorState();
}

class _VsIndicatorState extends State<VsIndicator>
    with TickerProviderStateMixin {
  late AnimationController _glitchCtrl;
  late AnimationController _pulseCtrl;
  final _rng = Random();
  Offset _shift = Offset.zero;

  @override
  void initState() {
    super.initState();
    _glitchCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    )..addStatusListener(_handleGlitch);
    _scheduleGlitch();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  void _handleGlitch(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      setState(() => _shift = Offset.zero);
      _scheduleGlitch();
    }
  }

  void _scheduleGlitch() {
    Future.delayed(Duration(milliseconds: 800 + _rng.nextInt(2200)), () {
      if (!mounted) return;
      setState(() {
        _shift = Offset(
          (_rng.nextDouble() - 0.5) * 6,
          (_rng.nextDouble() - 0.5) * 4,
        );
      });
      _glitchCtrl.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _glitchCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseCtrl,
      builder: (_, __) => SizedBox(
        width: widget.size + 30,
        height: widget.size + 30,
        child: Stack(
          alignment: Alignment.center,
          children: [
            _buildRotatingRing(),
            _buildBackdropGlow(),
            _buildVsText(),
          ],
        ),
      ),
    );
  }

  Widget _buildRotatingRing() {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: CustomPaint(
        painter: _RingPainter(
          progress: _pulseCtrl.value,
        ),
      ),
    );
  }

  Widget _buildBackdropGlow() {
    return Container(
      width: widget.size * 0.7,
      height: widget.size * 0.7,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.pink.withValues(alpha: 0.4 + _pulseCtrl.value * 0.3),
            AppColors.pink.withValues(alpha: 0.0),
          ],
        ),
      ),
    );
  }

  Widget _buildVsText() {
    return Stack(
      children: [
        // Red glitch ghost
        Transform.translate(
          offset: -_shift,
          child: Text(
            'VS',
            style: TextStyle(
              color: AppColors.pink.withValues(alpha: 0.6),
              fontSize: widget.size * 0.45,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
            ),
          ),
        ),
        // Cyan glitch ghost
        Transform.translate(
          offset: _shift,
          child: Text(
            'VS',
            style: TextStyle(
              color: AppColors.cyan.withValues(alpha: 0.6),
              fontSize: widget.size * 0.45,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
            ),
          ),
        ),
        // Main
        Text(
          'VS',
          style: TextStyle(
            color: Colors.white,
            fontSize: widget.size * 0.45,
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
            shadows: [
              Shadow(
                color: AppColors.pink.withValues(alpha: 0.8),
                blurRadius: 12,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final ringPaint = Paint()
      ..color = AppColors.pink.withValues(alpha: 0.3)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, ringPaint);

    // Rotating arc segments
    for (int i = 0; i < 6; i++) {
      final start = (i * pi / 3) + progress * 2 * pi;
      final segPaint = Paint()
        ..color = (i % 2 == 0 ? AppColors.cyan : AppColors.pink)
            .withValues(alpha: 0.7)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        pi / 8,
        false,
        segPaint,
      );
    }

    // Inner ring
    final inner = Paint()
      ..color = AppColors.cyan.withValues(alpha: 0.2)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius * 0.75, inner);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
