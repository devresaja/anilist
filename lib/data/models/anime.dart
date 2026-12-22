/// Lean catalogue models mapped from the Tenrai API (Jikan v4 schema).
library;

class AnimeImage {
  const AnimeImage({this.small, this.large});

  final String? small;
  final String? large;

  static AnimeImage? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final jpg = json['jpg'] as Map<String, dynamic>?;
    final webp = json['webp'] as Map<String, dynamic>?;
    String? pick(String key) {
      // MAL serves .webp that some decoders dislike; prefer the jpg variants.
      final fromJpg = jpg?[key] as String?;
      if (fromJpg != null && fromJpg.isNotEmpty) return fromJpg;
      return webp?[key] as String?;
    }

    return AnimeImage(
      small: pick('image_url') ?? pick('small_image_url'),
      large: pick('large_image_url') ?? pick('image_url'),
    );
  }
}

class AnimeTrailer {
  const AnimeTrailer({this.youtubeId, this.url, this.imageUrl});

  final String? youtubeId;
  final String? url;
  final String? imageUrl;

  bool get hasVideo => (youtubeId ?? '').isNotEmpty;

  static AnimeTrailer? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final images = json['images'] as Map<String, dynamic>?;
    return AnimeTrailer(
      youtubeId: json['youtube_id'] as String?,
      url: json['url'] as String?,
      imageUrl:
          images?['maximum_image_url'] as String? ??
          images?['large_image_url'] as String?,
    );
  }
}

class AnimeTag {
  const AnimeTag({required this.id, required this.name});
  final int id;
  final String name;

  static List<AnimeTag> listFrom(dynamic json) {
    if (json is! List) return const [];
    return json
        .whereType<Map>()
        .map(
          (e) => AnimeTag(
            id: (e['mal_id'] as num?)?.toInt() ?? 0,
            name: e['name'] as String? ?? '',
          ),
        )
        .where((e) => e.name.isNotEmpty)
        .toList();
  }
}

class Anime {
  const Anime({
    required this.id,
    required this.title,
    this.titleEnglish,
    this.titleJapanese,
    this.type,
    this.episodes,
    this.status,
    this.duration,
    this.score,
    this.rank,
    this.members,
    this.year,
    this.season,
    this.synopsis,
    this.image,
    this.trailer,
    this.genres = const [],
    this.studios = const [],
    this.source,
    this.rating,
    this.airedRange,
    this.broadcast,
    this.favorites,
    this.scoredBy,
    this.popularity,
  });

  final int id;
  final String title;
  final String? titleEnglish;
  final String? titleJapanese;
  final String? type;
  final int? episodes;
  final String? status;
  final String? duration;
  final double? score;
  final int? rank;
  final int? members;
  final int? year;
  final String? season;
  final String? synopsis;
  final AnimeImage? image;
  final AnimeTrailer? trailer;
  final List<AnimeTag> genres;
  final List<AnimeTag> studios;

  /// Extra catalogue metadata from `/anime/{id}/full` used by the detail page.
  final String? source;
  final String? rating;
  final String? airedRange;
  final String? broadcast;
  final int? favorites;
  final int? scoredBy;
  final int? popularity;

  String get cover => image?.large ?? image?.small ?? '';
  String get thumb => image?.small ?? image?.large ?? '';
  String get backdrop =>
      (trailer?.imageUrl ?? '').isNotEmpty ? trailer!.imageUrl! : cover;

  /// YouTube only serves `maxresdefault.jpg` for HD trailers; the hq variant
  /// always exists for a valid id, so it is the safety net for the hero art.
  String? get backdropFallback {
    final id = trailer?.youtubeId;
    if (id == null || id.isEmpty) return null;
    return 'https://img.youtube.com/vi/$id/hqdefault.jpg';
  }

  String get membersLabel {
    final total = members;
    if (total == null || total <= 0) return '—';
    if (total >= 1000000) return '${(total / 1000000).toStringAsFixed(1)}M';
    if (total >= 1000) return '${(total / 1000).round()}k';
    return '$total';
  }

  bool get isAiring => (status ?? '').toLowerCase().contains('airing');

  String get metaLine {
    final parts = <String>[
      if (year != null) '$year',
      if ((type ?? '').isNotEmpty) type!,
      if (episodes != null) '$episodes ep',
    ];
    return parts.join(' · ');
  }

  String get episodeLabel => episodes == null ? 'Ongoing' : '${episodes!} ep';

  factory Anime.fromJson(Map<String, dynamic> json) {
    return Anime(
      id: (json['mal_id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?)?.trim() ?? 'Untitled',
      titleEnglish: json['title_english'] as String?,
      titleJapanese: json['title_japanese'] as String?,
      type: json['type'] as String?,
      episodes: (json['episodes'] as num?)?.toInt(),
      status: json['status'] as String?,
      duration: json['duration'] as String?,
      score: (json['score'] as num?)?.toDouble(),
      rank: (json['rank'] as num?)?.toInt(),
      members: (json['members'] as num?)?.toInt(),
      year: (json['year'] as num?)?.toInt(),
      season: json['season'] as String?,
      synopsis: (json['synopsis'] as String?)?.trim(),
      image: AnimeImage.fromJson(json['images'] as Map<String, dynamic>?),
      trailer: AnimeTrailer.fromJson(json['trailer'] as Map<String, dynamic>?),
      genres: AnimeTag.listFrom(json['genres']),
      studios: AnimeTag.listFrom(json['studios']),
      source: (json['source'] as String?)?.trim(),
      rating: (json['rating'] as String?)?.trim(),
      airedRange:
          ((json['aired'] as Map<String, dynamic>?)?['string'] as String?)
              ?.trim(),
      broadcast:
          ((json['broadcast'] as Map<String, dynamic>?)?['string'] as String?)
              ?.trim(),
      favorites: (json['favorites'] as num?)?.toInt(),
      scoredBy: (json['scored_by'] as num?)?.toInt(),
      popularity: (json['popularity'] as num?)?.toInt(),
    );
  }
}

class AnimeEpisode {
  const AnimeEpisode({
    required this.number,
    required this.title,
    this.aired,
    this.filler = false,
  });

  final int number;
  final String title;
  final String? aired;
  final bool filler;

  factory AnimeEpisode.fromJson(Map<String, dynamic> json) => AnimeEpisode(
    number: (json['mal_id'] as num?)?.toInt() ?? 0,
    title: (json['title'] as String?)?.trim().isNotEmpty == true
        ? json['title'] as String
        : 'Episode ${json['mal_id']}',
    aired: json['aired'] as String?,
    filler: json['filler'] as bool? ?? false,
  );
}

/// A single episode as returned by `/anime/{id}/episodes/{episode}`.
///
/// Richer than the list row: it also carries a synopsis, an artwork still,
/// a runtime (seconds) and a per-episode score.
class AnimeEpisodeDetail {
  const AnimeEpisodeDetail({
    required this.number,
    required this.title,
    this.titleJapanese,
    this.titleRomanji,
    this.synopsis,
    this.aired,
    this.durationSeconds,
    this.score,
    this.filler = false,
    this.recap = false,
    this.imageUrl,
    this.url,
  });

  final int number;
  final String title;
  final String? titleJapanese;
  final String? titleRomanji;
  final String? synopsis;
  final String? aired;
  final int? durationSeconds;
  final double? score;
  final bool filler;
  final bool recap;
  final String? imageUrl;
  final String? url;

  /// `1477` -> `24m`. Anything shorter than a minute is rounded up.
  String? get durationLabel {
    final seconds = durationSeconds;
    if (seconds == null || seconds <= 0) return null;
    final minutes = (seconds / 60).round();
    return minutes < 1 ? '<1m' : '${minutes}m';
  }

  factory AnimeEpisodeDetail.fromJson(Map<String, dynamic> json) {
    final images = json['images'] as Map<String, dynamic>?;
    final jpg = images?['jpg'] as Map<String, dynamic>?;
    final webp = images?['webp'] as Map<String, dynamic>?;
    final image = (jpg?['image_url'] as String?)?.isNotEmpty == true
        ? jpg!['image_url'] as String?
        : webp?['image_url'] as String?;

    return AnimeEpisodeDetail(
      number: (json['mal_id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?)?.trim().isNotEmpty == true
          ? (json['title'] as String).trim()
          : 'Episode ${json['mal_id']}',
      titleJapanese: (json['title_japanese'] as String?)?.trim(),
      titleRomanji: (json['title_romanji'] as String?)?.trim(),
      synopsis: (json['synopsis'] as String?)?.trim(),
      aired: json['aired'] as String?,
      durationSeconds: (json['duration'] as num?)?.toInt(),
      score: (json['score'] as num?)?.toDouble(),
      filler: json['filler'] as bool? ?? false,
      recap: json['recap'] as bool? ?? false,
      imageUrl: image,
      url: json['url'] as String?,
    );
  }
}

class StreamLink {
  const StreamLink({required this.name, required this.url});
  final String name;
  final String url;

  factory StreamLink.fromJson(Map<String, dynamic> json) => StreamLink(
    name: json['name'] as String? ?? 'Official',
    url: json['url'] as String? ?? '',
  );
}

class Pagination {
  const Pagination({
    this.hasNextPage = false,
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
  });

  final bool hasNextPage;
  final int currentPage;
  final int lastPage;
  final int total;

  factory Pagination.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const Pagination();
    final items = json['items'] as Map<String, dynamic>?;
    return Pagination(
      hasNextPage: json['has_next_page'] as bool? ?? false,
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (json['last_visible_page'] as num?)?.toInt() ?? 1,
      total: (items?['total'] as num?)?.toInt() ?? 0,
    );
  }
}

class PagedAnime {
  const PagedAnime({
    this.items = const [],
    this.pagination = const Pagination(),
  });
  final List<Anime> items;
  final Pagination pagination;

  factory PagedAnime.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as List?) ?? const [];
    return PagedAnime(
      items: data
          .whereType<Map<String, dynamic>>()
          .map(Anime.fromJson)
          .toList(growable: false),
      pagination: Pagination.fromJson(
        json['pagination'] as Map<String, dynamic>?,
      ),
    );
  }
}

class Genre {
  const Genre({required this.id, required this.name, this.count = 0});
  final int id;
  final String name;
  final int count;

  factory Genre.fromJson(Map<String, dynamic> json) => Genre(
    id: (json['mal_id'] as num?)?.toInt() ?? 0,
    name: json['name'] as String? ?? '',
    count: (json['count'] as num?)?.toInt() ?? 0,
  );
}

class ScheduleEntry {
  const ScheduleEntry({required this.anime, this.time, this.day, this.episode});

  final Anime anime;
  final String? time;
  final String? day;
  final int? episode;

  factory ScheduleEntry.fromJson(Map<String, dynamic> json) {
    final broadcast = json['broadcast'] as Map<String, dynamic>?;
    return ScheduleEntry(
      anime: Anime.fromJson(json),
      time: broadcast?['time'] as String?,
      day: broadcast?['day'] as String?,
      episode: (json['episodes'] as num?)?.toInt(),
    );
  }
}
