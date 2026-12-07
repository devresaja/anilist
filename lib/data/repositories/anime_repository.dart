import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/sources/api_client.dart';
import 'package:anilist/data/sources/tenrai_api.dart';

class AnimeDetailBundle {
  const AnimeDetailBundle({
    required this.anime,
    this.episodes = const [],
    this.recommendations = const [],
    this.streams = const [],
  });

  final Anime anime;
  final List<AnimeEpisode> episodes;
  final List<Anime> recommendations;
  final List<StreamLink> streams;
}

class AnimeRepository {
  AnimeRepository({TenraiApi? api}) : _api = api ?? TenraiApi(ApiClient());

  final TenraiApi _api;

  Future<PagedAnime> topAnime({int page = 1, int limit = 20, String? type}) async {
    final json = await _api.topAnime(page: page, limit: limit, type: type);
    return PagedAnime.fromJson(json);
  }

  Future<List<Anime>> seasonNow({int limit = 20}) async {
    final json = await _api.seasonNow(limit: limit);
    return PagedAnime.fromJson(json).items;
  }

  Future<PagedAnime> search({
    String? query,
    int page = 1,
    int limit = 20,
    String? type,
    String? status,
    List<int>? genres,
    int? year,
    double? minScore,
    String orderBy = 'members',
  }) async {
    final json = await _api.search(
      query: query,
      page: page,
      limit: limit,
      type: type,
      status: status,
      genres: genres,
      year: year,
      minScore: minScore,
      orderBy: orderBy,
    );
    return PagedAnime.fromJson(json);
  }

  Future<PagedAnime> byGenre(int genreId, {int page = 1}) async {
    final json = await _api.byGenre(genreId, page: page);
    return PagedAnime.fromJson(json);
  }

  /// Genre chips and filters are shown in a SFW app, so the explicit
  /// classifications are dropped here too (matching the `sfw` query flag).
  static const _explicitGenres = {'Hentai', 'Erotica'};

  Future<List<Genre>> genres() async {
    final json = await _api.genres();
    final data = (json['data'] as List?) ?? const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(Genre.fromJson)
        .where((g) => g.name.isNotEmpty && !_explicitGenres.contains(g.name))
        .toList(growable: false);
  }

  Future<List<ScheduleEntry>> schedule() async {
    final json = await _api.schedule();
    final data = (json['data'] as List?) ?? const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(ScheduleEntry.fromJson)
        .where((e) => e.anime.id != 0)
        .toList(growable: false);
  }

  Future<Anime> random() async {
    final json = await _api.randomAnime();
    return Anime.fromJson(json['data'] as Map<String, dynamic>);
  }

  /// One request per resource, fired together; a failing side request must not
  /// take the whole detail screen down, so each is guarded separately.
  Future<AnimeDetailBundle> detail(int id) async {
    final results = await Future.wait<Object?>([
      _api.animeFull(id),
      _api.animeEpisodes(id).catchError((_) => <String, dynamic>{}),
      _api.animeRecommendations(id).catchError((_) => <String, dynamic>{}),
      _api.animeStreaming(id).catchError((_) => <String, dynamic>{}),
    ]);

    final full = results[0] as Map<String, dynamic>;
    final anime = Anime.fromJson(full['data'] as Map<String, dynamic>);

    final episodesJson = results[1] as Map<String, dynamic>;
    final episodes = ((episodesJson['data'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(AnimeEpisode.fromJson)
        .toList(growable: false);

    final recJson = results[2] as Map<String, dynamic>;
    final recommendations = ((recJson['data'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((e) => e['entry'])
        .whereType<Map<String, dynamic>>()
        .map(Anime.fromJson)
        .toList(growable: false);

    final streamJson = results[3] as Map<String, dynamic>;
    final streams = ((streamJson['data'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(StreamLink.fromJson)
        .where((s) => s.url.isNotEmpty)
        .toList(growable: false);

    return AnimeDetailBundle(
      anime: anime,
      episodes: episodes,
      recommendations: recommendations,
      streams: streams,
    );
  }
}
