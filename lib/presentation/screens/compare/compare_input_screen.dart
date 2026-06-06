import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptics.dart';
import '../../../providers/compare_provider.dart';
import '../../../providers/github_provider.dart';
import '../../widgets/common/gradient_border_field.dart';
import '../../widgets/effects/crt_scanlines.dart';
import '../../widgets/particles/particle_field.dart';

class CompareInputScreen extends ConsumerStatefulWidget {
  const CompareInputScreen({super.key});

  @override
  ConsumerState<CompareInputScreen> createState() =>
      _CompareInputScreenState();
}

class _CompareInputScreenState extends ConsumerState<CompareInputScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _submit([String? override]) async {
    final username = (override ?? _controller.text).trim();
    if (username.isEmpty || _busy) return;

    final left = ref.read(dnaProfileProvider).valueOrNull;
    if (left == null) {
      context.go('/home');
      return;
    }

    Haptics.medium();
    setState(() => _busy = true);
    ref.read(compareProvider.notifier).setLeft(left);
    await ref.read(compareProvider.notifier).fetchRight(username);

    final state = ref.read(compareProvider);
    if (!mounted) return;
    if (state.right != null) {
      context.go('/compare');
    } else {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surface,
          content: Text(
            state.error ?? 'User not found.',
            style: const TextStyle(color: AppColors.pink),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final left = ref.watch(dnaProfileProvider).valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          const ParticleField(count: 90),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildVsHeader(left?.user.login ?? '???'),
                  const SizedBox(height: 60),
                  _buildInput(),
                  const SizedBox(height: 24),
                  _buildSubmit(),
                  const SizedBox(height: 48),
                  _buildSuggestions(),
                ],
              ),
            ),
          ),
          const IgnorePointer(child: CrtScanlines(opacity: 0.04)),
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
        'INITIATE BATTLE',
        style: TextStyle(
          color: AppColors.cyan,
          fontSize: 12,
          letterSpacing: 4,
        ),
      ),
    );
  }

  Widget _buildVsHeader(String leftLogin) {
    return Column(
      children: [
        Text(
          'CHALLENGER ENTRY',
          style: TextStyle(
            color: AppColors.textDim,
            fontSize: 9,
            letterSpacing: 4,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _factionTag('@$leftLogin', AppColors.cyan),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'VS',
                style: TextStyle(
                  color: AppColors.pink,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  shadows: [
                    Shadow(
                      color: AppColors.pink.withValues(alpha: 0.6),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
            _factionTag('???', AppColors.pink),
          ],
        ),
      ],
    );
  }

  Widget _factionTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          letterSpacing: 2,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
        ),
      ),
    );
  }

  Widget _buildInput() {
    return GradientBorderField(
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
            color: AppColors.pink,
            fontSize: 18,
            letterSpacing: 2,
          ),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            hintText: '> CHALLENGER USERNAME',
            hintStyle: TextStyle(
              color: AppColors.textDim,
              fontSize: 13,
              letterSpacing: 3,
            ),
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            prefixIcon: Icon(Icons.flag,
                color: AppColors.pink.withValues(alpha: 0.6)),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmit() {
    return GestureDetector(
      onTap: _busy ? null : () => _submit(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
        decoration: BoxDecoration(
          color: _busy
              ? AppColors.surface
              : AppColors.pink.withValues(alpha: 0.15),
          border: Border.all(color: AppColors.pink, width: 1.5),
          boxShadow: _busy
              ? []
              : [
                  BoxShadow(
                    color: AppColors.pink.withValues(alpha: 0.4),
                    blurRadius: 16,
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_busy)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: AppColors.pink,
                ),
              )
            else
              const Icon(Icons.bolt, color: AppColors.pink, size: 16),
            const SizedBox(width: 10),
            Text(
              _busy ? 'CHARGING...' : 'INITIATE BATTLE',
              style: const TextStyle(
                color: AppColors.pink,
                fontSize: 12,
                letterSpacing: 3,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestions() {
    final suggestions = [
      'torvalds',
      'gaearon',
      'sindresorhus',
      'yyx990803',
    ];
    return Column(
      children: [
        Text(
          '— FAMOUS CHALLENGERS —',
          style: TextStyle(
            color: AppColors.textDim.withValues(alpha: 0.6),
            fontSize: 9,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: suggestions
              .map((s) => GestureDetector(
                    onTap: () {
                      Haptics.light();
                      _controller.text = s;
                      _submit(s);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color:
                                AppColors.pink.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        s,
                        style: TextStyle(
                          color: AppColors.pink.withValues(alpha: 0.8),
                          fontSize: 10,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }
}
