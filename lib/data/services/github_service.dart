import 'package:dio/dio.dart';
import '../models/github_user.dart';
import '../models/repo.dart';
import '../../core/constants/api_constants.dart';

class GithubService {
  static const _token = String.fromEnvironment('GITHUB_TOKEN');

  final Dio _dio;

  GithubService()
      : _dio = Dio(BaseOptions(
          baseUrl: ApiConstants.githubBase,
          headers: {
            'Accept': 'application/vnd.github.v3+json',
            if (_token.isNotEmpty) 'Authorization': 'Bearer $_token',
          },
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ));

  bool get hasToken => _token.isNotEmpty;

  Future<GithubUser> fetchUser(String username) async {
    final res = await _dio.get('${ApiConstants.userEndpoint}/$username');
    return GithubUser.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<Repo>> fetchRepos(String username) async {
    final res = await _dio.get(
      '${ApiConstants.userEndpoint}/$username/repos',
      queryParameters: {'per_page': 100, 'sort': 'updated'},
    );
    final list = res.data as List<dynamic>;
    return list.map((e) => Repo.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Map<String, dynamic>> fetchRepoLanguages(
      String owner, String repo) async {
    try {
      final res = await _dio
          .get('${ApiConstants.reposEndpoint}/$owner/$repo/languages');
      return res.data as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }
}
