import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptics.dart';
import '../../../data/models/dna_profile.dart';
import '../../../providers/github_provider.dart';
import '../../widgets/common/animated_counter.dart';
import '../../widgets/effects/crt_scanlines.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(dnaProfileProvider);

    return profileState.when(
      data: (profile) {
        if (profile == null) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => context.go('/home'));
          return const SizedBox();
        }
        return _buildScreen(context, profile);
      },
      loading: () => const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.cyan)),
      ),
      error: (_, __) {
        WidgetsBinding.instance
            .addPostFrameCallback((_) => context.go('/home'));
        return const SizedBox();
      },
    );
  }

  Widget _buildScreen(BuildContext context, DnaProfile profile) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context, profile),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle('GENOME OVERVIEW'),
                const SizedBox(height: 16),
                _buildGenomeCards(profile),
                const SizedBox(height: 32),
                _sectionTitle('LANGUAGE DNA'),
                const SizedBox(height: 16),
                _buildLanguageChart(profile),
                const SizedBox(height: 32),
                _sectionTitle('ORGANISM TRAITS'),
                const SizedBox(height: 16),
                _buildTraitBars(profile),
                const SizedBox(height: 32),
                _sectionTitle('IDENTITY SIGNATURE'),
                const SizedBox(height: 16),
                _buildIdentitySignature(profile),
                const SizedBox(height: 80),
              ],
            ),
          ),
          const IgnorePointer(
              child: CrtScanlines(opacity: 0.03)),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context, DnaProfile profile) {
    return AppBar(
      backgroundColor: AppColors.background,
      leading: GestureDetector(
        onTap: () {
          Haptics.light();
          context.go('/organism');
        },
        child: const Icon(Icons.arrow_back, color: AppColors.cyan),
      ),
      title: Text(
        'DNA ANALYSIS — ${profile.user.login.toUpperCase()}',
        style: const TextStyle(
          color: AppColors.cyan,
          fontSize: 12,
          letterSpacing: 3,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.cyan.withOpacity(0.2)),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(width: 3, height: 14, color: AppColors.cyan),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            color: AppColors.textDim,
            fontSize: 10,
            letterSpacing: 4,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildGenomeCards(DnaProfile profile) {
    final stats = [
      ('STARS', profile.totalStars, '', AppColors.orange, Icons.star_outline),
      ('REPOS', profile.user.publicRepos, '', AppColors.cyan, Icons.folder_outlined),
      ('FOLLOWERS', profile.user.followers, '', AppColors.purple, Icons.people_outline),
      ('FOLLOWING', profile.user.following, '', AppColors.green, Icons.person_add_outlined),
      ('ACCOUNT AGE', profile.user.accountAgeYears, 'yr', AppColors.pink, Icons.access_time),
      ('HEARTBEAT', profile.heartbeatBpm.round(), ' BPM', AppColors.heartbeat, Icons.favorite_outline),
    ];

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.2,
      children:
          stats.map((s) => _genomeCard(s.$1, s.$2, s.$3, s.$4, s.$5)).toList(),
    );
  }

  Widget _genomeCard(
      String label, int value, String suffix, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color.withValues(alpha: 0.7), size: 18),
          const SizedBox(height: 6),
          AnimatedCounter(
            value: value,
            suffix: suffix,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: color.withValues(alpha: 0.5),
              fontSize: 7,
              letterSpacing: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageChart(DnaProfile profile) {
    if (profile.languageStats.isEmpty) {
      return _emptyState('No language data available');
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.4),
        border: Border.all(color: AppColors.cyan.withOpacity(0.15)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 160,
            height: 160,
            child: PieChart(
              PieChartData(
                sections: profile.languageStats.map((lang) {
                  final color = AppColors.forLanguage(lang.name);
                  return PieChartSectionData(
                    value: lang.percentage,
                    color: color,
                    radius: 50,
                    title: '',
                    borderSide: BorderSide(
                        color: AppColors.background, width: 2),
                  );
                }).toList(),
                centerSpaceRadius: 35,
                sectionsSpace: 3,
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: profile.languageStats.map((lang) {
                final color = AppColors.forLanguage(lang.name);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                                color: color.withOpacity(0.5),
                                blurRadius: 6)
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          lang.name,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Text(
                        '${(lang.percentage * 100).round()}%',
                        style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTraitBars(DnaProfile profile) {
    final traits = [
      ('BODY SIZE', profile.bodySize / 1.15, AppColors.cyan),
      ('AURA INTENSITY', profile.auraIntensity, AppColors.purple),
      ('HEARTBEAT', profile.heartbeatBpm / 100, AppColors.heartbeat),
      ('DNA COMPLEXITY', profile.dnaStrandCount / 12, AppColors.orange),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.4),
        border: Border.all(color: AppColors.cyan.withOpacity(0.15)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: traits.map((t) => _traitBar(t.$1, t.$2, t.$3)).toList(),
      ),
    );
  }

  Widget _traitBar(String label, double value, Color color) {
    final clamped = value.clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
              Text(
                '${(clamped * 100).round()}%',
                style: TextStyle(
                  color: color,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Stack(
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              FractionallySizedBox(
                widthFactor: clamped,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        color.withOpacity(0.6),
                        color,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.5),
                        blurRadius: 6,
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIdentitySignature(DnaProfile profile) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.4),
        border: Border.all(color: AppColors.cyan.withOpacity(0.15)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _signatureRow('DOMINANT LANGUAGE', profile.dominantLanguage,
              AppColors.forLanguage(profile.dominantLanguage)),
          _signatureRow(
              'LOCATION', profile.user.location ?? 'UNKNOWN', AppColors.green),
          _signatureRow('BIO',
              profile.user.bio?.toUpperCase() ?? 'NO BIO', AppColors.textDim),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cyan.withOpacity(0.05),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.cyan.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.fingerprint,
                    color: AppColors.cyan, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _generateDnaSignature(profile),
                    style: const TextStyle(
                      color: AppColors.cyan,
                      fontSize: 10,
                      letterSpacing: 2,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _signatureRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textDim,
                fontSize: 9,
                letterSpacing: 2,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 11,
                letterSpacing: 1,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  String _generateDnaSignature(DnaProfile profile) {
    final hash = (profile.user.login.hashCode ^
            profile.totalStars ^
            profile.user.followers)
        .abs()
        .toRadixString(16)
        .toUpperCase()
        .padLeft(16, '0');
    return 'DNA-${hash.substring(0, 4)}-${hash.substring(4, 8)}-${hash.substring(8, 12)}-${hash.substring(12, 16)}';
  }

  Widget _emptyState(String message) {
    return Center(
      child: Text(
        message,
        style: TextStyle(color: AppColors.textDim, fontSize: 12),
      ),
    );
  }
}
