import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../models/dish.dart';
import '../../models/meal_plan.dart';
import '../../models/meal_type.dart';
import 'database_service.dart';
import 'dish_service.dart';

/// Why a planned item could not be logged.
enum MealPlanLogError {
  /// A free-text item without nutrition values; open the quick add form.
  needsNutrition,

  /// The planned dish was deleted and the item has no snapshot to log.
  dishMissing,
}

class MealPlanLogException implements Exception {
  const MealPlanLogException(this.error);

  final MealPlanLogError error;

  @override
  String toString() => 'MealPlanLogException(${error.name})';
}

/// Result of importing the `mealPlans` export section.
class MealPlanImportResult {
  const MealPlanImportResult({
    required this.imported,
    required this.duplicates,
    required this.invalid,
  });

  final int imported;
  final int duplicates;
  final int invalid;
}

/// Weekly meal plans, stored only in the local database (`meal_plan_items`).
class MealPlanService {
  MealPlanService({DatabaseService? databaseService, DishService? dishService})
    : _databaseService = databaseService ?? DatabaseService.instance,
      _dishService = dishService ?? DishService();

  static const String table = 'meal_plan_items';

  /// Most items accepted per day and meal, so a runaway import or proposal
  /// cannot flood a plan.
  static const int maxItemsPerSlot = 20;

  final DatabaseService _databaseService;
  final DishService _dishService;

  static const Uuid _uuid = Uuid();

  Future<Database> get _db => _databaseService.database;

  static int _mealOrder(String mealType) {
    final index = MealType.values.indexWhere((t) => t.name == mealType);
    return index == -1 ? MealType.values.length : index;
  }

  static int compareItems(MealPlanItem a, MealPlanItem b) {
    final byDate = a.dateKey.compareTo(b.dateKey);
    if (byDate != 0) return byDate;
    final byMeal = _mealOrder(a.mealType).compareTo(_mealOrder(b.mealType));
    if (byMeal != 0) return byMeal;
    final byPosition = a.position.compareTo(b.position);
    if (byPosition != 0) return byPosition;
    return a.createdAt.compareTo(b.createdAt);
  }

  /// Items on the [days] local days from [start], in day, meal and position
  /// order.
  Future<List<MealPlanItem>> itemsInRange(
    DateTime start, {
    int days = 7,
  }) async {
    final first = MealPlanItem.dayOf(start);
    final last = DateTime(first.year, first.month, first.day + days - 1);
    final rows = await (await _db).query(
      table,
      where: 'plan_date >= ? AND plan_date <= ?',
      whereArgs: [MealPlanItem.dateKeyOf(first), MealPlanItem.dateKeyOf(last)],
    );
    return rows.map(MealPlanItem.fromDbMap).toList()..sort(compareItems);
  }

  Future<List<MealPlanItem>> allItems() async {
    final rows = await (await _db).query(table);
    return rows.map(MealPlanItem.fromDbMap).toList()..sort(compareItems);
  }

  Future<int> _nextPosition(
    DatabaseExecutor db,
    String dateKey,
    String mealType,
  ) async {
    final result = await db.rawQuery(
      'SELECT MAX(position) AS p, COUNT(*) AS c FROM $table '
      'WHERE plan_date = ? AND meal_type = ?',
      [dateKey, mealType],
    );
    final count = (result.first['c'] as num?)?.toInt() ?? 0;
    if (count >= maxItemsPerSlot) {
      throw StateError('Too many items in this meal');
    }
    final max = (result.first['p'] as num?)?.toInt();
    return max == null ? 0 : max + 1;
  }

  /// Adds a saved dish to the plan.
  Future<MealPlanItem> addDish({
    required Dish dish,
    required DateTime date,
    required String mealType,
    double servings = 1,
    MealPlanSource source = MealPlanSource.user,
  }) => _insert(
    date: date,
    mealType: mealType,
    dishId: dish.id,
    name: dish.name,
    servings: servings,
    nutritionPerServing: dish.nutritionPerServing,
    source: source,
  );

  /// Adds a free-text entry; [nutritionPerServing] may be unknown.
  Future<MealPlanItem> addFreeText({
    required String name,
    required DateTime date,
    required String mealType,
    double servings = 1,
    NutritionInfo? nutritionPerServing,
    MealPlanSource source = MealPlanSource.user,
  }) => _insert(
    date: date,
    mealType: mealType,
    name: name,
    servings: servings,
    nutritionPerServing: nutritionPerServing,
    source: source,
  );

  Future<MealPlanItem> _insert({
    required DateTime date,
    required String mealType,
    String? dishId,
    required String name,
    required double servings,
    NutritionInfo? nutritionPerServing,
    required MealPlanSource source,
  }) async {
    _checkMealType(mealType);
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > MealPlanItem.maxNameLength) {
      throw ArgumentError.value(name, 'name');
    }
    if (!servings.isFinite ||
        servings < MealPlanItem.minServings ||
        servings > MealPlanItem.maxServings) {
      throw ArgumentError.value(servings, 'servings');
    }
    final db = await _db;
    final day = MealPlanItem.dayOf(date);
    final now = DateTime.now();
    late MealPlanItem item;
    await db.transaction((txn) async {
      item = MealPlanItem(
        id: _uuid.v4(),
        date: day,
        mealType: mealType,
        position: await _nextPosition(
          txn,
          MealPlanItem.dateKeyOf(day),
          mealType,
        ),
        dishId: dishId,
        name: trimmed,
        servings: servings,
        nutritionPerServing: nutritionPerServing,
        source: source,
        createdAt: now,
        updatedAt: now,
      );
      await txn.insert(table, item.toDbMap());
    });
    return item;
  }

  static void _checkMealType(String mealType) {
    if (!MealType.values.any((t) => t.name == mealType)) {
      throw ArgumentError.value(mealType, 'mealType');
    }
  }

  /// Moves [item] to the end of another day and/or meal.
  Future<MealPlanItem> moveItem(
    MealPlanItem item, {
    required DateTime date,
    required String mealType,
  }) async {
    _checkMealType(mealType);
    final db = await _db;
    late MealPlanItem moved;
    await db.transaction((txn) async {
      final day = MealPlanItem.dayOf(date);
      moved = item.copyWith(
        date: day,
        mealType: mealType,
        position: await _nextPosition(
          txn,
          MealPlanItem.dateKeyOf(day),
          mealType,
        ),
        updatedAt: DateTime.now(),
      );
      await txn.update(
        table,
        moved.toDbMap(),
        where: 'id = ?',
        whereArgs: [item.id],
      );
    });
    return moved;
  }

  Future<MealPlanItem> updateServings(
    MealPlanItem item,
    double servings,
  ) async {
    if (!servings.isFinite ||
        servings < MealPlanItem.minServings ||
        servings > MealPlanItem.maxServings) {
      throw ArgumentError.value(servings, 'servings');
    }
    final updated = item.copyWith(
      servings: servings,
      updatedAt: DateTime.now(),
    );
    await (await _db).update(
      table,
      updated.toDbMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
    return updated;
  }

  Future<void> deleteItem(String id) async {
    await (await _db).delete(table, where: 'id = ?', whereArgs: [id]);
  }

  /// Removes every item of the 7 days from [weekStart]; returns the count.
  Future<int> clearWeek(DateTime weekStart) async {
    final first = MealPlanItem.dayOf(weekStart);
    final last = DateTime(first.year, first.month, first.day + 6);
    return (await _db).delete(
      table,
      where: 'plan_date >= ? AND plan_date <= ?',
      whereArgs: [MealPlanItem.dateKeyOf(first), MealPlanItem.dateKeyOf(last)],
    );
  }

  /// Adds the items of the week from [fromWeekStart] to the week from
  /// [toWeekStart] (same weekday and meal), after anything already planned
  /// there. Copies are not marked as logged. Returns the number copied.
  Future<int> copyWeek({
    required DateTime fromWeekStart,
    required DateTime toWeekStart,
  }) async {
    final source = await itemsInRange(fromWeekStart);
    if (source.isEmpty) return 0;
    final from = MealPlanItem.dayOf(fromWeekStart);
    final to = MealPlanItem.dayOf(toWeekStart);
    final now = DateTime.now();
    final db = await _db;
    var copied = 0;
    await db.transaction((txn) async {
      for (final item in source) {
        final offset =
            DateTime.utc(
              item.date.year,
              item.date.month,
              item.date.day,
            ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
        final day = DateTime(to.year, to.month, to.day + offset);
        final int position;
        try {
          position = await _nextPosition(
            txn,
            MealPlanItem.dateKeyOf(day),
            item.mealType,
          );
        } on StateError {
          continue;
        }
        final copy = MealPlanItem(
          id: _uuid.v4(),
          date: day,
          mealType: item.mealType,
          position: position,
          dishId: item.dishId,
          name: item.name,
          servings: item.servings,
          nutritionPerServing: item.nutritionPerServing,
          notes: item.notes,
          source: item.source,
          createdAt: now,
          updatedAt: now,
        );
        await txn.insert(table, copy.toDbMap());
        copied++;
      }
    });
    return copied;
  }

  /// Typical time of day for a meal, used when a planned item on another
  /// day is logged.
  static DateTime defaultLogTime(DateTime day, String mealType) {
    final (hour, minute) = switch (mealType) {
      'breakfast' => (8, 0),
      'lunch' => (12, 30),
      'dinner' => (19, 0),
      _ => (15, 30),
    };
    return DateTime(day.year, day.month, day.day, hour, minute);
  }

  /// When "Log this" dates the entry: now for today's items, otherwise the
  /// meal's typical time on the planned day.
  static DateTime logTimeFor(MealPlanItem item, DateTime now) =>
      MealPlanItem.dayOf(now) == item.date
          ? now
          : defaultLogTime(item.date, item.mealType);

  /// Turns [item] into a diary entry for its day through [DishService], so
  /// it gets the usual snapshot and Health Connect behaviour. A dish that
  /// was deleted is logged from the item's snapshot. Throws
  /// [MealPlanLogException]. [nutritionPerServing] fills in values for a
  /// free-text item that has none. Returns the updated item.
  Future<MealPlanItem> logItem(
    MealPlanItem item, {
    DateTime? now,
    NutritionInfo? nutritionPerServing,
  }) async {
    final loggedAt = logTimeFor(item, now ?? DateTime.now());
    final dishId = item.dishId;
    String? logId;
    if (dishId != null && await _dishService.getDishById(dishId) != null) {
      logId = await _dishService.logDish(
        dishId: dishId,
        loggedAt: loggedAt,
        mealType: item.mealType,
        servingSize: item.servings,
      );
    } else {
      final perServing = item.nutritionPerServing ?? nutritionPerServing;
      if (perServing == null) {
        throw MealPlanLogException(
          dishId == null
              ? MealPlanLogError.needsNutrition
              : MealPlanLogError.dishMissing,
        );
      }
      final total = perServing.scaled(item.servings);
      logId = await _dishService.logQuickAdd(
        name: item.name,
        loggedAt: loggedAt,
        mealType: item.mealType,
        calories: total.calories,
        protein: total.protein,
        carbs: total.carbs,
        fat: total.fat,
        fiber: total.fiber,
      );
    }
    return markLogged(item, logId);
  }

  /// Records that [item] was logged as diary entry [logId] (e.g. through the
  /// quick add form).
  Future<MealPlanItem> markLogged(MealPlanItem item, String logId) async {
    final updated = item.copyWith(
      loggedLogId: logId,
      updatedAt: DateTime.now(),
    );
    await (await _db).update(
      table,
      {
        'logged_log_id': logId,
        'updated_at': updated.updatedAt.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [item.id],
    );
    return updated;
  }

  /// Adds a reviewed set of items (e.g. an AI proposal the user saved) in
  /// one transaction, after what is already planned.
  Future<int> addAll(List<MealPlanItem> items) async {
    if (items.isEmpty) return 0;
    final db = await _db;
    final now = DateTime.now();
    var added = 0;
    await db.transaction((txn) async {
      for (final item in items) {
        _checkMealType(item.mealType);
        final int position;
        try {
          position = await _nextPosition(txn, item.dateKey, item.mealType);
        } on StateError {
          continue;
        }
        await txn.insert(
          table,
          MealPlanItem(
            id: _uuid.v4(),
            date: item.date,
            mealType: item.mealType,
            position: position,
            dishId: item.dishId,
            name: item.name,
            servings: item.servings,
            nutritionPerServing: item.nutritionPerServing,
            notes: item.notes,
            source: item.source,
            createdAt: now,
            updatedAt: now,
          ).toDbMap(),
        );
        added++;
      }
    });
    return added;
  }

  /// Imports exported items. Invalid entries are skipped; an existing id is
  /// kept unless [overwrite].
  Future<MealPlanImportResult> importItems(
    List<dynamic> items, {
    bool overwrite = false,
  }) async {
    final db = await _db;
    var imported = 0;
    var duplicates = 0;
    var invalid = 0;
    await db.transaction((txn) async {
      for (final raw in items) {
        final MealPlanItem item;
        try {
          if (raw is! Map) throw const FormatException('not an object');
          item = MealPlanItem.fromJson(Map<String, dynamic>.from(raw));
        } on FormatException {
          invalid++;
          continue;
        }
        final existing = await txn.query(
          table,
          columns: ['id'],
          where: 'id = ?',
          whereArgs: [item.id],
        );
        if (existing.isNotEmpty) {
          duplicates++;
          if (!overwrite) continue;
        }
        await txn.insert(
          table,
          item.toDbMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        imported++;
      }
    });
    return MealPlanImportResult(
      imported: imported,
      duplicates: duplicates,
      invalid: invalid,
    );
  }
}
