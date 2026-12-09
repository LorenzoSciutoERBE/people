import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../../../../core/config/app_config.dart';
import '../../../../shared/domain/social_profile_link.dart';
import '../../domain/entities/talent_query.dart';
import '../../domain/failures/scouting_failure.dart';
import '../models/github_talent_model.dart';
import '../models/github_talent_page_model.dart';
import '../models/github_user_search_model.dart';

class GitHubTalentRemoteDataSource {
  const GitHubTalentRemoteDataSource({
    required this.client,
    required this.apiBaseUrl,
    this.requestTimeout = const Duration(seconds: 15),
    this.searchTimeout = const Duration(seconds: 30),
  });

  static const int pageSize = 12;
  static const int _searchResultLimit = 1000;

  final http.Client client;
  final String apiBaseUrl;
  final Duration requestTimeout;
  final Duration searchTimeout;

  Future<GitHubTalentPageModel> search(
    TalentQuery query, {
    required String accessToken,
    required int page,
  }) {
    if (page < 1) {
      throw const ScoutingFailure(ScoutingFailureReason.invalidResponse);
    }
    return _search(query, accessToken: accessToken, page: page).timeout(
      searchTimeout,
      onTimeout: () =>
          throw const ScoutingFailure(ScoutingFailureReason.requestTimedOut),
    );
  }

  Future<GitHubTalentPageModel> _search(
    TalentQuery query, {
    required String accessToken,
    required int page,
  }) async {
    final searchUri = _apiUri('search/users').replace(
      queryParameters: <String, String>{
        'q': query.toGitHubQuery(),
        'per_page': '$pageSize',
        'page': '$page',
      },
    );
    final response = await _get(searchUri, accessToken);
    _validateResponse(response);

    late final GitHubUserSearchModel searchResults;
    try {
      searchResults = GitHubUserSearchModel.fromJson(response.body);
    } on FormatException {
      throw const ScoutingFailure(ScoutingFailureReason.invalidResponse);
    }

    final talents = await Future.wait(
      searchResults.logins.map(
        (login) => _loadTalent(
          login,
          accessToken,
          requireLinkedIn: query.requireLinkedIn,
        ),
      ),
    );
    return GitHubTalentPageModel(
      talents: query.requireLinkedIn
          ? talents
                .where(
                  (talent) => talent.socialLinks.any((link) => link.isLinkedIn),
                )
                .toList(growable: false)
          : talents,
      totalCount: searchResults.totalCount,
      hasMore:
          searchResults.logins.isNotEmpty &&
          page * pageSize < min(searchResults.totalCount, _searchResultLimit),
    );
  }

  Future<GitHubTalentModel> _loadTalent(
    String login,
    String accessToken, {
    required bool requireLinkedIn,
  }) async {
    final encodedLogin = Uri.encodeComponent(login);
    final responses = await Future.wait(<Future<http.Response?>>[
      _get(_apiUri('users/$encodedLogin'), accessToken),
      _get(
        _apiUri('users/$encodedLogin/repos').replace(
          queryParameters: const <String, String>{
            'per_page': '100',
            'sort': 'updated',
          },
        ),
        accessToken,
      ),
      _loadSocialAccounts(
        _apiUri('users/$encodedLogin/social_accounts'),
        accessToken,
        strict: requireLinkedIn,
      ),
    ]);
    final profileResponse = responses[0]!;
    final repositoriesResponse = responses[1]!;
    _validateResponse(profileResponse);
    _validateResponse(repositoriesResponse);

    try {
      return GitHubTalentModel.fromJson(
        profileResponse.body,
        repositoriesResponse.body,
        socialLinks: _parseSocialAccounts(
          responses[2],
          strict: requireLinkedIn,
        ),
      );
    } on FormatException {
      throw const ScoutingFailure(ScoutingFailureReason.invalidResponse);
    }
  }

  Future<http.Response?> _loadSocialAccounts(
    Uri uri,
    String accessToken, {
    required bool strict,
  }) async {
    try {
      final response = await _get(uri, accessToken);
      _validateResponse(response);
      return response;
    } on ScoutingFailure {
      if (strict) rethrow;
    } on http.ClientException {
      if (strict) rethrow;
    } on SocketException {
      if (strict) rethrow;
    }
    return null;
  }

  List<SocialProfileLink> _parseSocialAccounts(
    http.Response? response, {
    required bool strict,
  }) {
    if (response == null) return const [];
    try {
      final Object? accounts = jsonDecode(response.body);
      if (accounts is! List<Object?>) {
        throw const FormatException(
          'GitHub social accounts response is invalid.',
        );
      }
      return [
        for (final account in accounts)
          if (account is Map<String, Object?>)
            if (SocialProfileLink.tryParse(account['url']) case final link?)
              link,
      ];
    } on FormatException {
      if (strict) rethrow;
      return const [];
    }
  }

  Uri _apiUri(String path) => AppConfig.resolveGitHubApiUri(apiBaseUrl, path);

  Future<http.Response> _get(Uri uri, String accessToken) async {
    try {
      return await client
          .get(uri, headers: AppConfig.githubApiHeaders(accessToken))
          .timeout(requestTimeout);
    } on TimeoutException {
      throw const ScoutingFailure(ScoutingFailureReason.requestTimedOut);
    }
  }

  void _validateResponse(http.Response response) {
    if (response.statusCode == HttpStatus.unauthorized) {
      throw const ScoutingFailure(ScoutingFailureReason.authenticationRequired);
    }
    final responseMessage = response.body.toLowerCase();
    if (response.statusCode == HttpStatus.tooManyRequests ||
        (response.statusCode == HttpStatus.forbidden &&
            (response.headers['x-ratelimit-remaining'] == '0' ||
                responseMessage.contains('rate limit') ||
                responseMessage.contains('abuse detection')))) {
      throw const ScoutingFailure(ScoutingFailureReason.rateLimitExceeded);
    }
    if (response.statusCode != HttpStatus.ok) {
      throw const ScoutingFailure(ScoutingFailureReason.service);
    }
  }
}
