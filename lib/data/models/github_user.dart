class GithubUser {
  final String login;
  final String name;
  final String? avatarUrl;
  final String? bio;
  final int publicRepos;
  final int followers;
  final int following;
  final String? location;
  final String createdAt;

  const GithubUser({
    required this.login,
    required this.name,
    this.avatarUrl,
    this.bio,
    required this.publicRepos,
    required this.followers,
    required this.following,
    this.location,
    required this.createdAt,
  });

  factory GithubUser.fromJson(Map<String, dynamic> json) => GithubUser(
        login: json['login'] ?? '',
        name: json['name'] ?? json['login'] ?? '',
        avatarUrl: json['avatar_url'],
        bio: json['bio'],
        publicRepos: json['public_repos'] ?? 0,
        followers: json['followers'] ?? 0,
        following: json['following'] ?? 0,
        location: json['location'],
        createdAt: json['created_at'] ?? '',
      );

  int get accountAgeYears {
    if (createdAt.isEmpty) return 0;
    final created = DateTime.tryParse(createdAt);
    if (created == null) return 0;
    return DateTime.now().difference(created).inDays ~/ 365;
  }
}
