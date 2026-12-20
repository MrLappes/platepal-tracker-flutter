/// The pressure-free logging streak.
///
/// A day counts when it has at least one entry (a meal or water). Today never
/// breaks the streak: the day is not over. A day the user marked as a rest day
/// is skipped, and up to [graceDaysPerWeek] other days without entries per
/// calendar week are skipped too. Skipped days neither count nor break.
class StreakSummary {
  const StreakSummary({
    required this.days,
    required this.loggedToday,
    required this.loggedThisMonth,
    required this.hasHistory,
  });

  static const empty = StreakSummary(
    days: 0,
    loggedToday: false,
    loggedThisMonth: 0,
    hasHistory: false,
  );

  /// Logged days in the current run.
  final int days;
  final bool loggedToday;

  /// Days with an entry in the current calendar month. Cannot be lost.
  final int loggedThisMonth;

  /// Whether anything was ever logged.
  final bool hasHistory;

  /// There was logging before, but the current run is empty: shown as a
  /// neutral "fresh start", never as a loss.
  bool get isFreshStart => hasHistory && days == 0;

  @override
  bool operator ==(Object other) =>
      other is StreakSummary &&
      other.days == days &&
      other.loggedToday == loggedToday &&
      other.loggedThisMonth == loggedThisMonth &&
      other.hasHistory == hasHistory;

  @override
  int get hashCode =>
      Object.hash(days, loggedToday, loggedThisMonth, hasHistory);

  @override
  String toString() =>
      'StreakSummary(days: $days, loggedToday: $loggedToday, '
      'loggedThisMonth: $loggedThisMonth, hasHistory: $hasHistory)';
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Start of the calendar week containing [day]; [firstDayOfWeek] uses
/// [DateTime.monday]..[DateTime.sunday].
DateTime weekStartOf(DateTime day, int firstDayOfWeek) {
  final offset = (day.weekday - firstDayOfWeek + 7) % 7;
  return DateTime(day.year, day.month, day.day - offset);
}

/// Converts `MaterialLocalizations.firstDayOfWeekIndex` (0 = Sunday) to a
/// [DateTime] weekday.
int weekdayFromMaterialIndex(int index) => index == 0 ? DateTime.sunday : index;

StreakSummary computeStreak({
  required Set<DateTime> loggedDays,
  Set<DateTime> restDays = const {},
  required DateTime today,
  int graceDaysPerWeek = 1,
  int firstDayOfWeek = DateTime.monday,
}) {
  final logged = loggedDays.map(_day).toSet();
  final rest = restDays.map(_day).toSet();
  final now = _day(today);
  final pastLogged = logged.where((d) => !d.isAfter(now));
  if (pastLogged.isEmpty) return StreakSummary.empty;
  final earliest = pastLogged.reduce((a, b) => a.isBefore(b) ? a : b);

  final loggedToday = logged.contains(now);
  var days = loggedToday ? 1 : 0;
  final graceUsed = <DateTime, int>{};
  var cursor = DateTime(now.year, now.month, now.day - 1);
  while (!cursor.isBefore(earliest)) {
    if (logged.contains(cursor)) {
      days++;
    } else if (!rest.contains(cursor)) {
      final week = weekStartOf(cursor, firstDayOfWeek);
      final used = graceUsed[week] ?? 0;
      if (used >= graceDaysPerWeek) break;
      graceUsed[week] = used + 1;
    }
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }

  final loggedThisMonth =
      logged
          .where(
            (d) =>
                d.year == now.year && d.month == now.month && !d.isAfter(now),
          )
          .length;
  return StreakSummary(
    days: days,
    loggedToday: loggedToday,
    loggedThisMonth: loggedThisMonth,
    hasHistory: true,
  );
}
