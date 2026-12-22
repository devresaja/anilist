import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:anilist/features/search/model/search_filters.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';

/// State for the search screen: the debounced text query, the active filter
/// selection, the paged result list and the discovery blocks (recent queries,
/// trending, genres) shown while the field is empty.
///
/// Every request carries a token so a slow response for an old query can never
/// overwrite the results of a newer one.
class SearchViewModel extends ChangeNotifier {
  SearchViewModel(this._repository);

  final AnimeRepository _repository;

  static const int _pageSize = 20;
  static const int _maxRecent = 8;

  String _query = '';
  SearchFilters _filters = SearchFilters.none;
  List<Anime> _results = const <Anime>[];
  int _total = 0;
  int _page = 0;
  bool _hasNext = false;
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;
  final List<String> _recentQueries = <String>[];

  List<Anime> _trending = const <Anime>[];
  List<Genre> _genres = const <Genre>[];
  bool _trendingLoading = false;
  String? _discoveryError;
  bool _bootstrapped = false;

  int _token = 0;
  bool _disposed = false;

  String get query => _query;
  SearchFilters get filters => _filters;
  List<Anime> get results => _results;
  int get total => _total;
  int get page => _page;
  bool get hasNext => _hasNext;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  String? get error => _error;
  List<String> get recentQueries => List<String>.unmodifiable(_recentQueries);

  List<Anime> get trending => _trending;
  List<Genre> get genres => _genres;
  bool get trendingLoading => _trendingLoading;
  String? get discoveryError => _discoveryError;

  /// True while the field is empty and no search has been run: the screen then
  /// shows recent queries, trending and genre exploration.
  bool get isDiscovery => _query.isEmpty && _page == 0 && !_loading;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  // Discovery ---------------------------------------------------------------

  /// Loads trending and the genre list once, for the empty state and the sheet.
  Future<void> bootstrap() async {
    if (_bootstrapped) return;
    _bootstrapped = true;
    await Future.wait<void>([_loadTrending(), _loadGenres()]);
  }

  Future<void> _loadTrending() async {
    _trendingLoading = true;
    _discoveryError = null;
    _notify();
    try {
      final paged = await _repository.search(orderBy: 'members', limit: 10);
      if (_disposed) return;
      _trending = paged.items.take(5).toList(growable: false);
    } catch (_) {
      if (_disposed) return;
      _discoveryError = 'search_discovery_error'.tr();
    } finally {
      if (!_disposed) {
        _trendingLoading = false;
        _notify();
      }
    }
  }

  Future<void> _loadGenres() async {
    try {
      final list = await _repository.genres();
      if (_disposed) return;
      _genres = list;
      _notify();
    } catch (_) {
      // Genres are a discovery extra; the screen still works without them.
    }
  }

  /// Retries whichever discovery block failed.
  Future<void> retryDiscovery() async {
    if (_trending.isEmpty) await _loadTrending();
    if (_genres.isEmpty) await _loadGenres();
  }

  // Search ------------------------------------------------------------------

  /// Runs a text search from page 1. Debouncing lives in the view.
  Future<void> searchNow(String q) async {
    final next = q.trim();
    if (next.isNotEmpty) _remember(next);
    _query = next;
    _page = 0;
    _results = const <Anime>[];
    _total = 0;
    _hasNext = false;
    _error = null;
    await _run(page: 1, replace: true);
  }

  /// Applies a filter selection and re-runs the search from page 1. Dropping
  /// every filter with an empty query returns to the discovery state.
  Future<void> applyFilters(SearchFilters filters) async {
    _filters = filters;
    if (!filters.isActive && _query.isEmpty) {
      clear();
      return;
    }
    _page = 0;
    _results = const <Anime>[];
    _total = 0;
    _hasNext = false;
    _error = null;
    await _run(page: 1, replace: true);
  }

  Future<void> loadMore() async {
    if (_loading || _loadingMore || !_hasNext) return;
    await _run(page: _page + 1, replace: false);
  }

  /// Retries after a failure: the next page when results are already on
  /// screen, otherwise a fresh first page.
  Future<void> retry() {
    if (_page > 0 && _results.isNotEmpty) {
      return _run(page: _page + 1, replace: false);
    }
    return _run(page: 1, replace: true);
  }

  /// Empties the field and the results. Filters stay selected so the sheet
  /// still reflects the user's choices.
  void clear() {
    _token++;
    _query = '';
    _page = 0;
    _results = const <Anime>[];
    _total = 0;
    _hasNext = false;
    _error = null;
    _loading = false;
    _loadingMore = false;
    _notify();
  }

  void _remember(String term) {
    _recentQueries.remove(term);
    _recentQueries.insert(0, term);
    if (_recentQueries.length > _maxRecent) {
      _recentQueries.removeRange(_maxRecent, _recentQueries.length);
    }
  }

  Future<void> _run({required int page, required bool replace}) async {
    final token = ++_token;
    if (replace) {
      _loading = true;
      _loadingMore = false;
      _error = null;
      // A search has been attempted: leave the discovery state even if it
      // fails, so the error (and its retry) can be shown.
      _page = page;
    } else {
      _loadingMore = true;
    }
    _notify();

    try {
      final args = _filters.toQueryArgs();
      final paged = await _repository.search(
        query: _query.isEmpty ? null : _query,
        page: page,
        limit: _pageSize,
        type: args['type'] as String?,
        status: args['status'] as String?,
        genres: args['genres'] as List<int>?,
        year: args['year'] as int?,
        minScore: args['minScore'] as double?,
        orderBy: 'score',
      );
      if (token != _token || _disposed) return;
      _page = page;
      _total = paged.pagination.total;
      _hasNext = paged.pagination.hasNextPage;
      _results = replace ? paged.items : <Anime>[..._results, ...paged.items];
      _error = null;
    } catch (_) {
      if (token != _token || _disposed) return;
      _error = 'Pencarian gagal. Periksa koneksi lalu coba lagi.';
      if (!replace) _hasNext = false;
    } finally {
      if (token == _token && !_disposed) {
        _loading = false;
        _loadingMore = false;
        _notify();
      }
    }
  }
}
