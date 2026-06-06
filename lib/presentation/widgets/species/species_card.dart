import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/species.dart';

class SpeciesCard extends StatefulWidget {
  final Species species;
  final String username;
  final double width;

  const SpeciesCard({
    super.key,
    required this.species,
    required this.username,
    this.width = 320,
  });

  @override
  State<SpeciesCard> createState() => _SpeciesCardState();
}

class _SpeciesCardState extends State<SpeciesCard>
    with TickerProviderStateMixin {
  late AnimationController _glowCtrl;
  late AnimationController _shimmerCtrl;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    _shimmerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.species.rarity.color;
    return AnimatedBuilder(
      animation: _glowCtrl,
      builder: (_, __) => Container(
        width: widget.width,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.18),
              AppColors.background,
              color.withValues(alpha: 0.1),
            ],
          ),
          border: Border.all(color: color, width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.35 + _glowCtrl.value * 0.25),
              blurRadius: 30,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Stack(
          children: [
            _buildShimmer(color),
            _buildBorderArt(color),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(color),
                  const SizedBox(height: 16),
                  _buildIcon(color),
                  const SizedBox(height: 16),
                  _buildIdentity(color),
                  const SizedBox(height: 14),
                  _buildLore(),
                  const SizedBox(height: 16),
                  _buildDivider(color),
                  const SizedBox(height: 14),
                  _buildTraits(color),
                  const SizedBox(height: 14),
                  _buildFooter(color),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmer(Color color) {
    return AnimatedBuilder(
      animation: _shimmerCtrl,
      builder: (_, __) => Positioned.fill(
        child: IgnorePointer(
          child: CustomPaint(
            painter: _ShimmerPainter(
              progress: _shimmerCtrl.value,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBorderArt(Color color) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size(widget.width, 1000),
        painter: _BorderArtPainter(color: color),
      ),
    );
  }

  Widget _buildHeader(Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            border: Border.all(color: color),
          ),
          child: Text(
            widget.species.shortName,
            style: TextStyle(
              color: color,
              fontSize: 9,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        ),
        _buildRarityBadge(color),
      ],
    );
  }

  Widget _buildRarityBadge(Color color) {
    return Row(
      children: [
        ...List.generate(widget.species.rarity.stars, (_) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Text(
              widget.species.rarity.sigil,
              style: TextStyle(
                color: color,
                fontSize: 13,
                shadows: [
                  Shadow(
                      color: color.withValues(alpha: 0.6),
                      blurRadius: 6),
                ],
              ),
            ),
          );
        }),
        const SizedBox(width: 6),
        Text(
          widget.species.rarity.label,
          style: TextStyle(
            color: color,
            fontSize: 8,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildIcon(Color color) {
    return Center(
      child: Container(
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: 0.3),
              color.withValues(alpha: 0.05),
            ],
          ),
          border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 24,
              spreadRadius: -4,
            ),
          ],
        ),
        child: Icon(widget.species.icon, color: color, size: 42),
      ),
    );
  }

  Widget _buildIdentity(Color color) {
    return Column(
      children: [
        Text(
          widget.species.name,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
            shadows: [
              Shadow(
                color: color.withValues(alpha: 0.5),
                blurRadius: 8,
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          widget.species.tagline,
          style: TextStyle(
            color: AppColors.textPrimary.withValues(alpha: 0.85),
            fontSize: 10,
            fontStyle: FontStyle.italic,
            letterSpacing: 0.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLore() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.4),
      ),
      child: Text(
        widget.species.lore,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 10,
          height: 1.6,
          letterSpacing: 0.3,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildDivider(Color color) {
    return Row(
      children: [
        Expanded(
            child: Container(
                height: 1, color: color.withValues(alpha: 0.4))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            '◆ TRAITS ◆',
            style: TextStyle(
              color: color,
              fontSize: 8,
              letterSpacing: 3,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
            child: Container(
                height: 1, color: color.withValues(alpha: 0.4))),
      ],
    );
  }

  Widget _buildTraits(Color color) {
    return Column(
      children: widget.species.traits
          .map((t) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Icon(Icons.add_circle_outline,
                        color: color, size: 10),
                    const SizedBox(width: 8),
                    Text(
                      t,
                      style: TextStyle(
                        color: AppColors.textPrimary
                            .withValues(alpha: 0.9),
                        fontSize: 9,
                        letterSpacing: 1.5,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ))
          .toList(),
    );
  }

  Widget _buildFooter(Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'SPECIMEN',
          style: TextStyle(
            color: AppColors.textDim,
            fontSize: 7,
            letterSpacing: 2,
          ),
        ),
        Text(
          '@${widget.username}',
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontFamily: 'monospace',
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _ShimmerPainter extends CustomPainter {
  final double progress;
  final Color color;

  _ShimmerPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final shift = (progress * (size.width + 200)) - 100;
    final rect = Rect.fromLTWH(shift - 80, 0, 160, size.height);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.transparent,
          color.withValues(alpha: 0.05),
          color.withValues(alpha: 0.15),
          color.withValues(alpha: 0.05),
          Colors.transparent,
        ],
        stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(_ShimmerPainter old) => old.progress != progress;
}

class _BorderArtPainter extends CustomPainter {
  final Color color;
  _BorderArtPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    const len = 18.0;
    const m = 4.0;

    canvas.drawLine(const Offset(m, m), const Offset(m + len, m), paint);
    canvas.drawLine(const Offset(m, m), const Offset(m, m + len), paint);
    canvas.drawLine(
        Offset(size.width - m, m), Offset(size.width - m - len, m), paint);
    canvas.drawLine(
        Offset(size.width - m, m), Offset(size.width - m, m + len), paint);

    // Hexagon ornament middle-top
    final hex = Path();
    final hexCenter = Offset(size.width / 2, 6);
    for (int i = 0; i < 6; i++) {
      final a = i * pi / 3 + pi / 6;
      final p = hexCenter.translate(4 * cos(a), 4 * sin(a));
      if (i == 0) {
        hex.moveTo(p.dx, p.dy);
      } else {
        hex.lineTo(p.dx, p.dy);
      }
    }
    hex.close();
    canvas.drawPath(hex, paint..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(_BorderArtPainter old) => false;
}
