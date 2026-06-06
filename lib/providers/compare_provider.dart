import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/dna_profile.dart';
import 'github_provider.dart';

class CompareState {
  final DnaProfile? left;
  final DnaProfile? right;
  final bool loadingRight;
  final String? error;

  const CompareState({
    this.left,
    this.right,
    this.loadingRight = false,
    this.error,
  });

  CompareState copyWith({
    DnaProfile? left,
    DnaProfile? right,
    bool? loadingRight,
    String? error,
    bool clearError = false,
    bool clearRight = false,
  }) =>
      CompareState(
        left: left ?? this.left,
        right: clearRight ? null : (right ?? this.right),
        loadingRight: loadingRight ?? this.loadingRight,
        error: clearError ? null : (error ?? this.error),
      );
}

final compareProvider =
    NotifierProvider<CompareNotifier, CompareState>(CompareNotifier.new);

class CompareNotifier extends Notifier<CompareState> {
  @override
  CompareState build() => const CompareState();

  void setLeft(DnaProfile profile) {
    state = state.copyWith(left: profile, clearRight: true, clearError: true);
  }

  Future<void> fetchRight(String username) async {
    state = state.copyWith(loadingRight: true, clearError: true);
    try {
      final repo = ref.read(githubRepositoryProvider);
      final profile = await repo.buildDnaProfile(username);
      state = state.copyWith(right: profile, loadingRight: false);
    } catch (e) {
      state = state.copyWith(
          loadingRight: false, error: 'User not found or rate-limited.');
    }
  }

  void clear() {
    state = const CompareState();
  }
}
