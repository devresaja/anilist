import 'package:anilist/data/sources/api_client.dart';

/// Endpoints of https://api.tenrai.org/v1 (Jikan v4 compatible).
class TenraiApi {
  TenraiApi(this._client);

  final ApiClientLike _client;

  Future<Map<String, dynamic>> topAnime({
    int page = 1,
    int limit = 20,
    String? type,
    String orderBy = 'score',
  }) =>
      _client.get('/top/anime', query: {
        'page': page,
        'limit': limit,
        'sfw': true,
        if (type != null) 'type': type,
        'order_by': orderBy,
        'sort': 'desc',
      });

  Future<Map<String, dynamic>> seasonNow({int limit = 20, int page = 1}) =>
      _client.get('/seasons/now', query: {'page': page, 'limit': limit, 'sfw': true});

  Future<Map<String, dynamic>> animeFull(int id) => _client.get('/anime/$id/full');

  Future<Map<String, dynamic>> animeEpisodes(int id, {int page = 1}) =>
      _client.get('/anime/$id/episodes', query: {'page': page});

  Future<Map<String, dynamic>> animeCharacters(int id) =>
      _client.get('/anime/$id/characters');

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
  }) =>
      _client.get('/anime', query: {
        'q': query,
        'page': page,
        'limit': limit,
        'sfw': true,
        'order_by': orderBy,
        'sort': 'desc',
        if (type != null) 'type': type,
        if (status != null) 'status': status,
        if (genres != null && genres.isNotEmpty) 'genres': genres.join(','),
        if (year != null) 'year': year,
        if (minScore != null) 'min_score': minScore,
      });

  Future<Map<String, dynamic>> byGenre(int genreId, {int page = 1, int limit = 24}) =>
      _client.get('/anime', query: {
        'genres': '$genreId',
        'page': page,
        'limit': limit,
        'sfw': true,
        'order_by': 'members',
        'sort': 'desc',
      });

  Future<Map<String, dynamic>> genres() => _client.get('/genres/anime');

  Future<Map<String, dynamic>> schedule({String? day}) =>
      _client.get('/schedules', query: {
        'sfw': true,
        if (day != null) 'day': day,
      });

  Future<Map<String, dynamic>> randomAnime() => _client.get('/random/anime');
}
