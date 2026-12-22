import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Re-creates the schema of every released database version, fills it with
/// sample rows, lets [DatabaseService] upgrade it and checks nothing is lost.

const _latestVersion = 8;

Future<void> _createBase(Database db, int version) async {
  await db.execute('''
    CREATE TABLE user_profiles (
      id TEXT PRIMARY KEY, name TEXT NOT NULL, email TEXT NOT NULL,
      age INTEGER NOT NULL, gender TEXT NOT NULL, height REAL NOT NULL,
      weight REAL NOT NULL, activity_level TEXT NOT NULL,
      preferred_unit TEXT DEFAULT 'metric',
      created_at TEXT NOT NULL, updated_at TEXT NOT NULL)''');
  await db.execute('''
    CREATE TABLE user_metrics_history (
      id INTEGER PRIMARY KEY AUTOINCREMENT, user_id TEXT NOT NULL,
      weight REAL, height REAL, body_fat REAL, daily_calories REAL,
      recorded_date TEXT NOT NULL)''');
  await db.execute('''
    CREATE TABLE fitness_goals (
      id INTEGER PRIMARY KEY AUTOINCREMENT, user_id TEXT NOT NULL,
      goal TEXT NOT NULL, target_weight REAL NOT NULL,
      target_calories REAL NOT NULL, target_protein REAL NOT NULL,
      target_carbs REAL NOT NULL, target_fat REAL NOT NULL,
      ${version >= 3 ? 'target_fiber REAL NOT NULL DEFAULT 25.0,' : ''}
      created_at TEXT NOT NULL, updated_at TEXT NOT NULL)''');
  await db.execute('''
    CREATE TABLE dietary_preferences (
      id INTEGER PRIMARY KEY AUTOINCREMENT, user_id TEXT NOT NULL,
      diet_type TEXT NOT NULL, prefer_organic INTEGER NOT NULL,
      created_at TEXT NOT NULL, updated_at TEXT NOT NULL)''');
  for (final (table, column) in [
    ('allergies', 'allergy'),
    ('dislikes', 'dislike'),
    ('cuisine_preferences', 'cuisine'),
  ]) {
    await db.execute('''
      CREATE TABLE $table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        preference_id INTEGER NOT NULL, $column TEXT NOT NULL)''');
  }
  await db.execute('''
    CREATE TABLE dishes (
      id TEXT PRIMARY KEY, name TEXT NOT NULL, description TEXT,
      image_url TEXT, category TEXT, is_favorite INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL, updated_at TEXT NOT NULL
      ${version >= 5 ? ', servings REAL NOT NULL DEFAULT 1' : ''})''');
  await db.execute(
    'CREATE TABLE ingredients (id TEXT PRIMARY KEY, name TEXT NOT NULL, barcode TEXT)',
  );
  await db.execute(
    '''
    CREATE TABLE dish_ingredients (
      id INTEGER PRIMARY KEY AUTOINCREMENT, dish_id TEXT NOT NULL,
      ingredient_id TEXT NOT NULL, amount REAL NOT NULL, unit TEXT NOT NULL)''',
  );
  await db.execute('''
    CREATE TABLE dish_nutrition (
      id INTEGER PRIMARY KEY AUTOINCREMENT, dish_id TEXT UNIQUE NOT NULL,
      calories REAL NOT NULL, protein REAL NOT NULL, carbs REAL NOT NULL,
      fat REAL NOT NULL, fiber REAL NOT NULL DEFAULT 0)''');
  await db.execute('''
    CREATE TABLE ingredient_nutrition (
      id INTEGER PRIMARY KEY AUTOINCREMENT, ingredient_id TEXT UNIQUE NOT NULL,
      calories REAL NOT NULL, protein REAL NOT NULL, carbs REAL NOT NULL,
      fat REAL NOT NULL, fiber REAL NOT NULL DEFAULT 0)''');
  await db.execute('''
    CREATE TABLE meal_logs (
      id INTEGER PRIMARY KEY AUTOINCREMENT, user_id TEXT NOT NULL,
      dish_id TEXT NOT NULL, serving_size REAL NOT NULL DEFAULT 1,
      meal_type TEXT NOT NULL, logged_at TEXT NOT NULL)''');
  if (version >= 6) {
    await db.execute('''
      CREATE TABLE water_logs (
        id TEXT PRIMARY KEY, amount_ml INTEGER NOT NULL,
        logged_at TEXT NOT NULL, updated_at TEXT NOT NULL)''');
    await db.execute('CREATE TABLE rest_days (day TEXT PRIMARY KEY)');
  }
  if (version >= 4) {
    await db.execute('''
      CREATE TABLE dish_logs (
        id TEXT PRIMARY KEY, dish_id TEXT NOT NULL, dish_name TEXT,
        logged_at TEXT NOT NULL, meal_type TEXT NOT NULL,
        serving_size REAL NOT NULL, calories REAL NOT NULL,
        protein REAL NOT NULL, carbs REAL NOT NULL, fat REAL NOT NULL,
        fiber REAL NOT NULL DEFAULT 0, notes TEXT)''');
  } else if (version >= 2) {
    await db.execute('''
      CREATE TABLE dish_logs (
        id TEXT PRIMARY KEY, dish_id TEXT NOT NULL, logged_at TEXT NOT NULL,
        meal_type TEXT NOT NULL, serving_size REAL NOT NULL,
        calories REAL NOT NULL, protein REAL NOT NULL, carbs REAL NOT NULL,
        fat REAL NOT NULL, fiber REAL NOT NULL DEFAULT 0)''');
  }
  if (version >= 7) {
    await db.execute('''
      CREATE TABLE meal_plan_items (
        id TEXT PRIMARY KEY, plan_date TEXT NOT NULL, meal_type TEXT NOT NULL,
        position INTEGER NOT NULL DEFAULT 0, dish_id TEXT, name TEXT NOT NULL,
        servings REAL NOT NULL DEFAULT 1, calories REAL, protein REAL,
        carbs REAL, fat REAL, fiber REAL, notes TEXT,
        source TEXT NOT NULL DEFAULT 'user', logged_log_id TEXT,
        created_at TEXT NOT NULL, updated_at TEXT NOT NULL)''');
  }
  if (version >= 8) {
    await db.execute('''
      CREATE TABLE showcase_cache (
        id TEXT PRIMARY KEY, json TEXT NOT NULL, position INTEGER NOT NULL)''');
    await db.execute('''
      CREATE TABLE blocked_authors (
        public_id TEXT PRIMARY KEY, name TEXT NOT NULL,
        blocked_at TEXT NOT NULL)''');
    await db.execute('''
      CREATE TABLE imported_posts (
        post_id TEXT PRIMARY KEY, dish_id TEXT NOT NULL,
        imported_at TEXT NOT NULL)''');
  }
}

Future<void> _seed(Database db, int version) async {
  const now = '2026-01-01T10:00:00.000';
  await db.insert('user_profiles', {
    'id': 'u1',
    'name': 'Ada',
    'email': 'ada@example.com',
    'age': 30,
    'gender': 'female',
    'height': 170.0,
    'weight': 60.0,
    'activity_level': 'moderate',
    'created_at': now,
    'updated_at': now,
  });
  await db.insert('user_metrics_history', {
    'user_id': 'u1',
    'weight': 60.0,
    'recorded_date': now,
  });
  await db.insert('fitness_goals', {
    'user_id': 'u1',
    'goal': 'maintain',
    'target_weight': 60.0,
    'target_calories': 2000.0,
    'target_protein': 100.0,
    'target_carbs': 250.0,
    'target_fat': 70.0,
    if (version >= 3) 'target_fiber': 30.0,
    'created_at': now,
    'updated_at': now,
  });
  final pref = await db.insert('dietary_preferences', {
    'user_id': 'u1',
    'diet_type': 'vegetarian',
    'prefer_organic': 1,
    'created_at': now,
    'updated_at': now,
  });
  await db.insert('allergies', {'preference_id': pref, 'allergy': 'nuts'});
  await db.insert('dislikes', {'preference_id': pref, 'dislike': 'olives'});
  await db.insert('cuisine_preferences', {
    'preference_id': pref,
    'cuisine': 'italian',
  });
  await db.insert('dishes', {
    'id': 'd1',
    'name': 'Pasta',
    'description': 'Tomato pasta',
    'is_favorite': 1,
    'created_at': now,
    'updated_at': now,
    if (version >= 5) 'servings': 4.0,
  });
  await db.insert('ingredients', {'id': 'i1', 'name': 'Tomato'});
  await db.insert('dish_ingredients', {
    'dish_id': 'd1',
    'ingredient_id': 'i1',
    'amount': 200.0,
    'unit': 'g',
  });
  await db.insert('dish_nutrition', {
    'dish_id': 'd1',
    'calories': 500.0,
    'protein': 15.0,
    'carbs': 80.0,
    'fat': 10.0,
    'fiber': 5.0,
  });
  await db.insert('ingredient_nutrition', {
    'ingredient_id': 'i1',
    'calories': 18.0,
    'protein': 0.9,
    'carbs': 3.9,
    'fat': 0.2,
    'fiber': 1.2,
  });
  await db.insert('meal_logs', {
    'user_id': 'u1',
    'dish_id': 'd1',
    'serving_size': 2.0,
    'meal_type': 'dinner',
    'logged_at': '2026-01-02T19:00:00.000',
  });
  if (version >= 2) {
    await db.insert('dish_logs', {
      'id': 'log1',
      'dish_id': 'd1',
      'logged_at': '2026-01-03T12:00:00.000',
      'meal_type': 'lunch',
      'serving_size': 1.0,
      'calories': 500.0,
      'protein': 15.0,
      'carbs': 80.0,
      'fat': 10.0,
      'fiber': 5.0,
      if (version >= 4) 'dish_name': 'Pasta',
    });
  }
  if (version >= 6) {
    await db.insert('water_logs', {
      'id': 'w1',
      'amount_ml': 250,
      'logged_at': '2026-01-03T09:00:00.000',
      'updated_at': '2026-01-03T09:00:00.000',
    });
    await db.insert('rest_days', {'day': '2026-01-04'});
  }
  if (version >= 7) {
    await db.insert('meal_plan_items', {
      'id': 'plan1',
      'plan_date': '2026-01-05',
      'meal_type': 'dinner',
      'dish_id': 'd1',
      'name': 'Pasta',
      'created_at': now,
      'updated_at': now,
    });
  }
}

void main() {
  sqfliteFfiInit();
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('platepal_migration');
  });

  tearDown(() async {
    await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
    await dir.delete(recursive: true);
  });

  for (var from = 1; from <= _latestVersion; from++) {
    test(
      'upgrading from schema v$from to v$_latestVersion keeps data',
      () async {
        final path = p.join(dir.path, 'v$from.db');
        final old = await databaseFactoryFfiNoIsolate.openDatabase(
          path,
          options: OpenDatabaseOptions(
            version: from,
            onCreate: (db, _) async {
              await _createBase(db, from);
              await _seed(db, from);
            },
          ),
        );
        await old.close();

        await DatabaseService.useFactoryForTesting(
          databaseFactoryFfiNoIsolate,
          path: path,
        );
        final db = await DatabaseService.instance.database;

        expect(await db.getVersion(), _latestVersion);

        final profile = await db.query('user_profiles');
        expect(profile.single['email'], 'ada@example.com');

        final goals = await db.query('fitness_goals');
        expect(goals.single['target_calories'], 2000.0);
        expect(goals.single['target_fiber'], from >= 3 ? 30.0 : 25.0);

        expect((await db.query('allergies')).single['allergy'], 'nuts');
        expect((await db.query('dislikes')).single['dislike'], 'olives');
        expect(
          (await db.query('cuisine_preferences')).single['cuisine'],
          'italian',
        );

        final dish = (await db.query('dishes')).single;
        expect(dish['name'], 'Pasta');
        expect(dish['servings'], from >= 5 ? 4.0 : 1.0);
        expect((await db.query('dish_ingredients')).single['amount'], 200.0);
        expect((await db.query('dish_nutrition')).single['calories'], 500.0);
        expect(
          (await db.query('ingredient_nutrition')).single['ingredient_id'],
          'i1',
        );
        expect((await db.query('meal_logs')).single['meal_type'], 'dinner');

        // The ledger holds the explicit log; from v1 and v2 the legacy meal log
        // is copied in as well (v4 migration), later versions keep it as is.
        final logs = await db.query('dish_logs', orderBy: 'logged_at');
        if (from >= 2) {
          expect(logs.any((row) => row['id'] == 'log1'), isTrue);
          expect(
            logs.firstWhere((row) => row['id'] == 'log1')['dish_name'],
            'Pasta',
          );
        }
        if (from < 4) {
          final copied = logs.singleWhere(
            (row) => '${row['id']}'.startsWith('meal_log_'),
          );
          expect(copied['calories'], 1000.0);
          expect(copied['dish_name'], 'Pasta');
        } else {
          expect(
            logs.where((row) => '${row['id']}'.startsWith('meal_log_')),
            isEmpty,
          );
        }

        // v6 adds the water log and rest days; earlier versions start empty.
        final water = await db.query('water_logs');
        final restDays = await db.query('rest_days');
        if (from >= 6) {
          expect(water.single['amount_ml'], 250);
          expect(restDays.single['day'], '2026-01-04');
        } else {
          expect(water, isEmpty);
          expect(restDays, isEmpty);
        }
        // v7 adds the meal plan table; planned items survive later upgrades.
        final planned = await db.query('meal_plan_items');
        if (from >= 7) {
          expect(planned.single['name'], 'Pasta');
        } else {
          expect(planned, isEmpty);
        }
        // v8 adds the community tables, empty; the dishes stay intact.
        expect(await db.query('showcase_cache'), isEmpty);
        expect(await db.query('blocked_authors'), isEmpty);
        expect(await db.query('imported_posts'), isEmpty);
        final planColumns = await db.rawQuery(
          'PRAGMA table_info(meal_plan_items)',
        );
        expect(
          planColumns.map((c) => c['name']),
          containsAll(<String>['plan_date', 'meal_type', 'dish_id', 'source']),
        );
      },
    );
  }

  test('upgrading v7 to v8 again after a downgrade keeps the tables', () async {
    final path = p.join(dir.path, 'redo.db');
    await DatabaseService.useFactoryForTesting(
      databaseFactoryFfiNoIsolate,
      path: path,
    );
    final first = await DatabaseService.instance.database;
    await first.insert('blocked_authors', {
      'public_id': 'rita',
      'name': 'Rita',
      'blocked_at': '2026-12-22T10:00:00Z',
    });
    await first.close();
    // An older build ran on this file and left the version behind.
    final raw = await databaseFactoryFfiNoIsolate.openDatabase(path);
    await raw.setVersion(7);
    await raw.close();

    await DatabaseService.useFactoryForTesting(
      databaseFactoryFfiNoIsolate,
      path: path,
    );
    final db = await DatabaseService.instance.database;
    expect(await db.getVersion(), _latestVersion);
    expect((await db.query('blocked_authors')).single['public_id'], 'rita');
  });

  test('fresh install creates the latest schema', () async {
    await DatabaseService.useFactoryForTesting(
      databaseFactoryFfiNoIsolate,
      path: p.join(dir.path, 'fresh.db'),
    );
    final db = await DatabaseService.instance.database;
    expect(await db.getVersion(), _latestVersion);
    final columns = await db.rawQuery('PRAGMA table_info(dishes)');
    expect(columns.map((c) => c['name']), contains('servings'));
    final water = await db.rawQuery('PRAGMA table_info(water_logs)');
    expect(
      water.map((c) => c['name']),
      containsAll(['id', 'amount_ml', 'logged_at', 'updated_at']),
    );
    expect(await db.query('rest_days'), isEmpty);
    expect(await db.query('meal_plan_items'), isEmpty);
    for (final table in [
      'showcase_cache',
      'blocked_authors',
      'imported_posts',
    ]) {
      expect(await db.query(table), isEmpty, reason: table);
    }
  });
}
