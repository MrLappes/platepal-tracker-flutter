import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:platepal_tracker/models/water_entry.dart';
import 'package:platepal_tracker/services/habits/streak_service.dart';
import 'package:platepal_tracker/services/habits/water_service.dart';
import 'package:platepal_tracker/services/health_service.dart';
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeHealth implements Health {
  final writes = <Map<String, Object?>>[];
  final deletes = <Map<String, Object?>>[];
  final List<(List<HealthDataType>, List<HealthDataAccess>?)> authRequests = [];
  bool grant = true;

  @override
  Future<bool> requestAuthorization(
    List<HealthDataType> types, {
    List<HealthDataAccess>? permissions,
  }) async {
    authRequests.add((types, permissions));
    return grant;
  }

  @override
  Future<bool> writeHealthData({
    required double value,
    HealthDataUnit? unit,
    required HealthDataType type,
    required DateTime startTime,
    String? clientRecordId,
    double? clientRecordVersion,
    DateTime? endTime,
    RecordingMethod recordingMethod = RecordingMethod.automatic,
  }) async {
    writes.add({
      'value': value,
      'unit': unit,
      'type': type,
      'start': startTime,
      'end': endTime,
      'id': clientRecordId,
      'version': clientRecordVersion,
      'method': recordingMethod,
    });
    return true;
  }

  @override
  Future<bool> deleteByClientRecordId({
    required HealthDataType dataTypeKey,
    required String clientRecordId,
    String? recordId,
  }) async {
    deletes.add({'type': dataTypeKey, 'id': clientRecordId});
    return true;
  }

  @override
  Future<bool> delete({
    required HealthDataType type,
    required DateTime startTime,
    DateTime? endTime,
  }) async {
    deletes.add({'type': type, 'start': startTime, 'end': endTime});
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late _FakeHealth fakeHealth;
  late HealthService health;
  late WaterService service;
  var now = DateTime(2026, 12, 16, 10);

  Future<void> setUpWith(Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
    fakeHealth = _FakeHealth();
    health = HealthService.withHealth(fakeHealth);
    await health.loadConnectionStatus();
    now = DateTime(2026, 12, 16, 10);
    service = WaterService(health: health, clock: () => now);
  }

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  group('without Health', () {
    setUp(() => setUpWith({}));

    test('adds, lists and totals entries per local day', () async {
      await service.addEntry(250);
      await service.addEntry(500, at: DateTime(2026, 12, 16, 8));
      await service.addEntry(330, at: DateTime(2026, 12, 15, 23, 59));

      final today = await service.entriesForDate(now);
      expect(today.map((e) => e.amountMl), [500, 250]);
      expect(await service.totalForDate(now), 750);
      expect(await service.totalForDate(DateTime(2026, 12, 15)), 330);

      final totals = await service.dailyTotals(
        DateTime(2026, 12, 10),
        DateTime(2026, 12, 17),
      );
      expect(totals, {
        DateTime(2026, 12, 15): 330,
        DateTime(2026, 12, 16): 750,
      });
      expect(fakeHealth.writes, isEmpty);
    });

    test('edits and deletes an entry', () async {
      final entry = await service.addEntry(250);
      now = now.add(const Duration(minutes: 5));
      final edited = await service.updateEntry(entry, amountMl: 400);
      expect(edited.amountMl, 400);
      expect(edited.updatedAt, now);
      expect(await service.totalForDate(now), 400);

      await service.deleteEntry(edited);
      expect(await service.entriesForDate(now), isEmpty);
    });

    test('rejects amounts out of range', () async {
      expect(() => service.addEntry(0), throwsArgumentError);
      expect(
        () => service.addEntry(WaterEntry.maxAmountMl + 1),
        throwsArgumentError,
      );
    });

    test('import skips existing ids unless overwriting', () async {
      final entry = await service.addEntry(250);
      final other = WaterEntry(
        id: 'imported',
        amountMl: 300,
        loggedAt: DateTime(2026, 12, 1, 9),
        updatedAt: DateTime(2026, 12, 1, 9),
      );
      expect(
        await service.importEntries([entry.copyWith(amountMl: 999), other]),
        (1, 1),
      );
      expect((await service.entriesForDate(now)).single.amountMl, 250);

      expect(
        await service.importEntries([
          entry.copyWith(amountMl: 999),
        ], overwrite: true),
        (1, 0),
      );
      expect((await service.entriesForDate(now)).single.amountMl, 999);
      expect(await service.allEntries(), hasLength(2));
      expect(fakeHealth.writes, isEmpty);
    });

    test('water counts as a logged day for the streak', () async {
      await service.addEntry(250, at: DateTime(2026, 12, 14, 9));
      final streaks = StreakService();
      expect(await streaks.loggedDays(), {DateTime(2026, 12, 14)});
      await streaks.setRestDay(DateTime(2026, 12, 15), true);
      await streaks.setRestDay(DateTime(2026, 12, 15), true);
      expect(await streaks.restDays(), {DateTime(2026, 12, 15)});
      expect(await streaks.isRestDay(DateTime(2026, 12, 15, 18)), isTrue);
      final summary = await streaks.summary(
        today: DateTime(2026, 12, 16),
        graceDaysPerWeek: 0,
        firstDayOfWeek: DateTime.monday,
      );
      expect(summary.days, 1);
      await streaks.setRestDay(DateTime(2026, 12, 15), false);
      expect(await streaks.restDays(), isEmpty);
    });
  });

  group('connected to Health', () {
    test('writes nothing while water writing is off', () async {
      await setUpWith({'health_connected': true});
      await service.addEntry(250);
      expect(fakeHealth.writes, isEmpty);
    });

    test('writes, replaces and deletes the hydration record', () async {
      await setUpWith({
        'health_connected': true,
        HealthService.writeWaterPrefKey: true,
      });
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final entry = await service.addEntry(250);
      final write = fakeHealth.writes.single;
      expect(write['type'], HealthDataType.WATER);
      expect(write['value'], 0.25);
      expect(write['unit'], HealthDataUnit.LITER);
      expect(write['id'], 'platepal-water-${entry.id}');
      expect(write['start'], entry.loggedAt);
      expect(
        (write['end']! as DateTime).isAfter(write['start']! as DateTime),
        isTrue,
      );
      expect(write['method'], RecordingMethod.manual);

      now = now.add(const Duration(minutes: 1));
      final edited = await service.updateEntry(entry, amountMl: 500);
      expect(fakeHealth.writes, hasLength(2));
      expect(fakeHealth.writes.last['id'], write['id']);
      expect(
        fakeHealth.writes.last['version']! as double,
        greaterThan(write['version']! as double),
      );
      expect(fakeHealth.deletes, isEmpty);

      await service.deleteEntry(edited);
      expect(fakeHealth.deletes.single['id'], 'platepal-water-${entry.id}');
    });

    test('asks only for the water write permission', () async {
      await setUpWith({'health_connected': true});
      expect(await health.requestHydrationWrite(), isTrue);
      final (types, access) = fakeHealth.authRequests.single;
      expect(types, [HealthDataType.WATER]);
      expect(access, [HealthDataAccess.WRITE]);
    });
  });
}
