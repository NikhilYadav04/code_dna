import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class CodeOrbiter extends StatefulWidget {
  final List<String> snippets;
  final Offset center;
  final double radius;

  const CodeOrbiter({
    super.key,
    required this.snippets,
    required this.center,
    this.radius = 220,
  });

  @override
  State<CodeOrbiter> createState() => _CodeOrbiterState();
}

class _CodeOrbiterState extends State<CodeOrbiter>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.snippets.isEmpty) return const SizedBox();

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Stack(
          children: List.generate(widget.snippets.length, (i) {
            final t = _ctrl.value;
            final baseAngle = 2 * pi * i / widget.snippets.length;
            final angle = baseAngle + t * 2 * pi;
            final rX = widget.radius * (0.9 + sin(t * 2 * pi + i) * 0.1);
            final rY = widget.radius * 0.55;
            final x = widget.center.dx + rX * cos(angle);
            final y = widget.center.dy + rY * sin(angle);

            final scale = 0.7 + 0.3 * ((sin(angle) + 1) / 2);
            final opacity =
                (0.3 + 0.7 * ((sin(angle) + 1) / 2)).clamp(0.2, 1.0);

            return Positioned(
              left: x - 60,
              top: y - 10,
              child: Transform.scale(
                scale: scale,
                child: Opacity(
                  opacity: opacity,
                  child: _buildSnippet(widget.snippets[i]),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildSnippet(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.7),
        border:
            Border.all(color: AppColors.cyan.withValues(alpha: 0.3), width: 0.5),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.cyan.withValues(alpha: 0.8),
          fontSize: 9,
          fontFamily: 'monospace',
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
