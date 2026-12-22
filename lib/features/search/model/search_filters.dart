/// Immutable filter selection for the search screen.
///
/// Values mirror the query parameters the repository accepts: `type` is the
/// MAL type (`tv`, `movie`, `ova`, `ona`, `special`), `status` the airing
/// state, `year` the release year, `minScore` a minimum score and `genreIds`
/// a set of MAL genre ids.
class SearchFilters {
  const SearchFilters({
    this.type,
    this.status,
    this.year,
    this.minScore,
    this.genreIds = const <int>[],
  });

  /// Nothing selected — a plain text search.
  static const SearchFilters none = SearchFilters();

  final String? type;
  final String? status;
  final int? year;
  final double? minScore;
  final List<int> genreIds;

  bool get isActive =>
      type != null ||
      status != null ||
      year != null ||
      (minScore ?? 0) > 0 ||
      genreIds.isNotEmpty;

  /// Number of active groups, shown as the badge on the header filter icon.
  int get activeCount {
    var count = 0;
    if (type != null) count++;
    if (status != null) count++;
    if (year != null) count++;
    if ((minScore ?? 0) > 0) count++;
    if (genreIds.isNotEmpty) count++;
    return count;
  }

  static const Object _unset = Object();

  /// `copyWith` that can also clear a value by passing an explicit `null`.
  SearchFilters copyWith({
    Object? type = _unset,
    Object? status = _unset,
    Object? year = _unset,
    Object? minScore = _unset,
    List<int>? genreIds,
  }) {
    return SearchFilters(
      type: identical(type, _unset) ? this.type : type as String?,
      status: identical(status, _unset) ? this.status : status as String?,
      year: identical(year, _unset) ? this.year : year as int?,
      minScore: identical(minScore, _unset)
          ? this.minScore
          : minScore as double?,
      genreIds: genreIds ?? this.genreIds,
    );
  }

  /// Argument map for [AnimeRepository.search]; unset keys stay `null`.
  Map<String, dynamic> toQueryArgs() => <String, dynamic>{
    'type': type,
    'status': status,
    'year': year,
    'minScore': minScore,
    'genres': genreIds.isEmpty ? null : genreIds,
  };
}
