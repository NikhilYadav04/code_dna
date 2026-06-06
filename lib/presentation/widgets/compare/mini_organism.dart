import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/dna_profile.dart';
import '../organism/organism_painter.dart';

class MiniOrganism extends StatefulWidget {
  final DnaProfile profile;
  final bool flipped;

  const MiniOrganism({
    super.key,
    required this.profile,
    this.flipped = false,
  });

  @override
  State<MiniOrganism> createState() => _MiniOrganismState();
}

class _MiniOrganismState extends State<MiniOrganism>
    with TickerProviderStateMixin {
  late AnimationController _breatheCtrl;
  late AnimationController _glowCtrl;

  @override
  void initState() {
    super.initState();
    _breatheCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breatheCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.forLanguage(widget.profile.dominantLanguage);
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.3),
            border: Border.all(color: color.withValues(alpha: 0.4)),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.2),
                blurRadius: 24,
                spreadRadius: -4,
              ),
            ],
          ),
        ),
        Transform(
          alignment: Alignment.center,
          transform: widget.flipped
              ? (Matrix4.identity()..scale(-1.0, 1.0))
              : Matrix4.identity(),
          child: AnimatedBuilder(
            animation: Listenable.merge([_breatheCtrl, _glowCtrl]),
            builder: (_, __) => CustomPaint(
              painter: OrganismPainter(
                profile: widget.profile,
                breatheScale:
                    0.96 + (_breatheCtrl.value * 0.08),
                glowPulse: _glowCtrl.value,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        Positioned(
          top: 8,
          left: 8,
          child: _buildLabel(color),
        ),
        Positioned(
          bottom: 8,
          left: 8,
          right: 8,
          child: _buildIdentity(color),
        ),
      ],
    );
  }

  Widget _buildLabel(Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.7),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        widget.profile.dominantLanguage.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 7,
          letterSpacing: 1.5,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
        ),
      ),
    );
  }

  Widget _buildIdentity(Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.7),
        border: Border(
          top: BorderSide(color: color.withValues(alpha: 0.3)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            widget.profile.user.name.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            '@${widget.profile.user.login}',
            style: TextStyle(
              color: color.withValues(alpha: 0.7),
              fontSize: 8,
              letterSpacing: 1.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
