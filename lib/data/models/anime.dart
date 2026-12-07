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
      imageUrl: images?['maximum_image_url'] as String? ??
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
        .map((e) => AnimeTag(
              id: (e['mal_id'] as num?)?.toInt() ?? 0,
              name: e['name'] as String? ?? '',
            ))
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

  String get cover => image?.large ?? image?.small ?? '';
  String get thumb => image?.small ?? image?.large ?? '';
  String get backdrop => (trailer?.imageUrl ?? '').isNotEmpty
      ? trailer!.imageUrl!
      : cover;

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

  String get episodeLabel =>
      episodes == null ? 'Ongoing' : '${episodes!} ep';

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
  const PagedAnime({this.items = const [], this.pagination = const Pagination()});
  final List<Anime> items;
  final Pagination pagination;

  factory PagedAnime.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as List?) ?? const [];
    return PagedAnime(
      items: data
          .whereType<Map<String, dynamic>>()
          .map(Anime.fromJson)
          .toList(growable: false),
      pagination: Pagination.fromJson(json['pagination'] as Map<String, dynamic>?),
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
  const ScheduleEntry({
    required this.anime,
    this.time,
    this.day,
    this.episode,
  });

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
