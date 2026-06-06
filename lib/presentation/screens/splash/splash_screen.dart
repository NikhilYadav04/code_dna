import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../widgets/dna/dna_strand.dart';
import '../../widgets/common/glitch_text.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _fadeCtrl.forward();

    Future.delayed(const Duration(milliseconds: 3200), () {
      if (mounted) context.go('/home');
    });
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Stack(
          children: [
            _buildBackground(),
            _buildContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground() {
    final size = MediaQuery.of(context).size;
    final strandSize = size.height;
    final strandWidth = strandSize * 0.4;
    return ClipRect(
      child: Stack(
        children: [
          Positioned(
            left: -strandWidth * 0.4,
            top: 0,
            child: Opacity(
              opacity: 0.15,
              child: DnaStrand(
                color: AppColors.cyan,
                size: strandSize,
                speed: 0.6,
              ),
            ),
          ),
          Positioned(
            left: (size.width - strandWidth) / 2,
            top: 0,
            child: Opacity(
              opacity: 0.1,
              child: DnaStrand(
                color: AppColors.purple,
                size: strandSize,
                speed: 0.4,
              ),
            ),
          ),
          Positioned(
            right: -strandWidth * 0.4,
            top: 0,
            child: Opacity(
              opacity: 0.15,
              child: DnaStrand(
                color: AppColors.green,
                size: strandSize,
                speed: 0.7,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildDnaIcon(),
          const SizedBox(height: 32),
          const GlitchText(
            text: 'CODE DNA',
            style: TextStyle(
              color: AppColors.cyan,
              fontSize: 40,
              fontWeight: FontWeight.bold,
              letterSpacing: 10,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'YOUR DEVELOPER IDENTITY, ALIVE',
            style: TextStyle(
              color: AppColors.textDim,
              fontSize: 11,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 48),
          _buildScanningIndicator(),
        ],
      ),
    );
  }

  Widget _buildDnaIcon() {
    return SizedBox(
      width: 80,
      height: 120,
      child: DnaStrand(
        color: AppColors.cyan,
        size: 120,
        speed: 1.2,
      ),
    );
  }

  Widget _buildScanningIndicator() {
    return Column(
      children: [
        SizedBox(
          width: 160,
          child: LinearProgressIndicator(
            backgroundColor: AppColors.surface,
            color: AppColors.cyan,
            minHeight: 2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'INITIALIZING SEQUENCE...',
          style: TextStyle(
            color: AppColors.cyan.withOpacity(0.6),
            fontSize: 9,
            letterSpacing: 3,
          ),
        ),
      ],
    );
  }
}
