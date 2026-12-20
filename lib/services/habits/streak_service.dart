import '../storage/database_service.dart';
import 'streak.dart';

/// Reads the days with entries (meals or water) and keeps the rest days.
class StreakService {
  StreakService({DatabaseService? database})
    : _database = database ?? DatabaseService.instance;

  final DatabaseService _database;

  static String dayKey(DateTime day) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${day.year.toString().padLeft(4, '0')}-${two(day.month)}-'
        '${two(day.day)}';
  }

  /// Local days with at least one meal or water entry. Both ledgers store
  /// local ISO times, so the first ten characters are the local date.
  Future<Set<DateTime>> loggedDays() async {
    final db = await _database.database;
    final rows = await db.rawQuery('''
      SELECT DISTINCT substr(logged_at, 1, 10) AS day FROM dish_logs
      UNION
      SELECT DISTINCT substr(logged_at, 1, 10) AS day FROM water_logs
    ''');
    return {
      for (final row in rows)
        if (DateTime.tryParse('${row['day']}') case final DateTime d) d,
    };
  }

  Future<Set<DateTime>> restDays() async {
    final db = await _database.database;
    final rows = await db.query('rest_days');
    return {
      for (final row in rows)
        if (DateTime.tryParse('${row['day']}') case final DateTime d) d,
    };
  }

  Future<bool> isRestDay(DateTime day) async {
    final db = await _database.database;
    final rows = await db.query(
      'rest_days',
      where: 'day = ?',
      whereArgs: [dayKey(day)],
    );
    return rows.isNotEmpty;
  }

  Future<void> setRestDay(DateTime day, bool isRest) async {
    final db = await _database.database;
    if (isRest) {
      await db.rawInsert('INSERT OR IGNORE INTO rest_days (day) VALUES (?)', [
        dayKey(day),
      ]);
    } else {
      await db.delete('rest_days', where: 'day = ?', whereArgs: [dayKey(day)]);
    }
  }

  Future<StreakSummary> summary({
    required DateTime today,
    required int graceDaysPerWeek,
    required int firstDayOfWeek,
  }) async {
    return computeStreak(
      loggedDays: await loggedDays(),
      restDays: await restDays(),
      today: today,
      graceDaysPerWeek: graceDaysPerWeek,
      firstDayOfWeek: firstDayOfWeek,
    );
  }
}
