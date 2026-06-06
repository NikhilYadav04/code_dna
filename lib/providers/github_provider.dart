import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/dna_profile.dart';
import '../data/repositories/github_repository.dart';
import '../data/services/github_service.dart';

final githubServiceProvider = Provider<GithubService>((_) => GithubService());

final githubRepositoryProvider = Provider<GithubRepository>(
  (ref) => GithubRepository(ref.read(githubServiceProvider)),
);

final dnaProfileProvider =
    AsyncNotifierProvider<DnaProfileNotifier, DnaProfile?>(
        DnaProfileNotifier.new);

class DnaProfileNotifier extends AsyncNotifier<DnaProfile?> {
  @override
  Future<DnaProfile?> build() async => null;

  Future<void> fetchProfile(String username) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(githubRepositoryProvider);
      return repo.buildDnaProfile(username);
    });
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}
