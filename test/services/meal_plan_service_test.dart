import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/models/dish.dart';
import 'package:platepal_tracker/models/meal_plan.dart';
import 'package:platepal_tracker/services/health_service.dart';
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:platepal_tracker/services/storage/dish_service.dart';
import 'package:platepal_tracker/services/storage/meal_plan_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _OfflineHealth implements HealthService {
  @override
  bool get isConnected => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Dish _dish({String id = 'oats', String name = 'Oats', double kcal = 300}) =>
    Dish(
      id: id,
      name: name,
      ingredients: const [],
      nutrition: NutritionInfo(calories: kcal, protein: 10, carbs: 50, fat: 6),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late DishService dishes;
  late MealPlanService plans;
  // A Monday.
  final week = DateTime(2026, 12, 14);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
    dishes = DishService(healthService: _OfflineHealth());
    plans = MealPlanService(dishService: dishes);
  });

  test('adds dishes and free text and reads a week in meal order', () async {
    final oats = await dishes.saveDish(_dish());
    await plans.addFreeText(
      name: 'Leftover soup',
      date: week.add(const Duration(days: 1)),
      mealType: 'dinner',
    );
    await plans.addDish(dish: oats, date: week, mealType: 'breakfast');
    await plans.addFreeText(
      name: 'Apple',
      date: week,
      mealType: 'snack',
      nutritionPerServing: const NutritionInfo(
        calories: 80,
        protein: 0,
        carbs: 20,
        fat: 0,
      ),
    );
    // Outside the week.
    await plans.addFreeText(
      name: 'Later',
      date: week.add(const Duration(days: 7)),
      mealType: 'lunch',
    );

    final items = await plans.itemsInRange(week);
    expect(items.map((i) => i.name), ['Oats', 'Apple', 'Leftover soup']);
    expect(items.first.dishId, oats.id);
    expect(items.first.nutritionPerServing?.calories, 300);
  });

  test('rejects unknown meal types and out-of-range servings', () async {
    expect(
      () => plans.addFreeText(name: 'X', date: week, mealType: 'brunch'),
      throwsArgumentError,
    );
    expect(
      () => plans.addFreeText(
        name: 'X',
        date: week,
        mealType: 'lunch',
        servings: 50,
      ),
      throwsArgumentError,
    );
    expect(
      () => plans.addFreeText(name: '  ', date: week, mealType: 'lunch'),
      throwsArgumentError,
    );
  });

  test('moves an item to another day and meal', () async {
    final item = await plans.addFreeText(
      name: 'Pasta',
      date: week,
      mealType: 'lunch',
    );
    await plans.moveItem(
      item,
      date: week.add(const Duration(days: 3)),
      mealType: 'dinner',
    );
    final moved = (await plans.itemsInRange(week)).single;
    expect(moved.date, DateTime(2026, 12, 17));
    expect(moved.mealType, 'dinner');
  });

  test('copies last week to this week and clears a week', () async {
    final lastWeek = week.subtract(const Duration(days: 7));
    await plans.addFreeText(name: 'Monday', date: lastWeek, mealType: 'lunch');
    await plans.addFreeText(
      name: 'Sunday',
      date: lastWeek.add(const Duration(days: 6)),
      mealType: 'dinner',
    );

    expect(await plans.copyWeek(fromWeekStart: lastWeek, toWeekStart: week), 2);
    final copied = await plans.itemsInRange(week);
    expect(copied.map((i) => (i.name, i.date)), [
      ('Monday', DateTime(2026, 12, 14)),
      ('Sunday', DateTime(2026, 12, 20)),
    ]);
    expect(copied.every((i) => !i.isLogged), isTrue);

    expect(await plans.clearWeek(week), 2);
    expect(await plans.itemsInRange(week), isEmpty);
    expect(await plans.itemsInRange(lastWeek), hasLength(2));
  });

  test('log this writes a diary entry on the planned day', () async {
    final oats = await dishes.saveDish(_dish());
    final item = await plans.addDish(
      dish: oats,
      date: week,
      mealType: 'breakfast',
      servings: 2,
    );
    final logged = await plans.logItem(item, now: DateTime(2026, 12, 16, 10));
    expect(logged.isLogged, isTrue);

    final logs = await dishes.getDishLogsForDate(week);
    expect(logs.single.loggedAt, DateTime(2026, 12, 14, 8));
    expect(logs.single.calories, 600);
    expect((await plans.itemsInRange(week)).single.loggedLogId, logs.single.id);
  });

  test('deleting the diary entry clears the logged mark', () async {
    final oats = await dishes.saveDish(_dish());
    final item = await plans.addDish(
      dish: oats,
      date: week,
      mealType: 'breakfast',
    );
    final logged = await plans.logItem(item, now: DateTime(2026, 12, 16, 10));
    expect((await plans.itemsInRange(week)).single.isLogged, isTrue);

    await dishes.deleteDishLog(logged.loggedLogId!);

    final after = (await plans.itemsInRange(week)).single;
    expect(after.isLogged, isFalse);
    expect(after.loggedLogId, isNull);
  });

  test('log this uses now for an item planned today', () async {
    final item = await plans.addFreeText(
      name: 'Apple',
      date: week,
      mealType: 'snack',
      nutritionPerServing: const NutritionInfo(
        calories: 80,
        protein: 0,
        carbs: 20,
        fat: 0,
      ),
    );
    final now = DateTime(2026, 12, 14, 16, 45);
    await plans.logItem(item, now: now);
    final log = (await dishes.getDishLogsForDate(week)).single;
    expect(log.loggedAt, now);
    expect(log.dishName, 'Apple');
  });

  test('free text without values needs the quick add form', () async {
    final item = await plans.addFreeText(
      name: 'Something',
      date: week,
      mealType: 'lunch',
    );
    await expectLater(
      plans.logItem(item),
      throwsA(
        isA<MealPlanLogException>().having(
          (e) => e.error,
          'error',
          MealPlanLogError.needsNutrition,
        ),
      ),
    );
  });

  test('values entered when logging complete a free-text item', () async {
    final item = await plans.addFreeText(
      name: 'Something',
      date: week,
      mealType: 'lunch',
      servings: 2,
    );
    await plans.logItem(
      item,
      now: DateTime(2026, 12, 14, 13),
      nutritionPerServing: const NutritionInfo(
        calories: 250,
        protein: 10,
        carbs: 30,
        fat: 8,
      ),
    );
    final log = (await dishes.getDishLogsForDate(week)).single;
    expect(log.calories, 500);
    expect(log.protein, 20);
  });

  test('a deleted dish is logged from the snapshot', () async {
    final oats = await dishes.saveDish(_dish());
    final item = await plans.addDish(
      dish: oats,
      date: week,
      mealType: 'breakfast',
    );
    await dishes.deleteDish(oats.id);
    await plans.logItem(item, now: DateTime(2026, 12, 14, 9));
    final log = (await dishes.getDishLogsForDate(week)).single;
    expect(log.dishName, 'Oats');
    expect(log.calories, 300);
  });

  test('totals describe planned nutrition per day', () async {
    final oats = await dishes.saveDish(_dish());
    await plans.addDish(dish: oats, date: week, mealType: 'breakfast');
    await plans.addFreeText(name: 'Unknown', date: week, mealType: 'lunch');
    final items = await plans.itemsInRange(week);

    final edited = _dish(kcal: 400);
    final totals = plannedTotalsByDay(items, dishes: {edited.id: edited});
    final monday = totals[MealPlanItem.dateKeyOf(week)]!;
    expect(monday.nutrition.calories, 400);
    expect(monday.itemCount, 2);
    expect(monday.itemsWithoutNutrition, 1);
  });

  test('export round trip and import validation', () async {
    await plans.addFreeText(
      name: 'Soup',
      date: week,
      mealType: 'dinner',
      servings: 1.5,
      source: MealPlanSource.ai,
    );
    final exported = (await plans.allItems()).map((i) => i.toJson()).toList();

    await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
    final result = await plans.importItems([
      ...exported,
      {'id': 'bad', 'date': '2026-02-30', 'mealType': 'lunch', 'name': 'X'},
      {'id': 'bad2', 'date': '2026-12-15', 'mealType': 'brunch', 'name': 'X'},
      'not a map',
    ]);
    expect(result.imported, 1);
    expect(result.invalid, 3);

    final restored = (await plans.allItems()).single;
    expect(restored.name, 'Soup');
    expect(restored.servings, 1.5);
    expect(restored.source, MealPlanSource.ai);

    final again = await plans.importItems(exported);
    expect(again.imported, 0);
    expect(again.duplicates, 1);
  });

  test('week start follows the locale first day', () {
    final wednesday = DateTime(2026, 12, 16, 13);
    expect(weekStartFor(wednesday, 1), DateTime(2026, 12, 14));
    expect(weekStartFor(wednesday, 0), DateTime(2026, 12, 13));
    expect(weekStartFor(DateTime(2026, 12, 13), 1), DateTime(2026, 12, 7));
  });
}
