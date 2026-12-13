import 'package:anilist/data/sources/api_client.dart';

/// Endpoints of https://api.tenrai.org/v1 (Jikan v4 compatible).
class TenraiApi {
  TenraiApi(this._client);

  final ApiClientLike _client;

  /// `/top/anime` already returns the ranking order; sending order_by/sort
  /// flips it (desc returns the lowest scored titles on this API).
  Future<Map<String, dynamic>> topAnime({
    int page = 1,
    int limit = 20,
    String? type,
  }) => _client.get(
    '/top/anime',
    query: {'page': page, 'limit': limit, 'sfw': true, 'type': ?type},
  );

  Future<Map<String, dynamic>> seasonNow({int limit = 20, int page = 1}) =>
      _client.get(
        '/seasons/now',
        query: {'page': page, 'limit': limit, 'sfw': true},
      );

  Future<Map<String, dynamic>> animeFull(int id) =>
      _client.get('/anime/$id/full');

  Future<Map<String, dynamic>> animeEpisodes(int id, {int page = 1}) =>
      _client.get('/anime/$id/episodes', query: {'page': page});

  Future<Map<String, dynamic>> animeEpisodeDetail(int id, int episode) =>
      _client.get('/anime/$id/episodes/$episode');

  Future<Map<String, dynamic>> animeCharacters(int id) =>
      _client.get('/anime/$id/characters');

  Future<Map<String, dynamic>> animeStaff(int id) =>
      _client.get('/anime/$id/staff');

  Future<Map<String, dynamic>> animeThemes(int id) =>
      _client.get('/anime/$id/themes');

  Future<Map<String, dynamic>> animeRelations(int id) =>
      _client.get('/anime/$id/relations');

  Future<Map<String, dynamic>> animeStatistics(int id) =>
      _client.get('/anime/$id/statistics');

  Future<Map<String, dynamic>> animePictures(int id) =>
      _client.get('/anime/$id/pictures');

  Future<Map<String, dynamic>> mangaFull(int id) =>
      _client.get('/manga/$id/full');

  Future<Map<String, dynamic>> animeRecommendations(int id) =>
      _client.get('/anime/$id/recommendations');

  Future<Map<String, dynamic>> animeStreaming(int id) =>
      _client.get('/anime/$id/streaming');

  Future<Map<String, dynamic>> search({
    String? query,
    int page = 1,
    int limit = 20,
    String? type,
    String? status,
    List<int>? genres,
    int? year,
    double? minScore,
    String orderBy = 'members',
  }) => _client.get(
    '/anime',
    query: {
      'q': query,
      'page': page,
      'limit': limit,
      'sfw': true,
      'order_by': orderBy,
      'sort': 'desc',
      'type': ?type,
      'status': ?status,
      if (genres != null && genres.isNotEmpty) 'genres': genres.join(','),
      'year': ?year,
      'min_score': ?minScore,
    },
  );

  Future<Map<String, dynamic>> byGenre(
    int genreId, {
    int page = 1,
    int limit = 24,
  }) => _client.get(
    '/anime',
    query: {
      'genres': '$genreId',
      'page': page,
      'limit': limit,
      'sfw': true,
      'order_by': 'members',
      'sort': 'desc',
    },
  );

  Future<Map<String, dynamic>> genres() => _client.get('/genres/anime');

  Future<Map<String, dynamic>> schedule({
    String? day,
    int page = 1,
    int limit = 100,
  }) => _client.get(
    '/schedules',
    query: {'sfw': true, 'day': ?day, 'page': page, 'limit': limit},
  );

  Future<Map<String, dynamic>> randomAnime() => _client.get('/random/anime');
}
