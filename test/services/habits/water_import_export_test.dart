import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/services/data/import_export_service.dart';
import 'package:platepal_tracker/services/habits/streak_service.dart';
import 'package:platepal_tracker/services/habits/water_service.dart';
import 'package:platepal_tracker/services/health_service.dart';
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _NoHealth implements HealthService {
  int writes = 0;

  @override
  bool get isConnected => false;

  @override
  Future<bool> writeHydration({
    required String entryId,
    required int amountMl,
    required DateTime at,
    required DateTime version,
  }) async {
    writes++;
    return false;
  }

  @override
  Future<bool> deleteHydration({
    required String entryId,
    required DateTime at,
  }) async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late WaterService water;
  late StreakService streaks;
  late ImportExportService service;
  late Directory tempDir;
  late _NoHealth health;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
    health = _NoHealth();
    water = WaterService(health: health);
    streaks = StreakService();
    service = ImportExportService(waterService: water);
    tempDir = await Directory.systemTemp.createTemp('platepal_water_export');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => tempDir.path,
        );
  });

  tearDown(() => tempDir.delete(recursive: true));

  Future<Map<String, dynamic>> exportJson(List<DataType> types) async {
    final result = await service.exportData(
      dataTypes: types,
      format: ExportFormat.json,
    );
    expect(result.success, isTrue, reason: result.message);
    final file = File(result.filePath!);
    return json.decode(await file.readAsString()) as Map<String, dynamic>;
  }

  test(
    'water and rest days round-trip through a JSON "all data" export',
    () async {
      await water.addEntry(250, at: DateTime(2026, 12, 15, 9));
      await water.addEntry(500, at: DateTime(2026, 12, 16, 14, 30));
      await streaks.setRestDay(DateTime(2026, 12, 14), true);

      final exported = await exportJson([DataType.allData]);
      final entries = (exported['waterLogs'] as List).cast<Map>();
      expect(entries.map((e) => e['amountMl']), [250, 500]);
      expect(entries.first['loggedAt'], '2026-12-15T09:00:00.000');
      expect(exported['restDays'], ['2026-12-14']);

      final db = await DatabaseService.instance.database;
      await db.delete('water_logs');
      await db.delete('rest_days');

      final result = await service.importData(
        filePath: '',
        jsonData: exported,
        dataTypes: [DataType.allData],
        duplicateHandling: DuplicateHandling.skip,
      );
      expect(result.errors, isEmpty, reason: result.message);
      expect(await water.totalForDate(DateTime(2026, 12, 16)), 500);
      expect((await water.allEntries()).map((e) => e.id), [
        entries[0]['id'],
        entries[1]['id'],
      ]);
      expect(await streaks.restDays(), {DateTime(2026, 12, 14)});
      expect(health.writes, 2, reason: 'only the two addEntry calls');

      // A second import of the same file adds nothing.
      await service.importData(
        filePath: '',
        jsonData: exported,
        dataTypes: [DataType.waterLogs],
        duplicateHandling: DuplicateHandling.skip,
      );
      expect(await water.allEntries(), hasLength(2));
    },
  );

  test('invalid water entries are skipped and counted', () async {
    final result = await service.importData(
      filePath: '',
      jsonData: {
        'waterLogs': [
          {'amountMl': 330, 'loggedAt': '2026-12-16T10:00:00.000'},
          {'amountMl': 0, 'loggedAt': '2026-12-16T10:00:00.000'},
          {'amountMl': 99999, 'loggedAt': '2026-12-16T10:00:00.000'},
          {'amountMl': 200, 'loggedAt': 'yesterday'},
          'not an entry',
        ],
        'restDays': ['2026-12-01', 'nope'],
      },
      dataTypes: [DataType.waterLogs, DataType.restDays],
      duplicateHandling: DuplicateHandling.skip,
    );
    expect(result.itemsSkipped, 5);
    expect((await water.allEntries()).single.amountMl, 330);
    expect(await streaks.restDays(), {DateTime(2026, 12, 1)});
  });

  test('restore replaces water entries with the backup', () async {
    await water.addEntry(250, at: DateTime(2026, 12, 15, 9));
    expect(await service.createBackupBeforeImport(), isTrue);
    await water.addEntry(750, at: DateTime(2026, 12, 15, 10));

    final result = await service.restoreFromLastBackup();
    expect(result.errors, isEmpty, reason: result.message);
    expect((await water.allEntries()).single.amountMl, 250);
  });
}
