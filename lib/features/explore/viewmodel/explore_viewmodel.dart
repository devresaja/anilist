import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:anilist/shared/utils/weekday.dart';
import 'package:flutter/foundation.dart';

/// Drives the Explore landing page: the genre directory, the season's currently
/// airing catalogue for tile art, and today's real broadcast slots.
class ExploreViewModel extends ChangeNotifier {
  bool _disposed = false;

  ExploreViewModel(this._repository);

  final AnimeRepository _repository;

  bool _loading = true;
  String? _error;
  List<Genre> _genres = const [];
  List<Anime> _airing = const [];
  List<ScheduleEntry> _today = const [];
  int _catalogueTotal = 0;

  bool get loading => _loading;
  String? get error => _error;
  List<Genre> get genres => _genres;
  List<Anime> get airing => _airing;

  /// Today's broadcasts (JST, like the schedule screen), ordered by slot time.
  List<ScheduleEntry> get today => _today;

  /// Real catalogue size from the API pagination, not a sum of genre counts
  /// (a title belongs to several genres, so that sum over-counts badly).
  int get catalogueTotal =>
      _catalogueTotal > 0 ? _catalogueTotal : _airing.length;

  Future<void> load() async {
    _loading = true;
    _error = null;
    if (!_disposed) notifyListeners();
    try {
      final results = await Future.wait<Object?>([
        _repository.genres(),
        _repository.seasonNow(limit: 18),
        _repository.search(limit: 1),
        // A failing schedule must not blank the whole landing page.
        _repository.schedule().catchError((_) => <ScheduleEntry>[]),
      ]);
      _genres = results[0] as List<Genre>;
      _airing = results[1] as List<Anime>;
      _catalogueTotal = (results[2] as PagedAnime).pagination.total;
      _today = _todayOf(results[3] as List<ScheduleEntry>);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> refresh() => load();

  static List<ScheduleEntry> _todayOf(List<ScheduleEntry> entries) {
    final weekday = jstWeekday();
    final today = entries
        .where((entry) => weekdayFromLabel(entry.day) == weekday)
        .toList(growable: false);
    today.sort((a, b) {
      final timeA = minutesOf(a.time) ?? 1 << 30;
      final timeB = minutesOf(b.time) ?? 1 << 30;
      return timeA.compareTo(timeB);
    });
    return today;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
