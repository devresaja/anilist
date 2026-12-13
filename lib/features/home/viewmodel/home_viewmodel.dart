import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:anilist/shared/utils/weekday.dart';
import 'package:flutter/foundation.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._repository);

  final AnimeRepository _repository;

  bool _loading = true;
  bool _disposed = false;
  String? _error;
  List<Anime> _airing = const [];
  List<Anime> _top = const [];
  List<ScheduleEntry> _week = const [];
  List<Anime> _heroes = const [];

  bool get loading => _loading;
  String? get error => _error;
  List<Anime> get airing => _airing;
  List<Anime> get top => _top;

  /// The week's broadcast slots, Monday first, ordered by day and time. Real
  /// schedule data — no made-up episode numbers.
  List<ScheduleEntry> get week => _week;

  /// Three random currently-airing shows, re-picked on every load so the hero
  /// is not always the same titles from the top of the list.
  List<Anime> get heroes => _heroes;

  List<Anime> get becauseYouWatch =>
      _top.skip(4).take(10).toList(growable: false);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait<Object?>([
        _repository.seasonNow(limit: 20),
        _repository.topAnime(limit: 20),
        // The schedule is a secondary rail: a failing side request must not
        // take the whole dashboard down.
        _repository.schedule().catchError((_) => <ScheduleEntry>[]),
      ]);
      _airing = results[0] as List<Anime>;
      _top = (results[1] as PagedAnime).items;
      _week = _sortedWeek(results[2] as List<ScheduleEntry>);
      _heroes = _pickHeroes(_airing);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> refresh() => load();

  static List<Anime> _pickHeroes(List<Anime> airing) {
    final pool = [...airing]..shuffle();
    return List<Anime>.unmodifiable(pool.take(3));
  }

  static List<ScheduleEntry> _sortedWeek(List<ScheduleEntry> entries) {
    final start = jstWeekday();
    final list = [...entries];
    list.sort((a, b) {
      final dayA = weekdayFromLabel(a.day);
      final dayB = weekdayFromLabel(b.day);
      // Order from today's slot forward, wrapping to the start of the week, so
      // the rail opens with what is on now rather than yesterday.
      final offsetA = dayA == null ? 7 : (dayA - start) % 7;
      final offsetB = dayB == null ? 7 : (dayB - start) % 7;
      final byDay = offsetA.compareTo(offsetB);
      if (byDay != 0) return byDay;
      final timeA = minutesOf(a.time) ?? 1 << 30;
      final timeB = minutesOf(b.time) ?? 1 << 30;
      return timeA.compareTo(timeB);
    });
    return List<ScheduleEntry>.unmodifiable(list);
  }
}
