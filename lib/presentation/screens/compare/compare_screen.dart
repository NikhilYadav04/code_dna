import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptics.dart';
import '../../../data/models/dna_profile.dart';
import '../../../providers/compare_provider.dart';
import '../../widgets/compare/compare_row.dart';
import '../../widgets/compare/mini_organism.dart';
import '../../widgets/compare/vs_indicator.dart';
import '../../widgets/effects/crt_scanlines.dart';
import '../../widgets/particles/particle_field.dart';

class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(compareProvider);
    if (state.left == null || state.right == null) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => context.go('/home'));
      return const SizedBox();
    }
    return _Body(left: state.left!, right: state.right!);
  }
}

class _Body extends StatelessWidget {
  final DnaProfile left;
  final DnaProfile right;

  const _Body({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      body: Stack(
        children: [
          const ParticleField(count: 70),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 720;
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 16),
                  child: Column(
                    children: [
                      _buildHero(isWide),
                      const SizedBox(height: 20),
                      _buildVerdict(),
                      const SizedBox(height: 20),
                      _buildBattleStats(),
                      const SizedBox(height: 20),
                      _buildLanguageDuel(),
                      const SizedBox(height: 40),
                      _buildRematchButton(context),
                      const SizedBox(height: 24),
                    ],
                  ),
                );
              },
            ),
          ),
          const IgnorePointer(child: CrtScanlines(opacity: 0.04)),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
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
        'BATTLE · @${left.user.login} VS @${right.user.login}',
        style: const TextStyle(
          color: AppColors.cyan,
          fontSize: 11,
          letterSpacing: 3,
        ),
        overflow: TextOverflow.ellipsis,
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: AppColors.cyan.withValues(alpha: 0.2),
        ),
      ),
    );
  }

  Widget _buildHero(bool isWide) {
    final height = isWide ? 460.0 : 360.0;
    return SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(child: MiniOrganism(profile: left)),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: VsIndicator(size: 70),
          ),
          Expanded(child: MiniOrganism(profile: right, flipped: true)),
        ],
      ),
    );
  }

  Widget _buildVerdict() {
    final score = _calculateScore();
    final winner = score.left > score.right
        ? left
        : (score.right > score.left ? right : null);
    final winnerColor =
        winner == null ? AppColors.textDim : (winner == left ? AppColors.cyan : AppColors.pink);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.4),
        border: Border.all(color: winnerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Text(
            'BATTLE VERDICT',
            style: TextStyle(
              color: AppColors.textDim,
              fontSize: 9,
              letterSpacing: 4,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (winner == null)
            const Text(
              '— TIE —',
              style: TextStyle(
                color: AppColors.textDim,
                fontSize: 22,
                letterSpacing: 5,
                fontWeight: FontWeight.bold,
              ),
            )
          else
            Column(
              children: [
                Text(
                  '@${winner.user.login}',
                  style: TextStyle(
                    color: winnerColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                    shadows: [
                      Shadow(
                          color: winnerColor.withValues(alpha: 0.6),
                          blurRadius: 12),
                    ],
                  ),
                ),
                Text(
                  'WINS BY ${(score.left - score.right).abs()} CATEGORIES',
                  style: TextStyle(
                    color: winnerColor.withValues(alpha: 0.7),
                    fontSize: 10,
                    letterSpacing: 3,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _scoreBox(score.left, AppColors.cyan, '@${left.user.login}'),
              const SizedBox(width: 24),
              Text('—',
                  style: TextStyle(
                      color: AppColors.textDim, fontSize: 14)),
              const SizedBox(width: 24),
              _scoreBox(score.right, AppColors.pink, '@${right.user.login}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _scoreBox(int score, Color color, String label) {
    return Column(
      children: [
        Text(
          '$score',
          style: TextStyle(
            color: color,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: color.withValues(alpha: 0.6),
            fontSize: 8,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  ({int left, int right}) _calculateScore() {
    int l = 0, r = 0;
    if (left.totalStars > right.totalStars) {
      l++;
    } else if (right.totalStars > left.totalStars) r++;
    if (left.user.publicRepos > right.user.publicRepos) {
      l++;
    } else if (right.user.publicRepos > left.user.publicRepos) r++;
    if (left.user.followers > right.user.followers) {
      l++;
    } else if (right.user.followers > left.user.followers) r++;
    if (left.user.accountAgeYears > right.user.accountAgeYears) {
      l++;
    } else if (right.user.accountAgeYears > left.user.accountAgeYears) r++;
    if (left.heartbeatBpm > right.heartbeatBpm) {
      l++;
    } else if (right.heartbeatBpm > left.heartbeatBpm) r++;
    if (left.dnaStrandCount > right.dnaStrandCount) {
      l++;
    } else if (right.dnaStrandCount > left.dnaStrandCount) r++;
    return (left: l, right: r);
  }

  Widget _buildBattleStats() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.4),
        border: Border.all(color: AppColors.cyan.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          _sectionLabel('STAT-BY-STAT BREAKDOWN'),
          const SizedBox(height: 8),
          CompareRow(
            label: 'TOTAL STARS',
            leftValue: left.totalStars,
            rightValue: right.totalStars,
          ),
          CompareRow(
            label: 'PUBLIC REPOS',
            leftValue: left.user.publicRepos,
            rightValue: right.user.publicRepos,
          ),
          CompareRow(
            label: 'FOLLOWERS',
            leftValue: left.user.followers,
            rightValue: right.user.followers,
          ),
          CompareRow(
            label: 'ACCOUNT AGE (YEARS)',
            leftValue: left.user.accountAgeYears,
            rightValue: right.user.accountAgeYears,
          ),
          CompareRow(
            label: 'HEARTBEAT (BPM)',
            leftValue: left.heartbeatBpm.round(),
            rightValue: right.heartbeatBpm.round(),
            suffix: ' BPM',
          ),
          CompareRow(
            label: 'DNA STRAND COUNT',
            leftValue: left.dnaStrandCount,
            rightValue: right.dnaStrandCount,
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageDuel() {
    final leftColor = AppColors.forLanguage(left.dominantLanguage);
    final rightColor = AppColors.forLanguage(right.dominantLanguage);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.4),
        border: Border.all(color: AppColors.cyan.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          _sectionLabel('LANGUAGE FACTIONS'),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _factionPanel(
                  '@${left.user.login}',
                  left.dominantLanguage,
                  leftColor,
                  alignEnd: true,
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.bolt, color: AppColors.pink, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: _factionPanel(
                  '@${right.user.login}',
                  right.dominantLanguage,
                  rightColor,
                  alignEnd: false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _factionPanel(
    String name,
    String language,
    Color color, {
    required bool alignEnd,
  }) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          'DOMINANT GENE',
          style: TextStyle(
            color: AppColors.textDim,
            fontSize: 8,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          language.toUpperCase(),
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          name,
          style: TextStyle(
            color: AppColors.textDim,
            fontSize: 9,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _sectionLabel(String text) {
    return Center(
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.cyan,
          fontSize: 10,
          letterSpacing: 4,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildRematchButton(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        GestureDetector(
          onTap: () {
            Haptics.medium();
            context.go('/compare-input');
          },
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.pink.withValues(alpha: 0.1),
              border: Border.all(color: AppColors.pink),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.refresh, color: AppColors.pink, size: 14),
                SizedBox(width: 8),
                Text(
                  'NEW CHALLENGER',
                  style: TextStyle(
                    color: AppColors.pink,
                    fontSize: 10,
                    letterSpacing: 3,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        GestureDetector(
          onTap: () {
            Haptics.light();
            context.go('/organism');
          },
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(
                  color: AppColors.cyan.withValues(alpha: 0.5)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.arrow_back,
                    color: AppColors.cyan, size: 14),
                SizedBox(width: 8),
                Text(
                  'BACK TO ORGANISM',
                  style: TextStyle(
                    color: AppColors.cyan,
                    fontSize: 10,
                    letterSpacing: 3,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
