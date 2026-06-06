import 'github_user.dart';
import 'repo.dart';

class LanguageStat {
  final String name;
  final double percentage;

  const LanguageStat({required this.name, required this.percentage});
}

class DnaProfile {
  final GithubUser user;
  final List<LanguageStat> languageStats;
  final List<Repo> topRepos;
  final int totalStars;
  final double bodySize;
  final double heartbeatBpm;
  final double auraIntensity;
  final int dnaStrandCount;
  final String dominantLanguage;

  const DnaProfile({
    required this.user,
    required this.languageStats,
    required this.topRepos,
    required this.totalStars,
    required this.bodySize,
    required this.heartbeatBpm,
    required this.auraIntensity,
    required this.dnaStrandCount,
    required this.dominantLanguage,
  });
}
