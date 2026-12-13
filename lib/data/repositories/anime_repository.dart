import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/models/anime_content.dart';
import 'package:anilist/data/sources/api_client.dart';
import 'package:anilist/data/sources/tenrai_api.dart';
import 'package:easy_localization/easy_localization.dart';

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

  Future<PagedAnime> topAnime({
    int page = 1,
    int limit = 20,
    String? type,
  }) async {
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

  /// The weekly schedule is paginated at 25 per page by default; the rails and
  /// the schedule screen need the whole week, so pages are walked until the
  /// API reports no next page.
  Future<List<ScheduleEntry>> schedule() async {
    final entries = <ScheduleEntry>[];
    var page = 1;
    while (page <= 5) {
      final json = await _api.schedule(page: page, limit: 100);
      final data = (json['data'] as List?) ?? const [];
      entries.addAll(
        data
            .whereType<Map<String, dynamic>>()
            .map(ScheduleEntry.fromJson)
            .where((entry) => entry.anime.id != 0),
      );
      final pagination = json['pagination'] as Map<String, dynamic>?;
      if (pagination?['has_next_page'] != true) break;
      page++;
    }
    return List<ScheduleEntry>.unmodifiable(entries);
  }

  Future<Anime> random() async {
    final json = await _api.randomAnime();
    return Anime.fromJson(json['data'] as Map<String, dynamic>);
  }

  /// Characters are the heaviest payload (One Piece has >1.4k entries), so the
  /// parsed list is kept for the session and reused when the sheet opens.
  final Map<int, List<AnimeCharacter>> _characterCache = {};

  Future<List<AnimeCharacter>> characters(int id) async {
    final cached = _characterCache[id];
    if (cached != null) return cached;

    final json = await _api.animeCharacters(id);
    final list = ((json['data'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(AnimeCharacter.fromJson)
        .where((character) => character.id != 0 && character.name.isNotEmpty)
        .toList();
    list.sort(AnimeCharacter.compare);
    final result = List<AnimeCharacter>.unmodifiable(list);
    _characterCache[id] = result;
    return result;
  }

  Future<List<AnimeStaff>> staff(int id) async {
    final json = await _api.animeStaff(id);
    return List<AnimeStaff>.unmodifiable(
      ((json['data'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AnimeStaff.fromJson)
          .where((person) => person.id != 0 && person.name.isNotEmpty),
    );
  }

  Future<AnimeThemes?> themes(int id) async {
    final json = await _api.animeThemes(id);
    final data = json['data'];
    if (data is! Map<String, dynamic>) return null;
    final themes = AnimeThemes.fromJson(data);
    return themes.isEmpty ? null : themes;
  }

  Future<List<AnimeRelationGroup>> relations(int id) async {
    final json = await _api.animeRelations(id);
    return List<AnimeRelationGroup>.unmodifiable(
      ((json['data'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AnimeRelationGroup.fromJson)
          .where((group) => group.entries.isNotEmpty),
    );
  }

  Future<AnimeStatistics?> statistics(int id) async {
    final json = await _api.animeStatistics(id);
    final data = json['data'];
    if (data is! Map<String, dynamic>) return null;
    final statistics = AnimeStatistics.fromJson(data);
    return statistics.isEmpty ? null : statistics;
  }

  Future<List<AnimePicture>> pictures(int id) async {
    final json = await _api.animePictures(id);
    return List<AnimePicture>.unmodifiable(
      ((json['data'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AnimePicture.fromJson)
          .where((picture) => picture.full.isNotEmpty),
    );
  }

  /// Manga/light-novel payload from `/manga/{id}/full`.
  Future<Manga> manga(int id) async {
    final json = await _api.mangaFull(id);
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException('episode_not_found'.tr(), statusCode: 404);
    }
    return Manga.fromJson(data);
  }

  /// Single episode payload; the catalogue 404s for specials that have no
  /// separate episode entry, so that surfaces as a normal [ApiException].
  Future<AnimeEpisodeDetail> episodeDetail(int animeId, int episode) async {
    final json = await _api.animeEpisodeDetail(animeId, episode);
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException('episode_not_found'.tr(), statusCode: 404);
    }
    return AnimeEpisodeDetail.fromJson(data);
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
