class Repo {
  final String name;
  final String? description;
  final int stars;
  final int forks;
  final String? language;
  final Map<String, dynamic> languages;
  final String htmlUrl;
  final String updatedAt;

  const Repo({
    required this.name,
    this.description,
    required this.stars,
    required this.forks,
    this.language,
    required this.languages,
    required this.htmlUrl,
    required this.updatedAt,
  });

  factory Repo.fromJson(Map<String, dynamic> json) => Repo(
        name: json['name'] ?? '',
        description: json['description'],
        stars: json['stargazers_count'] ?? 0,
        forks: json['forks_count'] ?? 0,
        language: json['language'],
        languages: {},
        htmlUrl: json['html_url'] ?? '',
        updatedAt: json['updated_at'] ?? '',
      );

  Repo copyWithLanguages(Map<String, dynamic> langs) => Repo(
        name: name,
        description: description,
        stars: stars,
        forks: forks,
        language: language,
        languages: langs,
        htmlUrl: htmlUrl,
        updatedAt: updatedAt,
      );
}
