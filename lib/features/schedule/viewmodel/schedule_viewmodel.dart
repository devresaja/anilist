import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:flutter/foundation.dart';

/// Weekly broadcast plan grouped by weekday.
///
/// The API hands back one flat list; `day` is a plural English weekday
/// ("Mondays", "Tuesdays", …) and `time` is "HH:mm" in JST. Everything the
/// widget needs (the seven-day strip, the label, the per-day lists) is derived
/// here so the screen stays free of date maths.
class ScheduleViewModel extends ChangeNotifier {
  bool _disposed = false;

  ScheduleViewModel(this._repository) : _today = _dateOnly(DateTime.now());

  final AnimeRepository _repository;

  /// First day of the visible week: always today, so the strip never shows a
  /// day that has already passed.
  final DateTime _today;

  bool _loading = true;
  String? _error;
  List<ScheduleEntry> _raw = const [];
  Map<int, List<ScheduleEntry>> _byWeekday = const {};
  int _selectedDayIndex = 0;

  bool get loading => _loading;
  String? get error => _error;
  int get selectedDayIndex => _selectedDayIndex;

  /// Untouched response, kept for the week label and the weekly count.
  List<ScheduleEntry> get raw => _raw;

  /// Entries for every weekday, 1 = Monday … 7 = Sunday, each sorted by time.
  Map<int, List<ScheduleEntry>> get byWeekday => _byWeekday;

  /// The seven days of the strip, today first.
  List<DateTime> get weekDays => List<DateTime>.generate(
    7,
    (i) => _dateOnly(_today.add(Duration(days: i))),
    growable: false,
  );

  List<ScheduleEntry> get dayEntries =>
      _byWeekday[weekDays[_selectedDayIndex].weekday] ?? const [];

  /// Distinct shows airing somewhere in the visible week.
  int get weekCount => _raw.map((e) => e.anime.id).toSet().length;

  /// "7–13 Des 2026" (Indonesian short months).
  String get weekRangeLabel {
    final days = weekDays;
    final start = days.first;
    final end = days.last;
    if (start.month == end.month) {
      return '${start.day}–${end.day} ${_monthName(end.month)} ${end.year}';
    }
    return '${start.day} ${_monthName(start.month)} – '
        '${end.day} ${_monthName(end.month)} ${end.year}';
  }

  String get subtitle =>
      '$weekRangeLabel · JST · $weekCount judul tayang minggu ini';

  /// On today's tab: the entry whose broadcast time is closest to the current
  /// JST clock. Only one card, no matter how many entries a day has.
  ScheduleEntry? get liveEntry {
    if (_selectedDayIndex != 0) return null;
    final entries = dayEntries;
    if (entries.isEmpty) return null;

    final now = _jstNowMinutes();
    ScheduleEntry? best;
    var bestDistance = 1 << 30;
    for (final entry in entries) {
      final minutes = _minutesOf(entry.time);
      if (minutes == null) continue;
      final distance = (minutes - now).abs();
      if (distance < bestDistance) {
        bestDistance = distance;
        best = entry;
      }
    }
    return best;
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    if (!_disposed) notifyListeners();
    try {
      final entries = await _repository.schedule();
      _raw = entries;
      _byWeekday = _groupByWeekday(entries);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  void selectDay(int index) {
    final next = index.clamp(0, 6);
    if (next == _selectedDayIndex) return;
    _selectedDayIndex = next;
    if (!_disposed) notifyListeners();
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static String _monthName(int month) => const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ][month - 1];

  static Map<int, List<ScheduleEntry>> _groupByWeekday(
    List<ScheduleEntry> entries,
  ) {
    final grouped = <int, List<ScheduleEntry>>{};
    for (final entry in entries) {
      final weekday = _weekdayFromLabel(entry.day);
      if (weekday == null) continue;
      (grouped[weekday] ??= <ScheduleEntry>[]).add(entry);
    }
    for (final list in grouped.values) {
      list.sort((a, b) => _sortKey(a.time).compareTo(_sortKey(b.time)));
    }
    return grouped;
  }

  /// Accepts "Mondays", "Monday", "monday" alike.
  static int? _weekdayFromLabel(String? label) {
    if (label == null) return null;
    var key = label.trim().toLowerCase();
    if (key.endsWith('s')) key = key.substring(0, key.length - 1);
    switch (key) {
      case 'monday':
        return DateTime.monday;
      case 'tuesday':
        return DateTime.tuesday;
      case 'wednesday':
        return DateTime.wednesday;
      case 'thursday':
        return DateTime.thursday;
      case 'friday':
        return DateTime.friday;
      case 'saturday':
        return DateTime.saturday;
      case 'sunday':
        return DateTime.sunday;
    }
    return null;
  }

  static int _sortKey(String? time) => _minutesOf(time) ?? 1 << 30;

  /// "21:30" → 1290. Entries without a usable time sort last.
  static int? _minutesOf(String? time) {
    if (time == null) return null;
    final parts = time.trim().split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return hour * 60 + minute;
  }

  /// Broadcast times are JST (UTC+9); the device clock is not.
  static int _jstNowMinutes() {
    final now = DateTime.now().toUtc().add(const Duration(hours: 9));
    return now.hour * 60 + now.minute;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
