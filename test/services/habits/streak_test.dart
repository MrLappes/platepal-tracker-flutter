import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/services/habits/streak.dart';

DateTime d(int month, int day) => DateTime(2026, month, day);

/// Days [from]..[to] of December 2026, inclusive.
Set<DateTime> dec(int from, int to) => {
  for (var day = from; day <= to; day++) d(12, day),
};

void main() {
  // 2026-12-16 is a Wednesday.
  final today = d(12, 16);

  test('nothing logged gives an empty summary without a fresh start', () {
    final s = computeStreak(loggedDays: {}, today: today);
    expect(s, StreakSummary.empty);
    expect(s.isFreshStart, isFalse);
  });

  test('counts consecutive logged days up to today', () {
    final s = computeStreak(loggedDays: dec(10, 16), today: today);
    expect(s.days, 7);
    expect(s.loggedToday, isTrue);
  });

  test('today without an entry yet does not break the streak', () {
    final s = computeStreak(
      loggedDays: dec(10, 15),
      today: today,
      graceDaysPerWeek: 0,
    );
    expect(s.days, 6);
    expect(s.loggedToday, isFalse);
  });

  test('one grace day per week bridges a single gap', () {
    final logged = dec(10, 16)..remove(d(12, 13));
    final s = computeStreak(loggedDays: logged, today: today);
    expect(s.days, 6);
  });

  test('without grace days a gap ends the run', () {
    final logged = dec(10, 16)..remove(d(12, 13));
    final s = computeStreak(
      loggedDays: logged,
      today: today,
      graceDaysPerWeek: 0,
    );
    expect(s.days, 3); // 14, 15, 16
  });

  test('a second gap in the same week ends the run', () {
    // Week starts Monday 14th: gaps on Mon 14 and Tue 15.
    final logged = dec(7, 16)..removeAll({d(12, 14), d(12, 15)});
    final s = computeStreak(loggedDays: logged, today: today);
    expect(s.days, 1);
  });

  test('grace days are counted per calendar week', () {
    // Gap on Sun 13 (week of Mon 7th) and on Tue 15 (week of Mon 14th).
    final logged = dec(7, 16)..removeAll({d(12, 13), d(12, 15)});
    final s = computeStreak(loggedDays: logged, today: today);
    expect(s.days, 8);
  });

  test('the week start follows the locale', () {
    // With weeks starting Sunday, 13 and 15 fall into the same week.
    final logged = dec(7, 16)..removeAll({d(12, 13), d(12, 15)});
    final s = computeStreak(
      loggedDays: logged,
      today: today,
      firstDayOfWeek: DateTime.sunday,
    );
    expect(s.days, 2); // 16 and 14; 13 needs a second grace day
  });

  test('rest days bridge without using a grace day', () {
    final logged = dec(7, 16)..removeAll({d(12, 13), d(12, 15)});
    final s = computeStreak(
      loggedDays: logged,
      restDays: {d(12, 15)},
      today: today,
      graceDaysPerWeek: 0,
      firstDayOfWeek: DateTime.sunday,
    );
    expect(s.days, 2); // 16 and 14; 13 ends the run without grace
  });

  test('a finished run is a neutral fresh start, month count stays', () {
    final s = computeStreak(
      loggedDays: {d(12, 1), d(12, 2), d(12, 3)},
      today: today,
    );
    expect(s.days, 0);
    expect(s.isFreshStart, isTrue);
    expect(s.loggedThisMonth, 3);
  });

  test('days logged this month ignore other months and future days', () {
    final s = computeStreak(
      loggedDays: {d(11, 30), d(12, 1), d(12, 16), d(12, 20)},
      today: today,
    );
    expect(s.loggedThisMonth, 2);
  });

  test('time of day and month boundaries are handled', () {
    final s = computeStreak(
      loggedDays: {DateTime(2026, 11, 30, 23, 59), DateTime(2026, 12, 1, 0, 1)},
      today: DateTime(2026, 12, 1, 18),
      graceDaysPerWeek: 0,
    );
    expect(s.days, 2);
  });

  test('weekdayFromMaterialIndex maps Sunday index 0', () {
    expect(weekdayFromMaterialIndex(0), DateTime.sunday);
    expect(weekdayFromMaterialIndex(1), DateTime.monday);
    expect(weekStartOf(d(12, 16), DateTime.monday), d(12, 14));
    expect(weekStartOf(d(12, 16), DateTime.sunday), d(12, 13));
  });
}
