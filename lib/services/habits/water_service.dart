import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../models/water_entry.dart';
import '../health_service.dart';
import '../storage/database_service.dart';

/// Local water log. Every change is mirrored to Health Connect / Apple Health
/// only when the user turned on writing water there (see
/// [HealthService.isHydrationWriteEnabled]); the log works fully without it.
class WaterService {
  WaterService({
    DatabaseService? database,
    HealthService? health,
    DateTime Function()? clock,
  }) : _database = database ?? DatabaseService.instance,
       _health = health ?? HealthService(),
       _clock = clock ?? DateTime.now;

  static const _table = 'water_logs';
  static const _uuid = Uuid();

  final DatabaseService _database;
  final HealthService _health;
  final DateTime Function() _clock;

  /// Logs [amountMl] at [at] (default now). Throws [ArgumentError] for an
  /// amount outside [WaterEntry.minAmountMl]..[WaterEntry.maxAmountMl].
  Future<WaterEntry> addEntry(int amountMl, {DateTime? at}) async {
    _checkAmount(amountMl);
    final now = _clock();
    final entry = WaterEntry(
      id: _uuid.v4(),
      amountMl: amountMl,
      loggedAt: at ?? now,
      updatedAt: now,
    );
    final db = await _database.database;
    await db.insert(_table, entry.toRow());
    await _writeToHealth(entry);
    return entry;
  }

  /// Saves a changed amount and/or time of [entry].
  Future<WaterEntry> updateEntry(
    WaterEntry entry, {
    int? amountMl,
    DateTime? loggedAt,
  }) async {
    if (amountMl != null) _checkAmount(amountMl);
    final updated = entry.copyWith(
      amountMl: amountMl,
      loggedAt: loggedAt,
      updatedAt: _clock(),
    );
    final db = await _database.database;
    await db.update(
      _table,
      updated.toRow(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
    if (updated.loggedAt != entry.loggedAt) {
      // iOS deletes by time window, so drop the record at the old time first.
      await _health.deleteHydration(entryId: entry.id, at: entry.loggedAt);
    }
    await _writeToHealth(updated);
    return updated;
  }

  /// Puts a deleted [entry] back (undo), Health record included.
  Future<void> restoreEntry(WaterEntry entry) async {
    final db = await _database.database;
    await db.insert(
      _table,
      entry.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _writeToHealth(entry);
  }

  Future<void> deleteEntry(WaterEntry entry) async {
    final db = await _database.database;
    await db.delete(_table, where: 'id = ?', whereArgs: [entry.id]);
    await _health.deleteHydration(entryId: entry.id, at: entry.loggedAt);
  }

  /// Entries on [date]'s local day, oldest first.
  Future<List<WaterEntry>> entriesForDate(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day + 1);
    final db = await _database.database;
    final rows = await db.query(
      _table,
      where: 'logged_at >= ? AND logged_at < ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'logged_at ASC',
    );
    return rows.map(WaterEntry.fromRow).toList();
  }

  Future<int> totalForDate(DateTime date) async {
    final entries = await entriesForDate(date);
    return entries.fold<int>(0, (sum, e) => sum + e.amountMl);
  }

  /// Total ml per local day for `start <= day < end`; days without water are
  /// left out. Keys are local midnights.
  Future<Map<DateTime, int>> dailyTotals(DateTime start, DateTime end) async {
    final from = DateTime(start.year, start.month, start.day);
    final to = DateTime(end.year, end.month, end.day);
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''
      SELECT substr(logged_at, 1, 10) AS day, SUM(amount_ml) AS total
      FROM $_table
      WHERE logged_at >= ? AND logged_at < ?
      GROUP BY day
      ''',
      [from.toIso8601String(), to.toIso8601String()],
    );
    return {
      for (final row in rows)
        DateTime.parse(row['day']! as String): (row['total']! as num).round(),
    };
  }

  /// Every entry, oldest first (export).
  Future<List<WaterEntry>> allEntries() async {
    final db = await _database.database;
    final rows = await db.query(_table, orderBy: 'logged_at ASC');
    return rows.map(WaterEntry.fromRow).toList();
  }

  /// Inserts imported entries in one transaction. An entry whose id exists
  /// is skipped, or replaced when [overwrite] is set. Imported entries are
  /// not written to Health (like imported meals). Returns (saved, skipped).
  Future<(int, int)> importEntries(
    List<WaterEntry> entries, {
    bool overwrite = false,
  }) async {
    final db = await _database.database;
    var saved = 0;
    var skipped = 0;
    await db.transaction((txn) async {
      for (final entry in entries) {
        final existing = await txn.query(
          _table,
          columns: ['id'],
          where: 'id = ?',
          whereArgs: [entry.id],
        );
        if (existing.isNotEmpty && !overwrite) {
          skipped++;
          continue;
        }
        await txn.insert(
          _table,
          entry.toRow(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        saved++;
      }
    });
    return (saved, skipped);
  }

  Future<void> _writeToHealth(WaterEntry entry) => _health.writeHydration(
    entryId: entry.id,
    amountMl: entry.amountMl,
    at: entry.loggedAt,
    version: entry.updatedAt,
  );

  static void _checkAmount(int amountMl) {
    if (!WaterEntry.isValidAmount(amountMl)) {
      throw ArgumentError.value(amountMl, 'amountMl', 'out of range');
    }
  }
}
