import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptics.dart';
import '../../../providers/github_provider.dart';
import '../../widgets/common/gradient_border_field.dart';
import '../../widgets/effects/crt_scanlines.dart';
import '../../widgets/particles/particle_field.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _pulseAnim = Tween(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _submit([String? override]) {
    final username = (override ?? _controller.text).trim();
    if (username.isEmpty) return;
    Haptics.medium();
    ref.read(dnaProfileProvider.notifier).reset();
    context.go('/loading', extra: username);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const ParticleField(count: 120),
          _buildGrid(),
          _buildContent(),
          const CrtScanlines(opacity: 0.03),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return CustomPaint(
      painter: _GridPainter(),
      child: const SizedBox.expand(),
    );
  }

  Widget _buildContent() {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildStatusChip(),
              const SizedBox(height: 32),
              _buildTitle(),
              const SizedBox(height: 16),
              _buildSubtitle(),
              const SizedBox(height: 64),
              _buildInputField(),
              const SizedBox(height: 24),
              _buildSubmitButton(),
              const SizedBox(height: 48),
              _buildFamousDevs(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.green.withValues(alpha: 0.08),
        border: Border.all(color: AppColors.green.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, __) => Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: AppColors.green.withValues(alpha: _pulseAnim.value),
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
            'BIOME ONLINE',
            style: TextStyle(
              color: AppColors.green.withValues(alpha: 0.9),
              fontSize: 9,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (_, __) => ShaderMask(
        shaderCallback: (bounds) => LinearGradient(
          colors: [
            AppColors.cyan,
            AppColors.purple.withValues(alpha: _pulseAnim.value),
            AppColors.cyan,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(bounds),
        child: const Text(
          'CODE DNA',
          style: TextStyle(
            fontSize: 52,
            fontWeight: FontWeight.bold,
            letterSpacing: 12,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      'VISUALIZE YOUR DEVELOPER IDENTITY AS A LIVING ORGANISM',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: AppColors.textDim,
        fontSize: 10,
        letterSpacing: 3,
        height: 1.8,
      ),
    );
  }

  Widget _buildInputField() {
    return GradientBorderField(
      active: _focusNode.hasFocus,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(4),
        ),
        child: TextField(
          controller: _controller,
          focusNode: _focusNode,
          onSubmitted: (_) => _submit(),
          style: const TextStyle(
            color: AppColors.cyan,
            fontSize: 18,
            letterSpacing: 2,
          ),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            hintText: '> ENTER GITHUB USERNAME',
            hintStyle: TextStyle(
              color: AppColors.textDim,
              fontSize: 13,
              letterSpacing: 3,
            ),
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            prefixIcon:
                Icon(Icons.code, color: AppColors.cyan.withValues(alpha: 0.6)),
          ),
          onTap: () => setState(() {}),
          onEditingComplete: () => setState(() {}),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: AppColors.cyan.withValues(alpha: 0.4),
                    blurRadius: 24,
                    spreadRadius: 4,
                  )
                ]
              : [],
        ),
        child: ElevatedButton(
          onPressed: () => _submit(),
          style: ElevatedButton.styleFrom(
            backgroundColor:
                _isHovered ? AppColors.cyan : AppColors.surface,
            foregroundColor:
                _isHovered ? AppColors.background : AppColors.cyan,
            padding:
                const EdgeInsets.symmetric(horizontal: 48, vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
              side: const BorderSide(color: AppColors.cyan, width: 1),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'EXTRACT DNA',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.biotech,
                  size: 16,
                  color: _isHovered ? AppColors.background : AppColors.cyan),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFamousDevs() {
    final famous = [
      ('torvalds', 'LINUX CREATOR'),
      ('gaearon', 'REACT CORE'),
      ('sindresorhus', 'OSS LEGEND'),
      ('yyx990803', 'VUE CREATOR'),
    ];

    return Column(
      children: [
        Text(
          '— OR SCAN A LEGEND —',
          style: TextStyle(
            color: AppColors.textDim.withValues(alpha: 0.6),
            fontSize: 9,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children:
              famous.map((d) => _buildFamousChip(d.$1, d.$2)).toList(),
        ),
      ],
    );
  }

  Widget _buildFamousChip(String username, String label) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          Haptics.light();
          _submit(username);
        },
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.4),
            border: Border.all(
                color: AppColors.cyan.withValues(alpha: 0.2), width: 1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            children: [
              Text(
                username,
                style: const TextStyle(
                  color: AppColors.cyan,
                  fontSize: 11,
                  letterSpacing: 1,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: AppColors.textDim,
                  fontSize: 7,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.cyan.withValues(alpha: 0.03)
      ..strokeWidth = 0.5;

    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter _) => false;
}
