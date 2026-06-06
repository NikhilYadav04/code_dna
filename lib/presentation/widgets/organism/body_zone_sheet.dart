import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/dna_profile.dart';
import 'body_zones.dart';

class BodyZoneSheet extends StatelessWidget {
  final BodyZone zone;
  final DnaProfile profile;
  final VoidCallback onClose;

  const BodyZoneSheet({
    super.key,
    required this.zone,
    required this.profile,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final color = _zoneColor(zone);
    final maxH = MediaQuery.of(context).size.height * 0.7;
    return Container(
      constraints: BoxConstraints(maxHeight: maxH),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.96),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
        boxShadow: [
          BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 20,
              spreadRadius: -5),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(height: 3, color: color),
            ),
            SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 23, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(color),
                    const SizedBox(height: 16),
                    ..._buildContent(color),
                    const SizedBox(height: 20),
                    _buildCloseButton(color),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _zoneColor(BodyZone zone) => switch (zone) {
        BodyZone.head => AppColors.purple,
        BodyZone.chest => AppColors.heartbeat,
        BodyZone.leftArm => AppColors.cyan,
        BodyZone.rightArm => AppColors.orange,
        BodyZone.legs => AppColors.green,
        BodyZone.none => AppColors.cyan,
      };

  Widget _buildHeader(Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(width: 3, height: 16, color: color),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  BodyZones.titleFor(zone),
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  BodyZones.descriptionFor(zone),
                  style: TextStyle(
                    color: AppColors.textDim,
                    fontSize: 9,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ],
        ),
        GestureDetector(
          onTap: onClose,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              border:
                  Border.all(color: color.withValues(alpha: 0.4), width: 1),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Icon(Icons.close, color: color, size: 14),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildContent(Color color) {
    switch (zone) {
      case BodyZone.head:
        return _headContent(color);
      case BodyZone.chest:
        return _chestContent(color);
      case BodyZone.leftArm:
      case BodyZone.rightArm:
        return _armContent(color, zone == BodyZone.rightArm);
      case BodyZone.legs:
        return _legsContent(color);
      case BodyZone.none:
        return [const SizedBox()];
    }
  }

  List<Widget> _headContent(Color color) {
    return [
      _sectionLabel('TOP CREATIVE OUTPUT', color),
      const SizedBox(height: 8),
      _dataRow('TOTAL REPOSITORIES', '${profile.user.publicRepos}', color),
      _dataRow('TOTAL STARS EARNED', '${profile.totalStars}', color),
      _dataRow('DOMINANT LANGUAGE', profile.dominantLanguage,
          AppColors.forLanguage(profile.dominantLanguage)),
      if (profile.user.bio != null && profile.user.bio!.isNotEmpty) ...[
        const SizedBox(height: 12),
        _sectionLabel('NEURAL IMPRINT', color),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            profile.user.bio!,
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                height: 1.6),
          ),
        ),
      ],
    ];
  }

  List<Widget> _chestContent(Color color) {
    return [
      _sectionLabel('BIOMETRIC READINGS', color),
      const SizedBox(height: 8),
      _dataRow('HEARTBEAT', '${profile.heartbeatBpm.round()} BPM', color),
      _dataRow('ACTIVITY LEVEL', _activityLabel(profile.heartbeatBpm), color),
      _dataRow('ACCOUNT AGE', '${profile.user.accountAgeYears} years',
          color),
      _dataRow('CODING RHYTHM', _rhythm(profile), color),
    ];
  }

  List<Widget> _armContent(Color color, bool isPrimary) {
    final langs = profile.languageStats;
    final lang = isPrimary
        ? (langs.isNotEmpty ? langs.first : null)
        : (langs.length > 1 ? langs[1] : null);

    if (lang == null) {
      return [
        Text('No language data available',
            style: TextStyle(color: AppColors.textDim, fontSize: 11)),
      ];
    }

    final langColor = AppColors.forLanguage(lang.name);
    return [
      _sectionLabel(
          isPrimary ? 'PRIMARY SPECIALIZATION' : 'SECONDARY SPECIALIZATION',
          color),
      const SizedBox(height: 8),
      _dataRow('LANGUAGE', lang.name, langColor),
      _dataRow(
          'DOMINANCE', '${(lang.percentage * 100).toStringAsFixed(1)}%', color),
      const SizedBox(height: 10),
      _sectionLabel('FULL SPECTRUM', color),
      const SizedBox(height: 6),
      ...langs.map((l) => _langBar(l.name, l.percentage)),
    ];
  }

  List<Widget> _legsContent(Color color) {
    return [
      _sectionLabel('FOUNDATIONAL METRICS', color),
      const SizedBox(height: 8),
      _dataRow('ACCOUNT AGE', '${profile.user.accountAgeYears} years', color),
      _dataRow('FOLLOWERS', '${profile.user.followers}', color),
      _dataRow('FOLLOWING', '${profile.user.following}', color),
      _dataRow('LOCATION', profile.user.location ?? 'UNKNOWN', color),
      _dataRow('AURA INTENSITY',
          '${(profile.auraIntensity * 100).round()}%', AppColors.purple),
    ];
  }

  Widget _sectionLabel(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        color: color.withValues(alpha: 0.7),
        fontSize: 8,
        letterSpacing: 3,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _dataRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.textDim,
              fontSize: 9,
              letterSpacing: 2,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _langBar(String name, double pct) {
    final color = AppColors.forLanguage(name);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
              width: 80,
              child: Text(name,
                  style: TextStyle(
                      color: color, fontSize: 9, letterSpacing: 1))),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 4,
                  color: AppColors.background,
                ),
                FractionallySizedBox(
                  widthFactor: pct,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: color,
                      boxShadow: [
                        BoxShadow(
                            color: color.withValues(alpha: 0.6), blurRadius: 4)
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text('${(pct * 100).round()}%',
              style: TextStyle(
                  color: AppColors.textDim, fontSize: 9, letterSpacing: 1)),
        ],
      ),
    );
  }

  String _activityLabel(double bpm) {
    if (bpm < 50) return 'DORMANT';
    if (bpm < 70) return 'STEADY';
    if (bpm < 90) return 'ACTIVE';
    return 'HYPERACTIVE';
  }

  String _rhythm(DnaProfile p) {
    if (p.user.publicRepos < 5) return 'IRREGULAR';
    if (p.user.publicRepos < 20) return 'STEADY';
    if (p.user.publicRepos < 50) return 'CONSISTENT';
    return 'PROLIFIC';
  }

  Widget _buildCloseButton(Color color) {
    return Center(
      child: GestureDetector(
        onTap: onClose,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: color.withValues(alpha: 0.4)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            'CLOSE SCAN',
            style: TextStyle(
              color: color,
              fontSize: 10,
              letterSpacing: 3,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
