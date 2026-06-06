import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/dna_profile.dart';

class HudPanel extends StatefulWidget {
  final DnaProfile profile;

  const HudPanel({super.key, required this.profile});

  @override
  State<HudPanel> createState() => _HudPanelState();
}

class _HudPanelState extends State<HudPanel>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.35),
        border:
            Border.all(color: AppColors.cyan.withValues(alpha: 0.15)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          const SizedBox(height: 12),
          _divider(),
          const SizedBox(height: 10),
          _buildVitals(),
          const SizedBox(height: 10),
          _divider(),
          const SizedBox(height: 10),
          _buildGauge('ACTIVITY', widget.profile.heartbeatBpm / 100,
              AppColors.heartbeat),
          const SizedBox(height: 8),
          _buildGauge('AURA', widget.profile.auraIntensity, AppColors.purple),
          const SizedBox(height: 8),
          _buildGauge('MASS', widget.profile.bodySize / 1.15, AppColors.orange),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.green.withValues(alpha: 0.3 + _ctrl.value * 0.7),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: AppColors.green.withValues(alpha: 0.6),
                    blurRadius: 6),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'VITAL MONITOR',
          style: TextStyle(
            color: AppColors.green.withValues(alpha: 0.9),
            fontSize: 9,
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(
      height: 1,
      color: AppColors.cyan.withValues(alpha: 0.12),
    );
  }

  Widget _buildVitals() {
    return Column(
      children: [
        _vitalRow('CPU', _mockPct(widget.profile.heartbeatBpm * 0.8), '%'),
        const SizedBox(height: 4),
        _vitalRow('MEM', _mockPct(widget.profile.totalStars / 10), '%'),
        const SizedBox(height: 4),
        _vitalRow('NET', _mockPct(widget.profile.user.followers / 5), '%'),
        const SizedBox(height: 4),
        _vitalRow(
            'TEMP', 36.5 + widget.profile.heartbeatBpm / 50, '°C'),
      ],
    );
  }

  double _mockPct(double n) => (n.clamp(12, 98)).toDouble();

  Widget _vitalRow(String label, double value, String unit) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.textDim,
            fontSize: 8,
            letterSpacing: 2,
          ),
        ),
        Text(
          '${value.toStringAsFixed(unit == '°C' ? 1 : 0)}$unit',
          style: TextStyle(
            color: AppColors.cyan,
            fontSize: 10,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  Widget _buildGauge(String label, double value, Color color) {
    final clamped = value.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(
                    color: AppColors.textDim,
                    fontSize: 7,
                    letterSpacing: 2)),
            Text(
              '${(clamped * 100).round()}%',
              style: TextStyle(
                color: color,
                fontSize: 8,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Row(
          children: List.generate(12, (i) {
            final filled = (i / 12) < clamped;
            return Expanded(
              child: Container(
                height: 5,
                margin: const EdgeInsets.only(right: 1.5),
                decoration: BoxDecoration(
                  color: filled
                      ? color.withValues(
                          alpha: 0.6 + sin(i * 0.5 + _ctrl.value * pi) * 0.2)
                      : color.withValues(alpha: 0.1),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
