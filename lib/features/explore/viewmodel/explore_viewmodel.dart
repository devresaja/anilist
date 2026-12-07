import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:flutter/foundation.dart';

/// Drives the Explore landing page: the genre directory plus the season's
/// currently airing catalogue used for tile art and the episode rail.
class ExploreViewModel extends ChangeNotifier {
  bool _disposed = false;

  ExploreViewModel(this._repository);

  final AnimeRepository _repository;

  bool _loading = true;
  String? _error;
  List<Genre> _genres = const [];
  List<Anime> _airing = const [];
  int _catalogueTotal = 0;

  bool get loading => _loading;
  String? get error => _error;
  List<Genre> get genres => _genres;
  List<Anime> get airing => _airing;

  /// Real catalogue size from the API pagination, not a sum of genre counts
  /// (a title belongs to several genres, so that sum over-counts badly).
  int get catalogueTotal =>
      _catalogueTotal > 0 ? _catalogueTotal : _airing.length;

  /// Airing shows that carry usable art for the episode rail.
  List<Anime> get episodes => _airing.take(10).toList(growable: false);

  Future<void> load() async {
    _loading = true;
    _error = null;
    if (!_disposed) notifyListeners();
    try {
      final results = await Future.wait<Object>([
        _repository.genres(),
        _repository.seasonNow(limit: 18),
        _repository.search(limit: 1),
      ]);
      _genres = results[0] as List<Genre>;
      _airing = results[1] as List<Anime>;
      _catalogueTotal = (results[2] as PagedAnime).pagination.total;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> refresh() => load();

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
