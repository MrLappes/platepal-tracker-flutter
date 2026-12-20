import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/models/dish.dart';
import 'package:platepal_tracker/models/user_profile.dart';
import 'package:platepal_tracker/services/data/csv_export.dart';
import 'package:platepal_tracker/services/data/import_export_service.dart';
import 'package:platepal_tracker/services/data/import_merge.dart';
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:platepal_tracker/services/storage/dish_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:shared_preferences/shared_preferences.dart';

Dish _dish(String id, String name, {List<Ingredient> ingredients = const []}) {
  final now = DateTime(2026, 1, 1);
  return Dish(
    id: id,
    name: name,
    ingredients: ingredients,
    nutrition: const NutritionInfo(
      calories: 300,
      protein: 10,
      carbs: 30,
      fat: 5,
    ),
    createdAt: now,
    updatedAt: now,
  );
}

Ingredient _ing(String id, String name) =>
    Ingredient(id: id, name: name, amount: 100, unit: 'g');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  group('CSV encoding', () {
    test('quotes per RFC 4180 and starts with a BOM', () {
      final csv = encodeCsv(
        ['a', 'b'],
        [
          ['x,y', 'say "hi"'],
          ['line\nbreak', 1.5],
        ],
      );
      expect(csv.startsWith('\uFEFF'), isTrue);
      expect(csv, '\uFEFFa,b\r\n"x,y","say ""hi"""\r\n"line\nbreak",1.5\r\n');
    });

    test('decodes what it encodes, with LF or CRLF and a BOM', () {
      final rows = [
        ['Müsli, "bio"', 'two\nlines', ''],
        ['a', '', 'ä'],
      ];
      final csv = encodeCsv(['h1', 'h2', 'h3'], rows);
      expect(decodeCsv(csv).skip(1).toList(), rows);
      expect(decodeCsv('a,b\nc,d').last, ['c', 'd']);
    });

    test('rejects an unterminated quote', () {
      expect(() => decodeCsv('a,"b'), throwsFormatException);
    });

    test('guards formulas and restores them on parse', () {
      final files = buildCsvFiles({
        'dishes': [_dish('1', '=SUM(A1)').toJson()],
      });
      expect(files[csvDishesFile], contains("'=SUM(A1)"));
      final back = parseCsvFiles(files)['dishes'] as List;
      expect((back.single as Map)['name'], '=SUM(A1)');
    });
  });

  group('spreadsheet files', () {
    test('water, rest days and meal plans get their own files', () {
      final files = buildCsvFiles({
        'waterLogs': [
          {
            'id': 'w1',
            'amountMl': 250,
            'loggedAt': '2026-01-03T09:00:00.000',
            'updatedAt': '2026-01-03T09:00:00.000',
          },
        ],
        'restDays': ['2026-01-04'],
        'mealPlans': [
          {
            'id': 'p1',
            'date': '2026-01-05',
            'mealType': 'dinner',
            'position': 0,
            'name': '=Pasta, red',
            'servings': 1.5,
            'nutritionPerServing': {'calories': 500, 'protein': 15},
            'source': 'user',
            'createdAt': '2026-01-01T10:00:00.000',
            'updatedAt': '2026-01-01T10:00:00.000',
          },
        ],
      });
      expect(decodeCsv(files[csvWaterFile]!)[1][2], '250');
      expect(decodeCsv(files[csvRestDaysFile]!)[1], ['2026-01-04']);
      final plan = decodeCsv(files[csvMealPlansFile]!);
      expect(plan.first, containsAll(['date', 'meal_type', 'calories']));
      expect(plan[1][5], "'=Pasta, red");
      expect(plan[1][7], '500');
    });

    test('meal logs have separate date, time and macro columns', () {
      final files = buildCsvFiles({
        'mealLogs': [
          {
            'id': '7',
            'dishId': 'd',
            'dishName': 'Oats',
            'servingSize': 1.5,
            'mealType': 'breakfast',
            'loggedAt': '2026-09-20T08:05:09.000',
            'calories': 300.5,
            'protein': 10,
            'carbs': 40,
            'fat': 5,
            'fiber': 3,
            'notes': 'with, honey',
          },
        ],
      });
      final rows = decodeCsv(files[csvMealLogsFile]!);
      expect(rows.first, [
        'id',
        'date',
        'time',
        'meal_type',
        'dish_id',
        'dish_name',
        'servings',
        'calories',
        'protein',
        'carbs',
        'fat',
        'fiber',
        'notes',
        'logged_at',
      ]);
      expect(rows[1], [
        '7',
        '2026-09-20',
        '08:05:09',
        'breakfast',
        'd',
        'Oats',
        '1.5',
        '300.5',
        '10',
        '40',
        '5',
        '3',
        'with, honey',
        '2026-09-20T08:05:09.000',
      ]);
    });

    test('profile and weight history files', () {
      final files = buildCsvFiles(
        {
          'userProfiles': [
            {
              'id': 'u',
              'name': 'A',
              'age': 30,
              'gender': 'f',
              'height': 170,
              'weight': 65.5,
              'activityLevel': 'active',
              'goals': {
                'goal': 'maintain_weight',
                'targetWeight': 65,
                'targetCalories': 2000,
                'targetProtein': 100,
                'targetCarbs': 250,
                'targetFat': 70,
                'targetFiber': 30,
              },
            },
          ],
        },
        metricsHistory: [
          {
            'user_id': 'u',
            'recorded_date': '2026-09-01T00:00:00.000',
            'weight': 66.0,
            'height': 170.0,
            'body_fat': null,
            'daily_calories': 2000.0,
          },
        ],
      );
      expect(decodeCsv(files[csvProfileFile]!)[1][8], '65');
      expect(decodeCsv(files[csvMetricsFile]!)[1], [
        '2026-09-01T00:00:00.000',
        'u',
        '66.0',
        '170.0',
        '',
        '2000.0',
      ]);
    });

    test('dishes, ingredients and logs round-trip through the parser', () {
      final dish = _dish(
        'stew',
        'Stew, "hearty"',
        ingredients: [_ing('i1', 'Beef'), _ing('i2', 'Carrot')],
      ).copyWith(servings: 4, isFavorite: true, category: 'dinner');
      final files = buildCsvFiles({
        'dishes': [dish.toJson()],
        'ingredients': [
          {
            'id': 'i1',
            'name': 'Beef',
            'barcode': '123',
            'nutrition': {
              'calories': 250,
              'protein': 26,
              'carbs': 0,
              'fat': 15,
              'fiber': 0,
            },
          },
        ],
      });
      final parsed = parseCsvFiles(files);
      final back = Dish.fromJson(
        ((parsed['dishes'] as List).single as Map).cast<String, dynamic>(),
      );
      expect(back.name, 'Stew, "hearty"');
      expect(back.servings, 4);
      expect(back.isFavorite, isTrue);
      expect(back.category, 'dinner');
      expect(back.ingredients.map((i) => i.name), ['Beef', 'Carrot']);
      expect(back.nutrition.calories, 300);
      final ing = (parsed['ingredients'] as List).single as Map;
      expect(ing['barcode'], '123');
      expect((ing['nutrition'] as Map)['protein'], 26);
    });
  });

  group('merge rules', () {
    test('keeps local values, fills gaps and unites ingredients by name', () {
      final local = _dish(
        'd',
        'Stew',
        ingredients: [_ing('a', 'Beef')],
      ).copyWith(
        nutrition: const NutritionInfo(
          calories: 500,
          protein: 0,
          carbs: 0,
          fat: 0,
        ),
      );
      final imported = _dish(
        'd',
        'Other name',
        ingredients: [_ing('b', 'beef'), _ing('c', 'Carrot')],
      ).copyWith(description: 'Tasty', category: 'dinner', isFavorite: true);

      final merged = mergeDish(local, imported, now: DateTime(2026, 5, 5));

      expect(merged.name, 'Stew');
      expect(merged.description, 'Tasty');
      expect(merged.category, 'dinner');
      expect(merged.isFavorite, isTrue);
      expect(merged.nutrition.calories, 500);
      expect(merged.nutrition.protein, 10);
      expect(merged.ingredients.map((i) => i.id), ['a', 'c']);
      expect(merged.updatedAt, DateTime(2026, 5, 5));
    });

    test('returns the local dish untouched when nothing is missing', () {
      final local = _dish('d', 'Stew', ingredients: [_ing('a', 'Beef')]);
      expect(identical(mergeDish(local, local), local), isTrue);
    });

    test('profiles unite preferences and keep local numbers', () {
      UserProfile profile(double weight, DietaryPreferences prefs) =>
          UserProfile(
            id: 'u',
            name: 'A',
            email: 'a@b.c',
            age: 30,
            gender: 'f',
            height: 170,
            weight: weight,
            activityLevel: 'active',
            goals: const FitnessGoals(
              goal: 'maintain_weight',
              targetWeight: 60,
              targetCalories: 2000,
              targetProtein: 100,
              targetCarbs: 200,
              targetFat: 60,
              targetFiber: 25,
            ),
            preferences: prefs,
            createdAt: DateTime(2026),
            updatedAt: DateTime(2026),
          );
      final merged = mergeUserProfile(
        profile(65, const DietaryPreferences(allergies: ['nuts'])),
        profile(
          80,
          const DietaryPreferences(
            allergies: ['Nuts', 'soy'],
            dislikes: ['okra'],
          ),
        ),
      );
      expect(merged.weight, 65);
      expect(merged.preferences!.allergies, ['nuts', 'soy']);
      expect(merged.preferences!.dislikes, ['okra']);
    });
  });

  group('service', () {
    late DishService dishService;
    late ImportExportService service;
    late Directory tempDir;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
      dishService = DishService();
      service = ImportExportService(dishService: dishService);
      tempDir = await Directory.systemTemp.createTemp('platepal_csv');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => tempDir.path,
          );
    });

    tearDown(() => tempDir.delete(recursive: true));

    test('CSV export is a ZIP of BOM-prefixed spreadsheet files', () async {
      await dishService.saveDish(
        _dish('stew', 'Stew', ingredients: [_ing('i1', 'Beef')]),
      );
      final result = await service.exportData(
        dataTypes: [DataType.allData],
        format: ExportFormat.csv,
      );
      expect(result.success, isTrue, reason: result.message);
      expect(result.filePath, endsWith('_csv.zip'));
      final archive = ZipDecoder().decodeBytes(
        File(result.filePath!).readAsBytesSync(),
      );
      final names = archive.files.map((f) => f.name).toSet();
      expect(
        names,
        containsAll([
          csvDishesFile,
          csvDishIngredientsFile,
          csvIngredientsFile,
          csvMealLogsFile,
          csvProfileFile,
          csvMetricsFile,
        ]),
      );
      final bytes = archive.findFile(csvDishesFile)!.content as List<int>;
      expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
      final dishes = utf8.decode(bytes);
      expect(dishes.startsWith('id,name,'), isTrue);
      expect(dishes, contains('Stew'));
    });

    test('a CSV export imports back', () async {
      await dishService.saveDish(
        _dish('stew', 'Stew', ingredients: [_ing('i1', 'Beef')]),
      );
      final result = await service.exportData(
        dataTypes: [DataType.dishes],
        format: ExportFormat.csv,
      );
      await dishService.deleteDish('stew');
      final back = await service.importData(
        filePath: result.filePath!,
        dataTypes: [DataType.dishes],
        duplicateHandling: DuplicateHandling.skip,
      );
      expect(back.errors, isEmpty);
      final dish = await dishService.getDishById('stew');
      expect(dish!.ingredients.single.name, 'Beef');
    });

    test(
      'merge import fills a local dish and never drops ingredients',
      () async {
        await dishService.saveDish(
          _dish('stew', 'Stew', ingredients: [_ing('i1', 'Beef')]),
        );
        final result = await service.importData(
          filePath: '',
          jsonData: {
            'dishes': [
              _dish(
                'stew',
                'Other',
                ingredients: [_ing('i2', 'Carrot')],
              ).copyWith(description: 'Tasty').toJson(),
            ],
          },
          dataTypes: [DataType.dishes],
          duplicateHandling: DuplicateHandling.merge,
        );
        expect(result.errors, isEmpty);
        final dish = (await dishService.getDishById('stew'))!;
        expect(dish.name, 'Stew');
        expect(dish.description, 'Tasty');
        expect(
          dish.ingredients.map((i) => i.name),
          containsAll(['Beef', 'Carrot']),
        );
      },
    );

    test('old files with a supplements section still import', () async {
      final result = await service.importData(
        filePath: '',
        jsonData: {
          'supplements': [
            {'name': 'Creatine'},
          ],
          'dishes': [_dish('a', 'A').toJson()],
        },
        dataTypes: [DataType.allData],
        duplicateHandling: DuplicateHandling.skip,
      );
      expect(result.errors, isEmpty);
      expect(await dishService.getDishById('a'), isNotNull);
    });
  });
}
