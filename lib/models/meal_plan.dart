import 'dish.dart';
import 'meal_type.dart';

/// Who put an item into the plan.
enum MealPlanSource {
  user,

  /// Proposed by the AI chat and saved by the user.
  ai;

  static MealPlanSource fromName(Object? value) =>
      value == MealPlanSource.ai.name ? MealPlanSource.ai : MealPlanSource.user;
}

/// One planned food on a local day and meal: either a saved dish ([dishId])
/// or a free-text entry with optional nutrition.
///
/// Name and per-serving nutrition are a snapshot, so the plan stays readable
/// after the dish is edited or deleted. Plans are stored on the device only.
class MealPlanItem {
  static const int maxNameLength = 100;
  static const int maxNotesLength = 500;
  static const int maxIdLength = 128;
  static const double minServings = 0.01;
  static const double maxServings = 20;
  static const double maxCalories = 10000;
  static const double maxGrams = 1000;

  const MealPlanItem({
    required this.id,
    required this.date,
    required this.mealType,
    this.position = 0,
    this.dishId,
    required this.name,
    this.servings = 1,
    this.nutritionPerServing,
    this.notes,
    this.source = MealPlanSource.user,
    this.loggedLogId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  /// Local calendar day (time part is always midnight).
  final DateTime date;

  /// One of [MealType] names.
  final String mealType;

  /// Order inside the day and meal.
  final int position;
  final String? dishId;
  final String name;
  final double servings;

  /// Per serving; null for free-text entries without known nutrition.
  final NutritionInfo? nutritionPerServing;
  final String? notes;
  final MealPlanSource source;

  /// Diary entry created from this item with "Log this", if any.
  final String? loggedLogId;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isDish => dishId != null;
  bool get isLogged => loggedLogId != null;

  /// `yyyy-MM-dd` of [date], the stored form.
  String get dateKey => dateKeyOf(date);

  static DateTime dayOf(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static String dateKeyOf(DateTime date) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-${two(date.month)}-'
        '${two(date.day)}';
  }

  static final RegExp _dateKey = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Parses a `yyyy-MM-dd` key; null if it is not a real date.
  static DateTime? parseDateKey(Object? value) {
    if (value is! String) return null;
    final match = _dateKey.firstMatch(value.trim());
    if (match == null) return null;
    final (y, m, d) = (
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3]!),
    );
    final date = DateTime(y, m, d);
    if (date.year != y || date.month != m || date.day != d) return null;
    return date;
  }

  MealPlanItem copyWith({
    DateTime? date,
    String? mealType,
    int? position,
    double? servings,
    String? name,
    String? loggedLogId,
    bool clearLoggedLogId = false,
    DateTime? updatedAt,
  }) => MealPlanItem(
    id: id,
    date: date != null ? dayOf(date) : this.date,
    mealType: mealType ?? this.mealType,
    position: position ?? this.position,
    dishId: dishId,
    name: name ?? this.name,
    servings: servings ?? this.servings,
    nutritionPerServing: nutritionPerServing,
    notes: notes,
    source: source,
    loggedLogId: clearLoggedLogId ? null : loggedLogId ?? this.loggedLogId,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toDbMap() => {
    'id': id,
    'plan_date': dateKey,
    'meal_type': mealType,
    'position': position,
    'dish_id': dishId,
    'name': name,
    'servings': servings,
    'calories': nutritionPerServing?.calories,
    'protein': nutritionPerServing?.protein,
    'carbs': nutritionPerServing?.carbs,
    'fat': nutritionPerServing?.fat,
    'fiber': nutritionPerServing?.fiber,
    'notes': notes,
    'source': source.name,
    'logged_log_id': loggedLogId,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory MealPlanItem.fromDbMap(Map<String, Object?> row) {
    double? number(String key) => (row[key] as num?)?.toDouble();
    final calories = number('calories');
    return MealPlanItem(
      id: row['id'] as String,
      date: parseDateKey(row['plan_date']) ?? dayOf(DateTime.now()),
      mealType: row['meal_type'] as String,
      position: (row['position'] as num?)?.toInt() ?? 0,
      dishId: row['dish_id'] as String?,
      name: row['name'] as String,
      servings: number('servings') ?? 1,
      nutritionPerServing:
          calories == null
              ? null
              : NutritionInfo(
                calories: calories,
                protein: number('protein') ?? 0,
                carbs: number('carbs') ?? 0,
                fat: number('fat') ?? 0,
                fiber: number('fiber') ?? 0,
              ),
      notes: row['notes'] as String?,
      source: MealPlanSource.fromName(row['source']),
      loggedLogId: row['logged_log_id'] as String?,
      createdAt: DateTime.tryParse('${row['created_at']}') ?? DateTime.now(),
      updatedAt: DateTime.tryParse('${row['updated_at']}') ?? DateTime.now(),
    );
  }

  /// Export form (camelCase keys, like the other export sections).
  Map<String, dynamic> toJson() => {
    'id': id,
    'date': dateKey,
    'mealType': mealType,
    'position': position,
    if (dishId != null) 'dishId': dishId,
    'name': name,
    'servings': servings,
    if (nutritionPerServing != null)
      'nutritionPerServing': {
        'calories': nutritionPerServing!.calories,
        'protein': nutritionPerServing!.protein,
        'carbs': nutritionPerServing!.carbs,
        'fat': nutritionPerServing!.fat,
        'fiber': nutritionPerServing!.fiber,
      },
    if (notes != null) 'notes': notes,
    'source': source.name,
    if (loggedLogId != null) 'loggedLogId': loggedLogId,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  /// Reads an exported item and applies the same limits as the app's own
  /// forms. Throws [FormatException] with the offending field.
  factory MealPlanItem.fromJson(Map<String, dynamic> json) {
    String? text(String key, int maxLength, {bool required = false}) {
      final value = json[key];
      if (value == null) {
        if (required) throw FormatException('missing $key');
        return null;
      }
      if (value is! String) throw FormatException('invalid $key');
      final trimmed = value.trim();
      if (trimmed.length > maxLength) throw FormatException('invalid $key');
      if (trimmed.isEmpty) {
        if (required) throw FormatException('missing $key');
        return null;
      }
      return trimmed;
    }

    double number(Object? value, double max, String key) {
      final n = value is num ? value.toDouble() : null;
      if (n == null || !n.isFinite || n < 0 || n > max) {
        throw FormatException('invalid $key');
      }
      return n;
    }

    final id = text('id', maxIdLength, required: true)!;
    final date = parseDateKey(json['date']);
    if (date == null) throw const FormatException('invalid date');
    final mealType = json['mealType'];
    if (mealType is! String ||
        !MealType.values.any((type) => type.name == mealType)) {
      throw const FormatException('invalid mealType');
    }
    final servings = json['servings'] ?? 1;
    final servingsValue = servings is num ? servings.toDouble() : null;
    if (servingsValue == null ||
        !servingsValue.isFinite ||
        servingsValue < minServings ||
        servingsValue > maxServings) {
      throw const FormatException('invalid servings');
    }
    NutritionInfo? nutrition;
    final rawNutrition = json['nutritionPerServing'];
    if (rawNutrition != null) {
      if (rawNutrition is! Map) {
        throw const FormatException('invalid nutritionPerServing');
      }
      nutrition = NutritionInfo(
        calories: number(
          rawNutrition['calories'] ?? 0,
          maxCalories,
          'calories',
        ),
        protein: number(rawNutrition['protein'] ?? 0, maxGrams, 'protein'),
        carbs: number(rawNutrition['carbs'] ?? 0, maxGrams, 'carbs'),
        fat: number(rawNutrition['fat'] ?? 0, maxGrams, 'fat'),
        fiber: number(rawNutrition['fiber'] ?? 0, maxGrams, 'fiber'),
      );
    }
    final position = json['position'];
    final now = DateTime.now();
    return MealPlanItem(
      id: id,
      date: date,
      mealType: mealType,
      position: position is int && position >= 0 ? position : 0,
      dishId: text('dishId', maxIdLength),
      name: text('name', maxNameLength, required: true)!,
      servings: servingsValue,
      nutritionPerServing: nutrition,
      notes: text('notes', maxNotesLength),
      source: MealPlanSource.fromName(json['source']),
      loggedLogId: text('loggedLogId', maxIdLength),
      createdAt: DateTime.tryParse('${json['createdAt']}') ?? now,
      updatedAt: DateTime.tryParse('${json['updatedAt']}') ?? now,
    );
  }
}

/// Planned nutrition of one day.
class PlannedDayTotals {
  const PlannedDayTotals({
    required this.nutrition,
    required this.itemCount,
    required this.itemsWithoutNutrition,
  });

  static const PlannedDayTotals empty = PlannedDayTotals(
    nutrition: NutritionInfo(calories: 0, protein: 0, carbs: 0, fat: 0),
    itemCount: 0,
    itemsWithoutNutrition: 0,
  );

  final NutritionInfo nutrition;
  final int itemCount;

  /// Free-text items without values, which the totals leave out.
  final int itemsWithoutNutrition;
}

/// Sums planned nutrition per day. A dish item uses the live dish from
/// [dishes] when it still exists, else its snapshot.
Map<String, PlannedDayTotals> plannedTotalsByDay(
  Iterable<MealPlanItem> items, {
  Map<String, Dish> dishes = const {},
}) {
  final sums = <String, List<double>>{};
  final counts = <String, int>{};
  final missing = <String, int>{};
  for (final item in items) {
    final key = item.dateKey;
    counts[key] = (counts[key] ?? 0) + 1;
    final perServing =
        dishes[item.dishId]?.nutritionPerServing ?? item.nutritionPerServing;
    if (perServing == null) {
      missing[key] = (missing[key] ?? 0) + 1;
      continue;
    }
    final total = perServing.scaled(item.servings);
    final s = sums.putIfAbsent(key, () => List<double>.filled(5, 0));
    s[0] += total.calories;
    s[1] += total.protein;
    s[2] += total.carbs;
    s[3] += total.fat;
    s[4] += total.fiber;
  }
  return {
    for (final key in counts.keys)
      key: PlannedDayTotals(
        nutrition: NutritionInfo(
          calories: sums[key]?[0] ?? 0,
          protein: sums[key]?[1] ?? 0,
          carbs: sums[key]?[2] ?? 0,
          fat: sums[key]?[3] ?? 0,
          fiber: sums[key]?[4] ?? 0,
        ),
        itemCount: counts[key]!,
        itemsWithoutNutrition: missing[key] ?? 0,
      ),
  };
}

/// First day of the week containing [date]; [firstDayOfWeekIndex] is
/// `MaterialLocalizations.firstDayOfWeekIndex` (0 = Sunday).
DateTime weekStartFor(DateTime date, int firstDayOfWeekIndex) {
  final day = MealPlanItem.dayOf(date);
  final offset = (day.weekday % 7 - firstDayOfWeekIndex + 7) % 7;
  return DateTime(day.year, day.month, day.day - offset);
}
