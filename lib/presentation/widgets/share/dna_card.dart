import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/dna_profile.dart';
import '../organism/organism_painter.dart';

class DnaCard extends StatelessWidget {
  final DnaProfile profile;

  const DnaCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final dominantColor = AppColors.forLanguage(profile.dominantLanguage);

    return Container(
      width: 540,
      height: 960,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.background,
            const Color(0xFF0A0A1F),
            AppColors.background,
          ],
        ),
        border:
            Border.all(color: dominantColor.withValues(alpha: 0.6), width: 2),
      ),
      child: Stack(
        children: [
          _buildBackgroundGrid(),
          _buildCornerReticles(dominantColor),
          Padding(
            padding: const EdgeInsets.all(36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(dominantColor),
                const SizedBox(height: 28),
                _buildIdentity(dominantColor),
                const SizedBox(height: 24),
                Expanded(child: _buildOrganismPreview()),
                const SizedBox(height: 24),
                _buildLanguagesGrid(),
                const SizedBox(height: 24),
                _buildStatsRow(dominantColor),
                const SizedBox(height: 24),
                _buildFooter(dominantColor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundGrid() {
    return CustomPaint(
      size: const Size(540, 960),
      painter: _CardGridPainter(),
    );
  }

  Widget _buildCornerReticles(Color color) {
    return CustomPaint(
      size: const Size(540, 960),
      painter: _ReticlePainter(color: color),
    );
  }

  Widget _buildHeader(Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(width: 4, height: 18, color: color),
            const SizedBox(width: 10),
            const Text(
              'CODE DNA',
              style: TextStyle(
                color: AppColors.cyan,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 5,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Text(
            'GENOME · ${_signature()}',
            style: TextStyle(
              color: color.withValues(alpha: 0.8),
              fontSize: 8,
              letterSpacing: 1.5,
              fontFamily: 'monospace',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIdentity(Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          profile.user.name.toUpperCase(),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 30,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          '@${profile.user.login}  ·  ${profile.user.location ?? "EARTH"}',
          style: TextStyle(
            color: AppColors.textDim,
            fontSize: 11,
            letterSpacing: 2,
            fontFamily: 'monospace',
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (profile.user.bio != null && profile.user.bio!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            profile.user.bio!,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 11,
              height: 1.6,
              letterSpacing: 0.5,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Widget _buildOrganismPreview() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.3),
        border:
            Border.all(color: AppColors.cyan.withValues(alpha: 0.15), width: 1),
      ),
      child: Stack(
        children: [
          CustomPaint(
            painter: OrganismPainter(
              profile: profile,
              breatheScale: 1.0,
              glowPulse: 0.5,
            ),
            child: const SizedBox.expand(),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: Text(
              '◉ LIVE SPECIMEN',
              style: TextStyle(
                color: AppColors.green.withValues(alpha: 0.7),
                fontSize: 8,
                letterSpacing: 2,
                fontFamily: 'monospace',
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Text(
              'RES · 1080P',
              style: TextStyle(
                color: AppColors.textDim,
                fontSize: 8,
                letterSpacing: 2,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguagesGrid() {
    final langs = profile.languageStats.take(6).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '◢ DNA SEQUENCE',
          style: TextStyle(
            color: AppColors.textDim,
            fontSize: 9,
            letterSpacing: 3,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: langs.map(_langPill).toList(),
        ),
      ],
    );
  }

  Widget _langPill(LanguageStat lang) {
    final color = AppColors.forLanguage(lang.name);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, color: color),
          const SizedBox(width: 6),
          Text(
            '${lang.name} ${(lang.percentage * 100).round()}%',
            style: TextStyle(
              color: color,
              fontSize: 10,
              letterSpacing: 1,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _stat('${profile.totalStars}', 'STARS', AppColors.orange),
        _divider(),
        _stat('${profile.user.publicRepos}', 'REPOS', AppColors.cyan),
        _divider(),
        _stat('${profile.user.followers}', 'FOLLOWERS', AppColors.purple),
        _divider(),
        _stat('${profile.user.accountAgeYears}y', 'AGE', AppColors.green),
        _divider(),
        _stat('${profile.heartbeatBpm.round()}', 'BPM', AppColors.heartbeat),
      ],
    );
  }

  Widget _stat(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: color.withValues(alpha: 0.5),
            fontSize: 7,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(
        width: 1, height: 24, color: AppColors.cyan.withValues(alpha: 0.15));
  }

  Widget _buildFooter(Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'CODE-DNA.APP',
          style: TextStyle(
            color: color,
            fontSize: 11,
            letterSpacing: 4,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
        Text(
          'GENOMICS · v1.0',
          style: TextStyle(
            color: AppColors.textDim,
            fontSize: 9,
            letterSpacing: 2,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  String _signature() {
    final hash = (profile.user.login.hashCode ^
            profile.totalStars ^
            profile.user.followers)
        .abs()
        .toRadixString(16)
        .toUpperCase()
        .padLeft(8, '0');
    return hash.substring(0, 8);
  }
}

class _CardGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.cyan.withValues(alpha: 0.04)
      ..strokeWidth = 0.5;
    const step = 30.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_CardGridPainter old) => false;
}

class _ReticlePainter extends CustomPainter {
  final Color color;
  _ReticlePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    const len = 24.0;
    const margin = 14.0;
    // top-left
    canvas.drawLine(const Offset(margin, margin),
        const Offset(margin + len, margin), paint);
    canvas.drawLine(const Offset(margin, margin),
        const Offset(margin, margin + len), paint);
    // top-right
    canvas.drawLine(Offset(size.width - margin, margin),
        Offset(size.width - margin - len, margin), paint);
    canvas.drawLine(Offset(size.width - margin, margin),
        Offset(size.width - margin, margin + len), paint);
    // bottom-left
    canvas.drawLine(Offset(margin, size.height - margin),
        Offset(margin + len, size.height - margin), paint);
    canvas.drawLine(Offset(margin, size.height - margin),
        Offset(margin, size.height - margin - len), paint);
    // bottom-right
    canvas.drawLine(Offset(size.width - margin, size.height - margin),
        Offset(size.width - margin - len, size.height - margin), paint);
    canvas.drawLine(Offset(size.width - margin, size.height - margin),
        Offset(size.width - margin, size.height - margin - len), paint);
  }

  @override
  bool shouldRepaint(_ReticlePainter old) => false;
}

