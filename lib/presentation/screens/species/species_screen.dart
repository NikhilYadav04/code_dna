import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/species_classifier.dart';
import '../../../data/models/dna_profile.dart';
import '../../../data/models/species.dart';
import '../../../providers/github_provider.dart';
import '../../widgets/effects/crt_scanlines.dart';
import '../../widgets/effects/scan_line.dart';
import '../../widgets/particles/particle_field.dart';
import '../../widgets/species/species_card.dart';

class SpeciesScreen extends ConsumerStatefulWidget {
  const SpeciesScreen({super.key});

  @override
  ConsumerState<SpeciesScreen> createState() => _SpeciesScreenState();
}

class _SpeciesScreenState extends ConsumerState<SpeciesScreen>
    with TickerProviderStateMixin {
  late AnimationController _revealCtrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _revealCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _scaleAnim = Tween(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _revealCtrl, curve: Curves.elasticOut),
    );
    _fadeAnim = CurvedAnimation(
      parent: _revealCtrl,
      curve: const Interval(0.2, 1.0, curve: Curves.easeIn),
    );

    Future.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      Haptics.heavy();
      setState(() => _revealed = true);
      _revealCtrl.forward();
    });
  }

  @override
  void dispose() {
    _revealCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(dnaProfileProvider);

    return profileState.when(
      data: (profile) {
        if (profile == null) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => context.go('/home'));
          return const SizedBox();
        }
        final species = SpeciesClassifier.classify(profile);
        return _buildScreen(profile, species);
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

  Widget _buildScreen(DnaProfile profile, Species species) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          const ParticleField(count: 90),
          ScanLine(
              color: species.rarity.color,
              duration: const Duration(seconds: 4),
              height: 200),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: _revealed
                  ? _buildReveal(profile, species)
                  : _buildAnalyzing(),
            ),
          ),
          const IgnorePointer(child: CrtScanlines(opacity: 0.05)),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      leading: GestureDetector(
        onTap: () {
          Haptics.light();
          context.go('/organism');
        },
        child: const Icon(Icons.arrow_back, color: AppColors.cyan),
      ),
      title: const Text(
        'SPECIES IDENTIFICATION',
        style: TextStyle(
          color: AppColors.cyan,
          fontSize: 11,
          letterSpacing: 4,
        ),
      ),
    );
  }

  Widget _buildAnalyzing() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 80),
        SizedBox(
          width: 60,
          height: 60,
          child: CircularProgressIndicator(
            color: AppColors.purple,
            strokeWidth: 1,
            backgroundColor: AppColors.surface.withValues(alpha: 0.4),
          ),
        ),
        const SizedBox(height: 32),
        AnimatedTextKit(
          repeatForever: true,
          animatedTexts: [
            TypewriterAnimatedText(
              'ANALYZING DNA SIGNATURE...',
              speed: const Duration(milliseconds: 50),
              textStyle: TextStyle(
                color: AppColors.purple.withValues(alpha: 0.9),
                fontSize: 11,
                letterSpacing: 3,
                fontWeight: FontWeight.bold,
              ),
            ),
            TypewriterAnimatedText(
              'CROSS-REFERENCING TAXONOMY...',
              speed: const Duration(milliseconds: 50),
              textStyle: TextStyle(
                color: AppColors.cyan.withValues(alpha: 0.9),
                fontSize: 11,
                letterSpacing: 3,
                fontWeight: FontWeight.bold,
              ),
            ),
            TypewriterAnimatedText(
              'DETERMINING RARITY TIER...',
              speed: const Duration(milliseconds: 50),
              textStyle: TextStyle(
                color: AppColors.orange.withValues(alpha: 0.9),
                fontSize: 11,
                letterSpacing: 3,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReveal(DnaProfile profile, Species species) {
    return AnimatedBuilder(
      animation: _revealCtrl,
      builder: (_, __) => Opacity(
        opacity: _fadeAnim.value,
        child: Transform.scale(
          scale: _scaleAnim.value,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildRevealHeader(species),
              const SizedBox(height: 20),
              SpeciesCard(
                species: species,
                username: profile.user.login,
              ),
              const SizedBox(height: 24),
              _buildBackButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRevealHeader(Species species) {
    return Column(
      children: [
        Text(
          'YOU ARE',
          style: TextStyle(
            color: AppColors.textDim,
            fontSize: 10,
            letterSpacing: 6,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: species.rarity.color.withValues(alpha: 0.2),
            border: Border.all(color: species.rarity.color),
          ),
          child: Text(
            'A ${species.rarity.label} SPECIMEN',
            style: TextStyle(
              color: species.rarity.color,
              fontSize: 11,
              letterSpacing: 3,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBackButton() {
    return GestureDetector(
      onTap: () {
        Haptics.medium();
        context.go('/organism');
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.cyan.withValues(alpha: 0.5)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.arrow_back, color: AppColors.cyan, size: 14),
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
    );
  }
}
