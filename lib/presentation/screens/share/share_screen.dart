import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptics.dart';
import '../../../data/models/dna_profile.dart';
import '../../../providers/github_provider.dart';
import '../../widgets/effects/crt_scanlines.dart';
import '../../widgets/share/dna_card.dart';

class ShareScreen extends ConsumerStatefulWidget {
  const ShareScreen({super.key});

  @override
  ConsumerState<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends ConsumerState<ShareScreen> {
  final _screenshotCtrl = ScreenshotController();
  bool _busy = false;
  String? _statusMessage;

  Future<Uint8List?> _capture() async {
    return _screenshotCtrl.capture(
        delay: const Duration(milliseconds: 80), pixelRatio: 2.5);
  }

  Future<void> _shareImage(DnaProfile profile) async {
    if (_busy) return;
    Haptics.medium();
    setState(() {
      _busy = true;
      _statusMessage = 'CAPTURING SPECIMEN...';
    });
    try {
      final bytes = await _capture();
      if (bytes == null) throw Exception('Capture failed');

      if (kIsWeb) {
        setState(() => _statusMessage = 'WEB SHARING UNAVAILABLE');
        return;
      }

      final dir = await getTemporaryDirectory();
      final file =
          File('${dir.path}/code_dna_${profile.user.login}.png');
      await file.writeAsBytes(bytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text:
            'My Code DNA — visualize your developer identity at code-dna.app',
      );
      setState(() => _statusMessage = 'SHARED SUCCESSFULLY');
    } catch (e) {
      setState(() => _statusMessage = 'ERROR · ${e.toString()}');
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _saveImage(DnaProfile profile) async {
    if (_busy) return;
    Haptics.medium();
    setState(() {
      _busy = true;
      _statusMessage = 'EXPORTING SPECIMEN...';
    });
    try {
      final bytes = await _capture();
      if (bytes == null) throw Exception('Capture failed');

      final Directory dir;
      if (kIsWeb) {
        dir = await getApplicationDocumentsDirectory();
      } else {
        final downloads = await getDownloadsDirectory();
        dir = downloads ?? await getApplicationDocumentsDirectory();
      }
      final file =
          File('${dir.path}/code_dna_${profile.user.login}.png');
      await file.writeAsBytes(bytes);

      setState(() => _statusMessage = 'SAVED · ${file.path}');
    } catch (e) {
      setState(() => _statusMessage = 'ERROR · ${e.toString()}');
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _copyLink(DnaProfile profile) async {
    Haptics.light();
    final link = 'https://code-dna.app/dna/${profile.user.login}';
    await Clipboard.setData(ClipboardData(text: link));
    setState(() => _statusMessage = 'LINK COPIED · $link');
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
        return _buildScreen(profile);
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

  Widget _buildScreen(DnaProfile profile) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildCardPreview(profile),
                const SizedBox(height: 24),
                if (_statusMessage != null) _buildStatusBar(),
                const SizedBox(height: 16),
                _buildActions(profile),
              ],
            ),
          ),
          const IgnorePointer(child: CrtScanlines(opacity: 0.03)),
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
        'EXPORT GENOME',
        style: TextStyle(
          color: AppColors.cyan,
          fontSize: 12,
          letterSpacing: 4,
        ),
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

  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          'YOUR DNA SPECIMEN',
          style: TextStyle(
            color: AppColors.textDim,
            fontSize: 10,
            letterSpacing: 4,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Share your developer identity with the world',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 11,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildCardPreview(DnaProfile profile) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: AppColors.cyan.withValues(alpha: 0.2),
            blurRadius: 30,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRect(
        child: FittedBox(
          fit: BoxFit.contain,
          child: Screenshot(
            controller: _screenshotCtrl,
            child: DnaCard(profile: profile),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBar() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Container(
        key: ValueKey(_statusMessage),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.8),
          border: Border.all(color: AppColors.green.withValues(alpha: 0.4)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.green,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                _statusMessage!,
                style: TextStyle(
                  color: AppColors.green.withValues(alpha: 0.9),
                  fontSize: 9,
                  letterSpacing: 1.5,
                  fontFamily: 'monospace',
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(DnaProfile profile) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        _actionButton(
          icon: Icons.share,
          label: 'SHARE',
          color: AppColors.cyan,
          onTap: () => _shareImage(profile),
        ),
        _actionButton(
          icon: Icons.download,
          label: 'SAVE PNG',
          color: AppColors.purple,
          onTap: () => _saveImage(profile),
        ),
        _actionButton(
          icon: Icons.link,
          label: 'COPY LINK',
          color: AppColors.green,
          onTap: () => _copyLink(profile),
        ),
      ],
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _busy ? null : onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: _busy ? 0.5 : 1.0,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              border: Border.all(color: color.withValues(alpha: 0.6)),
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                    color: color.withValues(alpha: 0.2), blurRadius: 12),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 16),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    letterSpacing: 3,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
