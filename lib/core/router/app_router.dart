import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/screens/compare/compare_input_screen.dart';
import '../../presentation/screens/compare/compare_screen.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/loading/loading_screen.dart';
import '../../presentation/screens/organism/organism_screen.dart';
import '../../presentation/screens/share/share_screen.dart';
import '../../presentation/screens/species/species_screen.dart';
import '../../presentation/screens/stats/stats_screen.dart';
import '../../providers/github_provider.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (_, __) => const SplashScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (_, __) => const HomeScreen(),
    ),
    GoRoute(
      path: '/loading',
      builder: (context, state) {
        final username = state.extra as String? ?? '';
        return LoadingScreen(username: username);
      },
    ),
    GoRoute(
      path: '/organism',
      builder: (_, __) => const OrganismScreen(),
    ),
    GoRoute(
      path: '/stats',
      builder: (_, __) => const StatsScreen(),
    ),
    GoRoute(
      path: '/share',
      builder: (_, __) => const ShareScreen(),
    ),
    GoRoute(
      path: '/compare-input',
      builder: (_, __) => const CompareInputScreen(),
    ),
    GoRoute(
      path: '/compare',
      builder: (_, __) => const CompareScreen(),
    ),
    GoRoute(
      path: '/species',
      builder: (_, __) => const SpeciesScreen(),
    ),
    GoRoute(
      path: '/dna/:username',
      builder: (context, state) {
        final username = state.pathParameters['username'] ?? '';
        return _DnaDeepLinkLauncher(username: username);
      },
    ),
  ],
);

class _DnaDeepLinkLauncher extends ConsumerStatefulWidget {
  final String username;
  const _DnaDeepLinkLauncher({required this.username});

  @override
  ConsumerState<_DnaDeepLinkLauncher> createState() =>
      _DnaDeepLinkLauncherState();
}

class _DnaDeepLinkLauncherState
    extends ConsumerState<_DnaDeepLinkLauncher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dnaProfileProvider.notifier).reset();
      if (mounted) {
        GoRouter.of(context).go('/loading', extra: widget.username);
      }
    });
  }

  @override
  Widget build(BuildContext context) => const SplashScreen();
}
