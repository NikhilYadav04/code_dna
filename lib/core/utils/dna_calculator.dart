import '../../data/models/dna_profile.dart';
import '../../data/models/github_user.dart';
import '../../data/models/repo.dart';

class DnaCalculator {
  static DnaProfile calculate(GithubUser user, List<Repo> repos) {
    final langMap = <String, int>{};
    int totalStars = 0;

    for (final repo in repos) {
      totalStars += repo.stars;
      repo.languages.forEach((lang, bytes) {
        langMap[lang] = (langMap[lang] ?? 0) + (bytes as int);
      });
    }

    final sortedLangs = langMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final totalBytes =
        langMap.values.fold(0, (sum, v) => sum + v);

    final languageStats = sortedLangs.take(6).map((e) {
      final pct = totalBytes == 0 ? 0.0 : e.value / totalBytes;
      return LanguageStat(name: e.key, percentage: pct);
    }).toList();

    final bodySize = _calcBodySize(totalStars);
    final heartbeatBpm = _calcHeartbeat(user.publicRepos);
    final auraIntensity = _calcAura(user.followers);
    final dnaStrandCount = repos.length.clamp(3, 12);

    return DnaProfile(
      user: user,
      languageStats: languageStats,
      topRepos: repos,
      totalStars: totalStars,
      bodySize: bodySize,
      heartbeatBpm: heartbeatBpm,
      auraIntensity: auraIntensity,
      dnaStrandCount: dnaStrandCount,
      dominantLanguage: languageStats.isNotEmpty ? languageStats.first.name : 'Unknown',
    );
  }

  static double _calcBodySize(int stars) {
    if (stars == 0) return 0.6;
    if (stars < 10) return 0.7;
    if (stars < 100) return 0.85;
    if (stars < 1000) return 1.0;
    return 1.15;
  }

  static double _calcHeartbeat(int repos) {
    if (repos < 5) return 40.0;
    if (repos < 20) return 60.0;
    if (repos < 50) return 80.0;
    return 100.0;
  }

  static double _calcAura(int followers) {
    if (followers == 0) return 0.2;
    if (followers < 10) return 0.4;
    if (followers < 100) return 0.6;
    if (followers < 1000) return 0.85;
    return 1.0;
  }
}
