import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class _Particle {
  double x, y, vx, vy, radius, opacity, depth;
  Color color;

  _Particle(Random rng, Size size)
      : x = rng.nextDouble() * size.width,
        y = rng.nextDouble() * size.height,
        depth = rng.nextDouble(),
        vx = (rng.nextDouble() - 0.5) * 0.6,
        vy = (rng.nextDouble() - 0.5) * 0.6,
        radius = rng.nextDouble() * 2.5 + 0.3,
        opacity = rng.nextDouble() * 0.6 + 0.1,
        color = _pickColor(rng);

  static Color _pickColor(Random rng) {
    final roll = rng.nextDouble();
    if (roll < 0.6) return AppColors.cyan;
    if (roll < 0.85) return AppColors.purple;
    return AppColors.green;
  }

  void update(Size size, Offset mouse) {
    final parallaxX = (mouse.dx - size.width / 2) * 0.02 * depth;
    final parallaxY = (mouse.dy - size.height / 2) * 0.02 * depth;

    x += vx + parallaxX * 0.1;
    y += vy + parallaxY * 0.1;

    if (x < 0) x = size.width;
    if (x > size.width) x = 0;
    if (y < 0) y = size.height;
    if (y > size.height) y = 0;
  }
}

class ParticleField extends StatefulWidget {
  final int count;
  final bool interactive;

  const ParticleField({
    super.key,
    this.count = 100,
    this.interactive = true,
  });

  @override
  State<ParticleField> createState() => _ParticleFieldState();
}

class _ParticleFieldState extends State<ParticleField>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final _rng = Random();
  List<_Particle> _particles = [];
  Offset _mouse = Offset.zero;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )..repeat();
    _ctrl.addListener(_tick);
  }

  void _tick() {
    if (!mounted) return;
    final size = context.size ?? const Size(400, 800);
    for (final p in _particles) {
      p.update(size, _mouse);
    }
    setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_particles.isEmpty) {
      final size = MediaQuery.of(context).size;
      _particles =
          List.generate(widget.count, (_) => _Particle(_rng, size));
      _mouse = Offset(size.width / 2, size.height / 2);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: widget.interactive
          ? (e) => _mouse = e.localPosition
          : null,
      child: GestureDetector(
        onPanUpdate: widget.interactive
            ? (d) => _mouse = d.localPosition
            : null,
        child: CustomPaint(
          painter: _ParticlePainter(_particles),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  _ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    final near = <_Particle>[];
    final far = <_Particle>[];
    for (final p in particles) {
      (p.depth > 0.5 ? near : far).add(p);
    }

    for (final p in far) {
      final paint = Paint()
        ..color = p.color.withValues(alpha: p.opacity * 0.4);
      canvas.drawCircle(Offset(p.x, p.y), p.radius * 0.6, paint);
    }

    _drawConnections(canvas, near);

    for (final p in near) {
      final glow = Paint()
        ..color = p.color.withValues(alpha: p.opacity * 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(Offset(p.x, p.y), p.radius * 1.5, glow);

      final paint = Paint()..color = p.color.withValues(alpha: p.opacity);
      canvas.drawCircle(Offset(p.x, p.y), p.radius, paint);
    }
  }

  void _drawConnections(Canvas canvas, List<_Particle> points) {
    const maxDist = 90.0;
    final paint = Paint()..strokeWidth = 0.5;
    for (int i = 0; i < points.length; i++) {
      for (int j = i + 1; j < points.length; j++) {
        final a = points[i];
        final b = points[j];
        final dx = a.x - b.x;
        final dy = a.y - b.y;
        final d = sqrt(dx * dx + dy * dy);
        if (d < maxDist) {
          final t = 1 - d / maxDist;
          paint.color = AppColors.cyan.withValues(alpha: t * 0.15);
          canvas.drawLine(Offset(a.x, a.y), Offset(b.x, b.y), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}
