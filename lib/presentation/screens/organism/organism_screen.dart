import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/species_classifier.dart';
import '../../../data/models/dna_profile.dart';
import '../../../data/models/species.dart';
import '../../../providers/github_provider.dart';
import '../../widgets/dna/dna_strand.dart';
import '../../widgets/effects/crt_scanlines.dart';
import '../../widgets/effects/lens_flare.dart';
import '../../widgets/effects/scan_line.dart';
import '../../widgets/organism/body_zone_sheet.dart';
import '../../widgets/organism/body_zones.dart';
import '../../widgets/organism/cellular_painter.dart';
import '../../widgets/organism/code_orbiter.dart';
import '../../widgets/organism/heartbeat_painter.dart';
import '../../widgets/organism/hud_panel.dart';
import '../../widgets/organism/neural_painter.dart';
import '../../widgets/organism/organism_painter.dart';
import '../../widgets/organism/view_mode.dart';
import '../../widgets/organism/view_mode_switcher.dart';
import '../../widgets/organism/xray_painter.dart';
import '../../widgets/particles/particle_field.dart';

class OrganismScreen extends ConsumerStatefulWidget {
  const OrganismScreen({super.key});

  @override
  ConsumerState<OrganismScreen> createState() => _OrganismScreenState();
}

class _OrganismScreenState extends ConsumerState<OrganismScreen>
    with TickerProviderStateMixin {
  late AnimationController _breatheCtrl;
  late AnimationController _glowCtrl;
  late AnimationController _heartbeatCtrl;
  late AnimationController _orbitCtrl;
  late AnimationController _modeFadeCtrl;

  late Animation<double> _breatheAnim;
  late Animation<double> _glowAnim;
  late Animation<double> _heartbeatAnim;
  late Animation<double> _orbitAnim;

  BodyZone _hoveredZone = BodyZone.none;
  BodyZone _selectedZone = BodyZone.none;
  ViewMode _viewMode = ViewMode.normal;

  @override
  void initState() {
    super.initState();
    _breatheCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
    _breatheAnim = Tween(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _breatheCtrl, curve: Curves.easeInOut),
    );

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _glowAnim = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );

    _heartbeatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();
    _heartbeatAnim = Tween(begin: 0.0, end: 1.0).animate(_heartbeatCtrl);

    _orbitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _orbitAnim = Tween(begin: 0.0, end: 2 * pi).animate(_orbitCtrl);

    _modeFadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _breatheCtrl.dispose();
    _glowCtrl.dispose();
    _heartbeatCtrl.dispose();
    _orbitCtrl.dispose();
    _modeFadeCtrl.dispose();
    super.dispose();
  }

  void _changeMode(ViewMode mode) {
    if (mode == _viewMode) return;
    _modeFadeCtrl.reverse().then((_) {
      setState(() {
        _viewMode = mode;
        _selectedZone = BodyZone.none;
        _hoveredZone = BodyZone.none;
      });
      _modeFadeCtrl.forward();
    });
  }

  void _handleTap(Offset pos, Size size, DnaProfile profile) {
    if (_viewMode != ViewMode.normal) return;
    final zone =
        BodyZones.hitTest(pos, size, profile.bodySize * _breatheAnim.value);
    if (zone == BodyZone.none) {
      if (_selectedZone != BodyZone.none) {
        setState(() => _selectedZone = BodyZone.none);
      }
      return;
    }
    Haptics.medium();
    setState(() => _selectedZone = zone);
  }

  void _handleHover(Offset pos, Size size, DnaProfile profile) {
    if (_viewMode != ViewMode.normal) {
      if (_hoveredZone != BodyZone.none) {
        setState(() => _hoveredZone = BodyZone.none);
      }
      return;
    }
    final zone =
        BodyZones.hitTest(pos, size, profile.bodySize * _breatheAnim.value);
    if (zone != _hoveredZone) {
      if (zone != BodyZone.none) Haptics.selection();
      setState(() => _hoveredZone = zone);
    }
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
        body: Center(
          child: CircularProgressIndicator(color: AppColors.cyan),
        ),
      ),
      error: (_, __) {
        WidgetsBinding.instance
            .addPostFrameCallback((_) => context.go('/home'));
        return const SizedBox();
      },
    );
  }

  Widget _buildScreen(DnaProfile profile) {
    final size = MediaQuery.of(context).size;
    final sheetOpen = _selectedZone != BodyZone.none;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const ParticleField(count: 80),
          if (_viewMode == ViewMode.normal)
            LensFlare(
              position: Offset(size.width / 2, size.height / 2 - 80),
              color: AppColors.forLanguage(profile.dominantLanguage),
              size: 180,
            ),
          if (_viewMode == ViewMode.normal) _buildOrbitingStrands(profile),
          if (_viewMode == ViewMode.normal) _buildCodeOrbiter(profile, size),
          _buildModeView(profile, size),
          if (_viewMode == ViewMode.normal) _buildBodyHighlights(profile),
          ScanLine(
              color: _modeColor(),
              duration: const Duration(seconds: 5),
              height: 140),
          if (!sheetOpen) _buildHeartbeat(profile),
          _buildTopBar(profile),
          if (!sheetOpen) _buildHudPanel(profile),
          if (_viewMode == ViewMode.normal && !sheetOpen)
            _buildHoverLabel(profile),
          if (!sheetOpen) _buildModeSwitcher(),
          if (!sheetOpen) _buildSpeciesBadge(profile),
          if (!sheetOpen) _buildViewStatsButton(profile),
          if (!sheetOpen) _buildModeInfo(),
          _buildZoneSheet(profile),
          const CrtScanlines(opacity: 0.04),
        ],
      ),
    );
  }

  Color _modeColor() => switch (_viewMode) {
        ViewMode.normal => AppColors.cyan,
        ViewMode.xray => AppColors.green,
        ViewMode.neural => AppColors.purple,
        ViewMode.cellular => AppColors.orange,
      };

  Widget _buildModeView(DnaProfile profile, Size size) {
    return MouseRegion(
      onHover: (e) => _handleHover(e.localPosition, size, profile),
      onExit: (_) => setState(() => _hoveredZone = BodyZone.none),
      child: GestureDetector(
        onTapDown: (d) => _handleTap(d.localPosition, size, profile),
        behavior: HitTestBehavior.translucent,
        child: AnimatedBuilder(
          animation: _modeFadeCtrl,
          builder: (_, __) => Opacity(
            opacity: _modeFadeCtrl.value,
            child: _buildPainterForMode(profile),
          ),
        ),
      ),
    );
  }

  Widget _buildPainterForMode(DnaProfile profile) {
    switch (_viewMode) {
      case ViewMode.normal:
        return AnimatedBuilder(
          animation: Listenable.merge([_breatheAnim, _glowAnim]),
          builder: (_, __) => CustomPaint(
            painter: OrganismPainter(
              profile: profile,
              breatheScale: _breatheAnim.value,
              glowPulse: _glowAnim.value,
            ),
            child: const SizedBox.expand(),
          ),
        );
      case ViewMode.xray:
        return AnimatedBuilder(
          animation: Listenable.merge([_orbitAnim, _glowAnim]),
          builder: (_, __) => CustomPaint(
            painter: XRayPainter(
              profile: profile,
              scanProgress: _orbitAnim.value / (2 * pi),
              pulse: _glowAnim.value,
            ),
            child: const SizedBox.expand(),
          ),
        );
      case ViewMode.neural:
        return AnimatedBuilder(
          animation: Listenable.merge([_heartbeatAnim, _orbitAnim]),
          builder: (_, __) => CustomPaint(
            painter: NeuralPainter(
              profile: profile,
              firePulse: _heartbeatAnim.value,
              rotation: _orbitAnim.value,
            ),
            child: const SizedBox.expand(),
          ),
        );
      case ViewMode.cellular:
        return AnimatedBuilder(
          animation: Listenable.merge([_orbitAnim, _glowAnim]),
          builder: (_, __) => CustomPaint(
            painter: CellularPainter(
              profile: profile,
              rotation: _orbitAnim.value * 0.3,
              pulse: _glowAnim.value,
            ),
            child: const SizedBox.expand(),
          ),
        );
    }
  }

  Widget _buildCodeOrbiter(DnaProfile profile, Size size) {
    final snippets = profile.topRepos
        .take(8)
        .map((r) => '▶ ${r.name}')
        .toList();
    return CodeOrbiter(
      snippets: snippets,
      center: Offset(size.width / 2, size.height / 2),
      radius: size.width * 0.36,
    );
  }

  Widget _buildBodyHighlights(DnaProfile profile) {
    final zone = _selectedZone != BodyZone.none ? _selectedZone : _hoveredZone;
    if (zone == BodyZone.none) return const SizedBox();
    final color = _zoneColor(zone);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _breatheAnim,
        builder: (_, __) => BodyZoneHighlight(
          zone: zone,
          scale: profile.bodySize * _breatheAnim.value,
          color: color,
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

  Widget _buildOrbitingStrands(DnaProfile profile) {
    final langs = profile.languageStats.take(profile.dnaStrandCount).toList();
    return AnimatedBuilder(
      animation: _orbitAnim,
      builder: (_, __) {
        final size = MediaQuery.of(context).size;
        final cx = size.width / 2;
        final cy = size.height / 2;
        final orbitR = size.width * 0.42;

        return Stack(
          children: List.generate(langs.length, (i) {
            final angle = _orbitAnim.value + (2 * pi * i / langs.length);
            final x = cx + orbitR * cos(angle);
            final y = cy + orbitR * sin(angle) * 0.5;
            final color = AppColors.forLanguage(langs[i].name);
            return Positioned(
              left: x - 20,
              top: y - 60,
              child: Opacity(
                opacity: 0.55,
                child:
                    DnaStrand(color: color, size: 120, speed: 0.5 + i * 0.1),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildHeartbeat(DnaProfile profile) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: _heartbeatAnim,
        builder: (_, __) => CustomPaint(
          painter: HeartbeatPainter(
            progress: _heartbeatAnim.value,
            bpm: profile.heartbeatBpm,
          ),
          child: const SizedBox(height: 80),
        ),
      ),
    );
  }

  Widget _buildTopBar(DnaProfile profile) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  Haptics.light();
                  context.go('/home');
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: AppColors.cyan.withValues(alpha: 0.3)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(Icons.arrow_back,
                      color: AppColors.cyan, size: 18),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    profile.user.name.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.cyan,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                  ),
                  Text(
                    '@${profile.user.login}',
                    style: TextStyle(
                      color: AppColors.textDim,
                      fontSize: 10,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: AppColors.green.withValues(alpha: 0.4)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${profile.heartbeatBpm.round()} BPM',
                      style: const TextStyle(
                        color: AppColors.green,
                        fontSize: 10,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      Haptics.medium();
                      context.go('/share');
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color:
                            AppColors.purple.withValues(alpha: 0.12),
                        border: Border.all(
                            color: AppColors.purple.withValues(alpha: 0.5)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(Icons.share,
                          color: AppColors.purple, size: 16),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHudPanel(DnaProfile profile) {
    final size = MediaQuery.of(context).size;
    return Positioned(
      top: size.height * 0.14,
      right: 12,
      child: HudPanel(profile: profile),
    );
  }

  Widget _buildHoverLabel(DnaProfile profile) {
    final zone = _hoveredZone;
    if (zone == BodyZone.none) return const SizedBox();
    final color = _zoneColor(zone);
    final size = MediaQuery.of(context).size;
    return Positioned(
      top: size.height * 0.14,
      left: 12,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.9),
            border: Border.all(color: color.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '◉ ${BodyZones.titleFor(zone)}',
                style: TextStyle(
                  color: color,
                  fontSize: 9,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'TAP TO SCAN',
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

  Widget _buildModeSwitcher() {
    return Positioned(
      bottom: 160,
      left: 0,
      right: 0,
      child: Center(
        child: ViewModeSwitcher(
          current: _viewMode,
          onChanged: _changeMode,
        ),
      ),
    );
  }

  Widget _buildModeInfo() {
    return Positioned(
      bottom: 220,
      left: 0,
      right: 0,
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            _viewMode.description,
            key: ValueKey(_viewMode),
            style: TextStyle(
              color: _modeColor().withValues(alpha: 0.7),
              fontSize: 9,
              letterSpacing: 4,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpeciesBadge(DnaProfile profile) {
    final species = SpeciesClassifier.classify(profile);
    final color = species.rarity.color;
    return Positioned(
      bottom: 260,
      left: 0,
      right: 0,
      child: Center(
        child: GestureDetector(
          onTap: () {
            Haptics.medium();
            context.go('/species');
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.85),
              border: Border.all(color: color),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 18,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(species.icon, color: color, size: 14),
                const SizedBox(width: 8),
                Text(
                  '${species.rarity.sigil} ${species.name}',
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.18),
                  ),
                  child: Text(
                    species.rarity.label,
                    style: TextStyle(
                      color: color,
                      fontSize: 7,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildViewStatsButton(DnaProfile profile) {
    return Positioned(
      bottom: 100,
      left: 0,
      right: 0,
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ctaButton(
              icon: Icons.bolt,
              label: 'BATTLE',
              color: AppColors.pink,
              onTap: () {
                Haptics.medium();
                context.go('/compare-input');
              },
            ),
            const SizedBox(width: 10),
            _ctaButton(
              icon: Icons.analytics_outlined,
              label: 'DEEP DNA SCAN',
              color: AppColors.cyan,
              onTap: () {
                Haptics.medium();
                context.go('/stats');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _ctaButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.8),
          border: Border.all(color: color.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
                color: color.withValues(alpha: 0.18), blurRadius: 18),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                letterSpacing: 3,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildZoneSheet(DnaProfile profile) {
    final isOpen = _selectedZone != BodyZone.none;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        offset: isOpen ? Offset.zero : const Offset(0, 1),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 250),
          opacity: isOpen ? 1.0 : 0.0,
          child: isOpen
              ? BodyZoneSheet(
                  zone: _selectedZone,
                  profile: profile,
                  onClose: () {
                    Haptics.light();
                    setState(() => _selectedZone = BodyZone.none);
                  },
                )
              : const SizedBox(height: 0),
        ),
      ),
    );
  }
}
