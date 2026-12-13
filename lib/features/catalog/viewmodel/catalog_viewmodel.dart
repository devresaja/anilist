import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:flutter/foundation.dart';

/// Paged catalogue behind every "Lihat semua" shortcut.
///
/// Two modes share the same paging plumbing:
/// * ranking — `/top/anime`, so the list order really is the MAL rank;
/// * browse  — `/anime` with a sort order, an optional genre filter or query.
class CatalogViewModel extends ChangeNotifier {
  CatalogViewModel(
    this._repository, {
    this.title = '',
    this.subtitle,
    this.ranking = false,
    String initialOrder = 'members',
    this.genres,
    this.query,
  }) : _order = initialOrder;

  final AnimeRepository _repository;
  final String title;
  final String? subtitle;
  final bool ranking;
  final List<int>? genres;
  final String? query;

  static const int pageSize = 24;

  bool _disposed = false;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  List<Anime> _items = const [];
  bool _hasNext = false;
  int _page = 1;
  int _total = 0;
  String _order;

  /// Bumped on every fresh load so a late response from an older sort or page
  /// can never overwrite the current list.
  int _requestToken = 0;

  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  String? get error => _error;
  List<Anime> get items => _items;
  bool get hasNext => _hasNext;
  String get order => _order;

  /// Catalogue size for the header, falling back to what is already loaded.
  int get total => _total > 0 ? _total : _items.length;

  Future<PagedAnime> _fetch(int page) {
    if (ranking) {
      return _repository.topAnime(page: page, limit: pageSize);
    }
    return _repository.search(
      query: query,
      orderBy: _order,
      page: page,
      limit: pageSize,
      genres: genres,
    );
  }

  Future<void> load() async {
    final token = ++_requestToken;
    _loading = true;
    _loadingMore = false;
    _error = null;
    if (!_disposed) notifyListeners();

    try {
      final paged = await _fetch(1);
      if (token != _requestToken) return;
      _items = paged.items;
      _hasNext = paged.pagination.hasNextPage;
      _page = paged.pagination.currentPage < 1
          ? 1
          : paged.pagination.currentPage;
      _total = paged.pagination.total;
    } catch (e) {
      if (token != _requestToken) return;
      _items = const [];
      _hasNext = false;
      _error = e.toString();
    } finally {
      if (token == _requestToken) {
        _loading = false;
        if (!_disposed) notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    if (_loading || _loadingMore || !_hasNext) return;
    final token = _requestToken;
    _loadingMore = true;
    if (!_disposed) notifyListeners();

    try {
      final nextPage = _page + 1;
      final paged = await _fetch(nextPage);
      if (token != _requestToken) return;
      _items = [..._items, ...paged.items];
      _hasNext = paged.pagination.hasNextPage;
      _page = nextPage;
      if (paged.pagination.total > 0) _total = paged.pagination.total;
    } catch (_) {
      // A failed page keeps the list usable; the next scroll retries it.
      if (token != _requestToken) return;
    } finally {
      if (token == _requestToken) {
        _loadingMore = false;
        if (!_disposed) notifyListeners();
      }
    }
  }

  void setOrder(String orderBy) {
    if (ranking || _order == orderBy) return;
    _order = orderBy;
    _items = const [];
    _hasNext = false;
    _page = 1;
    _total = 0;
    load();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
