import '../models/dna_profile.dart';
import '../services/github_service.dart';
import '../../core/utils/dna_calculator.dart';

class GithubRepository {
  final GithubService _service;

  GithubRepository(this._service);

  Future<DnaProfile> buildDnaProfile(String username) async {
    final user = await _service.fetchUser(username);
    final repos = await _service.fetchRepos(username);

    // Fetch languages for top 10 repos by stars
    final topRepos = (repos..sort((a, b) => b.stars.compareTo(a.stars)))
        .take(10)
        .toList();

    final enriched = await Future.wait(
      topRepos.map((repo) async {
        final langs =
            await _service.fetchRepoLanguages(username, repo.name);
        return repo.copyWithLanguages(langs);
      }),
    );

    return DnaCalculator.calculate(user, enriched);
  }
}
