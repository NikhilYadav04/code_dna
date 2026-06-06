import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/github_provider.dart';
import '../../widgets/dna/dna_strand.dart';
import '../../widgets/effects/crt_scanlines.dart';
import '../../widgets/effects/scan_line.dart';

class LoadingScreen extends ConsumerStatefulWidget {
  final String username;
  const LoadingScreen({super.key, required this.username});

  @override
  ConsumerState<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends ConsumerState<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _assembleCtrl;
  late Animation<double> _assembleAnim;

  @override
  void initState() {
    super.initState();
    _assembleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..forward();
    _assembleAnim =
        CurvedAnimation(parent: _assembleCtrl, curve: Curves.easeOut);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dnaProfileProvider.notifier).fetchProfile(widget.username);
    });
  }

  @override
  void dispose() {
    _assembleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(dnaProfileProvider, (_, next) {
      next.whenData((profile) {
        if (profile != null && mounted) {
          context.go('/organism');
        }
      });
      if (next.hasError && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.surface,
            content: Text(
              'User not found or API limit reached.',
              style: const TextStyle(color: AppColors.pink),
            ),
          ),
        );
        context.go('/home');
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          _buildDnaBackground(),
          const ScanLine(duration: Duration(seconds: 2), height: 200),
          _buildContent(),
          const CrtScanlines(opacity: 0.05),
        ],
      ),
    );
  }

  Widget _buildDnaBackground() {
    final size = MediaQuery.of(context).size;
    final strandSize = size.height;
    final strandWidth = strandSize * 0.4;
    return AnimatedBuilder(
      animation: _assembleAnim,
      builder: (_, __) => Opacity(
        opacity: _assembleAnim.value.clamp(0.0, 1.0),
        child: ClipRect(
          child: Stack(
            children: [
              Positioned(
                left: -strandWidth * 0.4,
                top: 0,
                child: DnaStrand(
                    color: AppColors.cyan,
                    size: strandSize,
                    speed: 1.0),
              ),
              Positioned(
                left: (size.width - strandWidth) / 2,
                top: 0,
                child: DnaStrand(
                    color: AppColors.purple,
                    size: strandSize,
                    speed: 0.7),
              ),
              Positioned(
                right: -strandWidth * 0.4,
                top: 0,
                child: DnaStrand(
                    color: AppColors.green,
                    size: strandSize,
                    speed: 1.3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildUserTag(),
          const SizedBox(height: 48),
          _buildAssemblingVisual(),
          const SizedBox(height: 48),
          _buildTypewriterText(),
          const SizedBox(height: 32),
          _buildProgressBar(),
        ],
      ),
    );
  }

  Widget _buildUserTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.cyan.withOpacity(0.4)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '@${widget.username}',
        style: const TextStyle(
          color: AppColors.cyan,
          fontSize: 18,
          letterSpacing: 3,
        ),
      ),
    );
  }

  Widget _buildAssemblingVisual() {
    return SizedBox(
      width: 100,
      height: 150,
      child: AnimatedBuilder(
        animation: _assembleAnim,
        builder: (_, __) => Stack(
          alignment: Alignment.center,
          children: [
            ...List.generate(
              (_assembleAnim.value * 12).round(),
              (i) => Positioned(
                top: i * (150.0 / 12),
                child: Container(
                  width: 80 + 20 * (i % 2),
                  height: 8,
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: AppColors.cyan.withOpacity(0.3 + i * 0.05),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.cyan.withOpacity(0.3),
                        blurRadius: 8,
                      )
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypewriterText() {
    return AnimatedTextKit(
      repeatForever: true,
      animatedTexts: [
        TypewriterAnimatedText(
          'EXTRACTING GITHUB DNA...',
          textStyle: TextStyle(
            color: AppColors.cyan.withOpacity(0.8),
            fontSize: 12,
            letterSpacing: 3,
          ),
          speed: const Duration(milliseconds: 60),
        ),
        TypewriterAnimatedText(
          'MAPPING NEURAL PATHWAYS...',
          textStyle: TextStyle(
            color: AppColors.purple.withOpacity(0.8),
            fontSize: 12,
            letterSpacing: 3,
          ),
          speed: const Duration(milliseconds: 60),
        ),
        TypewriterAnimatedText(
          'CALCULATING STAR MASS...',
          textStyle: TextStyle(
            color: AppColors.green.withOpacity(0.8),
            fontSize: 12,
            letterSpacing: 3,
          ),
          speed: const Duration(milliseconds: 60),
        ),
        TypewriterAnimatedText(
          'DETECTING HEARTBEAT...',
          textStyle: TextStyle(
            color: AppColors.orange.withOpacity(0.8),
            fontSize: 12,
            letterSpacing: 3,
          ),
          speed: const Duration(milliseconds: 60),
        ),
        TypewriterAnimatedText(
          'ASSEMBLING YOUR ORGANISM...',
          textStyle: TextStyle(
            color: AppColors.pink.withOpacity(0.8),
            fontSize: 12,
            letterSpacing: 3,
          ),
          speed: const Duration(milliseconds: 60),
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    return AnimatedBuilder(
      animation: _assembleAnim,
      builder: (_, __) => Column(
        children: [
          SizedBox(
            width: 200,
            child: LinearProgressIndicator(
              value: _assembleAnim.value,
              backgroundColor: AppColors.surface,
              color: AppColors.cyan,
              minHeight: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(_assembleAnim.value * 100).round()}%',
            style: TextStyle(
              color: AppColors.cyan.withOpacity(0.6),
              fontSize: 10,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}
