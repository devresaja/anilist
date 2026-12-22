/// Broadcast schedule helpers.
///
/// Jikan reports a show's slot as an English plural weekday ("Mondays") in
/// `broadcast.day`, with the time in JST. Everything that needs to reason about
/// "today" or print a compact day label goes through here so the two rails and
/// the schedule screen never disagree.
library;

import 'package:easy_localization/easy_localization.dart';

/// Accepts "Mondays", "Monday", "monday" alike.
int? weekdayFromLabel(String? label) {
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

/// 1 = Monday … 7 = Sunday, matching [DateTime.weekday]. Localized through
/// day_1…day_7 so the badges follow the app language.
String shortDay(int weekday) => 'day_${weekday.clamp(1, 7)}'.tr();

/// Short month name, localized (month_1…month_12).
String shortMonth(int month) => 'month_${month.clamp(1, 12)}'.tr();

/// "21:30" → 1290, so entries can be sorted by slot time.
int? minutesOf(String? time) {
  if (time == null) return null;
  final parts = time.trim().split(':');
  if (parts.length < 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return null;
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
  return hour * 60 + minute;
}

/// Weekday right now in Japan, where the broadcast slots are defined.
int jstWeekday() =>
    DateTime.now().toUtc().add(const Duration(hours: 9)).weekday;

/// "Mondays" + "21:30" -> "Sen 21:30". Falls back to "Tayang" when the API has
/// no slot for the title.
String scheduleBadge(String? day, String? time) {
  final weekday = weekdayFromLabel(day);
  final clock = (time ?? '').trim();
  if (weekday == null && clock.isEmpty) return 'schedule_no_slot'.tr();
  return [
    if (weekday != null) shortDay(weekday),
    if (clock.isNotEmpty) clock,
  ].join(' ');
}
