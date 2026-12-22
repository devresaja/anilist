/// Content blocks that live behind their own endpoints and are loaded after the
/// core detail payload (characters, staff, themes, relations, statistics,
/// pictures).
library;

String? _pickImage(Map<String, dynamic>? json, {String key = 'image_url'}) {
  final jpg = json?['jpg'] as Map<String, dynamic>?;
  final webp = json?['webp'] as Map<String, dynamic>?;
  final fromJpg = jpg?[key] as String?;
  if (fromJpg != null && fromJpg.isNotEmpty) return fromJpg;
  final fromWebp = webp?[key] as String?;
  if (fromWebp != null && fromWebp.isNotEmpty) return fromWebp;
  return null;
}

class CharacterVoiceActor {
  const CharacterVoiceActor({
    required this.id,
    required this.name,
    this.imageUrl,
    this.language,
  });

  final int id;
  final String name;
  final String? imageUrl;
  final String? language;

  factory CharacterVoiceActor.fromJson(Map<String, dynamic> json) {
    final person = json['person'] as Map<String, dynamic>?;
    return CharacterVoiceActor(
      id: (person?['mal_id'] as num?)?.toInt() ?? 0,
      name: (person?['name'] as String?)?.trim() ?? '',
      imageUrl: _pickImage(person?['images'] as Map<String, dynamic>?),
      language: (json['language'] as String?)?.trim(),
    );
  }
}

class AnimeCharacter {
  const AnimeCharacter({
    required this.id,
    required this.name,
    this.imageUrl,
    this.role = '',
    this.favorites = 0,
    this.voiceActors = const [],
  });

  final int id;
  final String name;
  final String? imageUrl;
  final String role;
  final int favorites;
  final List<CharacterVoiceActor> voiceActors;

  bool get isMain => role.toLowerCase() == 'main';

  /// Japanese actor first, then the rest; the card only has room for one.
  CharacterVoiceActor? get primaryVoiceActor {
    for (final actor in voiceActors) {
      if ((actor.language ?? '').toLowerCase() == 'japanese') return actor;
    }
    return voiceActors.isEmpty ? null : voiceActors.first;
  }

  factory AnimeCharacter.fromJson(Map<String, dynamic> json) {
    final character = json['character'] as Map<String, dynamic>?;
    final actors = ((json['voice_actors'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(CharacterVoiceActor.fromJson)
        .where((actor) => actor.name.isNotEmpty)
        .toList(growable: false);

    return AnimeCharacter(
      id: (character?['mal_id'] as num?)?.toInt() ?? 0,
      name: (character?['name'] as String?)?.trim() ?? '',
      imageUrl: _pickImage(character?['images'] as Map<String, dynamic>?),
      role: (json['role'] as String?)?.trim() ?? '',
      favorites: (json['favorites'] as num?)?.toInt() ?? 0,
      voiceActors: actors,
    );
  }

  /// Main characters first, then by favourites — the order the rails use.
  static int compare(AnimeCharacter a, AnimeCharacter b) {
    if (a.isMain != b.isMain) return a.isMain ? -1 : 1;
    return b.favorites.compareTo(a.favorites);
  }
}

class AnimeThemes {
  const AnimeThemes({this.openings = const [], this.endings = const []});

  final List<String> openings;
  final List<String> endings;

  bool get isEmpty => openings.isEmpty && endings.isEmpty;

  static AnimeThemes fromJson(Map<String, dynamic>? json) {
    List<String> read(String key) => ((json?[key] as List?) ?? const [])
        .whereType<String>()
        .toList(growable: false);
    return AnimeThemes(openings: read('openings'), endings: read('endings'));
  }
}

class RelatedEntry {
  const RelatedEntry({
    required this.id,
    required this.name,
    required this.type,
    this.mediaType,
    this.imageUrl,
    this.url,
  });

  final int id;
  final String name;

  /// `anime`, `manga`, …
  final String type;
  final String? mediaType;
  final String? imageUrl;
  final String? url;

  bool get isAnime => type.toLowerCase() == 'anime';

  factory RelatedEntry.fromJson(Map<String, dynamic> json) => RelatedEntry(
    id: (json['mal_id'] as num?)?.toInt() ?? 0,
    name: (json['name'] as String?)?.trim() ?? '',
    type: (json['type'] as String?)?.trim() ?? '',
    mediaType: (json['media_type'] as String?)?.trim(),
    imageUrl: _pickImage(
      json['images'] as Map<String, dynamic>?,
      key: 'large_image_url',
    ),
    url: (json['url'] as String?)?.trim(),
  );
}

class AnimeRelationGroup {
  const AnimeRelationGroup({required this.relation, this.entries = const []});

  final String relation;
  final List<RelatedEntry> entries;

  factory AnimeRelationGroup.fromJson(Map<String, dynamic> json) =>
      AnimeRelationGroup(
        relation: (json['relation'] as String?)?.trim() ?? '',
        entries: ((json['entry'] as List?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(RelatedEntry.fromJson)
            .where((entry) => entry.id != 0 && entry.name.isNotEmpty)
            .toList(growable: false),
      );
}

class AnimePicture {
  const AnimePicture({this.smallUrl, this.largeUrl});

  final String? smallUrl;
  final String? largeUrl;

  String get full => largeUrl ?? smallUrl ?? '';

  factory AnimePicture.fromJson(Map<String, dynamic> json) {
    final images = json['jpg'] as Map<String, dynamic>?;
    return AnimePicture(
      smallUrl: _pickImage(
        images == null ? null : {'jpg': images},
        key: 'small_image_url',
      ),
      largeUrl: _pickImage(
        images == null ? null : {'jpg': images},
        key: 'large_image_url',
      ),
    );
  }
}

/// Manga / light novel from `/manga/{id}/full` (relations of an anime).
class Manga {
  const Manga({
    required this.id,
    required this.title,
    this.titleEnglish,
    this.type,
    this.chapters,
    this.volumes,
    this.status,
    this.score,
    this.rank,
    this.members,
    this.favorites,
    this.published,
    this.synopsis,
    this.imageUrl,
    this.url,
    this.genres = const [],
    this.authors = const [],
    this.serializations = const [],
  });

  final int id;
  final String title;
  final String? titleEnglish;
  final String? type;
  final int? chapters;
  final int? volumes;
  final String? status;
  final double? score;
  final int? rank;
  final int? members;
  final int? favorites;
  final String? published;
  final String? synopsis;
  final String? imageUrl;
  final String? url;
  final List<String> genres;
  final List<String> authors;
  final List<String> serializations;

  String get metaLine {
    return [
      if ((type ?? '').isNotEmpty) type!,
      if (chapters != null) '$chapters ch',
      if (volumes != null) '$volumes vol',
      if ((status ?? '').isNotEmpty) status!,
    ].join(' · ');
  }

  factory Manga.fromJson(Map<String, dynamic> json) {
    List<String> names(dynamic value) => ((value as List?) ?? const [])
        .whereType<Map>()
        .map((entry) => (entry['name'] as String?)?.trim() ?? '')
        .where((name) => name.isNotEmpty)
        .toList(growable: false);

    return Manga(
      id: (json['mal_id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?)?.trim() ?? 'Untitled',
      titleEnglish: (json['title_english'] as String?)?.trim(),
      type: (json['type'] as String?)?.trim(),
      chapters: (json['chapters'] as num?)?.toInt(),
      volumes: (json['volumes'] as num?)?.toInt(),
      status: (json['status'] as String?)?.trim(),
      score: (json['score'] as num?)?.toDouble(),
      rank: (json['rank'] as num?)?.toInt(),
      members: (json['members'] as num?)?.toInt(),
      favorites: (json['favorites'] as num?)?.toInt(),
      published:
          ((json['published'] as Map<String, dynamic>?)?['string'] as String?)
              ?.trim(),
      synopsis: (json['synopsis'] as String?)?.trim(),
      imageUrl: _pickImage(
        json['images'] as Map<String, dynamic>?,
        key: 'large_image_url',
      ),
      url: (json['url'] as String?)?.trim(),
      genres: names(json['genres']),
      authors: names(json['authors']),
      serializations: names(json['serializations']),
    );
  }
}
