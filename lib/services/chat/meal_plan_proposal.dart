import '../../models/dish.dart';
import '../../models/meal_plan.dart';
import '../../models/meal_type.dart';

/// Why a `propose_meal_plan` tool call or a stored proposal was rejected.
enum MealPlanProposalError { noItems, tooManyItems, invalidItems }

class MealPlanProposalException implements Exception {
  const MealPlanProposalException(this.error);

  final MealPlanProposalError error;

  @override
  String toString() => 'MealPlanProposalException(${error.name})';
}

/// One proposed item: [day] 1-7 counts from the first day of the week the
/// user saves the plan into.
class MealPlanProposalEntry {
  const MealPlanProposalEntry({
    required this.day,
    required this.mealType,
    this.dishId,
    required this.name,
    this.servings = 1,
    this.nutritionPerServing,
  });

  final int day;
  final String mealType;
  final String? dishId;
  final String name;
  final double servings;
  final NutritionInfo? nutritionPerServing;

  Map<String, dynamic> toJson() => {
    'day': day,
    'mealType': mealType,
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
  };
}

/// A weekly plan the chat agent suggests. It is shown as a card the user
/// reviews; nothing is saved until the user adds it (see
/// [MealPlanProposal.toItems]).
class MealPlanProposal {
  /// 7 days x 4 meals x 2 items is plenty for one week.
  static const int maxItems = 56;

  const MealPlanProposal(this.entries);

  final List<MealPlanProposalEntry> entries;

  /// Validates the arguments of a `propose_meal_plan` tool call. Invalid
  /// items are dropped; throws [MealPlanProposalException] when none is
  /// left or the list is far too long.
  static MealPlanProposal fromToolArguments(Map<String, dynamic> args) =>
      _parse(args['items'], snakeCase: true);

  /// Reads a proposal stored in chat message metadata, with the same limits.
  static MealPlanProposal fromJson(Map<String, dynamic> json) =>
      _parse(json['entries'], snakeCase: false);

  Map<String, dynamic> toJson() => {
    'entries': [for (final entry in entries) entry.toJson()],
  };

  static MealPlanProposal _parse(Object? raw, {required bool snakeCase}) {
    if (raw is! List || raw.isEmpty) {
      throw const MealPlanProposalException(MealPlanProposalError.noItems);
    }
    if (raw.length > maxItems) {
      throw const MealPlanProposalException(MealPlanProposalError.tooManyItems);
    }
    final entries = <MealPlanProposalEntry>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final entry = _entry(item, snakeCase: snakeCase);
      if (entry != null) entries.add(entry);
    }
    if (entries.isEmpty) {
      throw const MealPlanProposalException(MealPlanProposalError.invalidItems);
    }
    return MealPlanProposal(entries);
  }

  static MealPlanProposalEntry? _entry(Map item, {required bool snakeCase}) {
    final day = item['day'];
    final dayNumber =
        day is num && day == day.roundToDouble() ? day.toInt() : null;
    if (dayNumber == null || dayNumber < 1 || dayNumber > 7) return null;

    final rawMeal = item[snakeCase ? 'meal_type' : 'mealType'];
    final mealType = rawMeal is String ? rawMeal.trim().toLowerCase() : null;
    if (!MealType.values.any((type) => type.name == mealType)) return null;

    final name = _text(item['name'], MealPlanItem.maxNameLength);
    if (name == null) return null;
    final rawDishId = item[snakeCase ? 'dish_id' : 'dishId'];
    final dishId =
        rawDishId == null ? null : _text(rawDishId, MealPlanItem.maxIdLength);
    if (rawDishId != null && dishId == null) return null;

    final servings = _number(item['servings'] ?? 1, MealPlanItem.maxServings);
    if (servings == null || servings < MealPlanItem.minServings) return null;

    NutritionInfo? nutrition;
    final Map source =
        snakeCase ? item : (item['nutritionPerServing'] as Map?) ?? const {};
    if (source['calories'] != null) {
      final calories = _number(source['calories'], MealPlanItem.maxCalories);
      final values = [
        for (final key in ['protein', 'carbs', 'fat', 'fiber'])
          _number(source[key] ?? 0, MealPlanItem.maxGrams),
      ];
      if (calories == null || values.contains(null)) return null;
      nutrition = NutritionInfo(
        calories: calories,
        protein: values[0]!,
        carbs: values[1]!,
        fat: values[2]!,
        fiber: values[3]!,
      );
    }
    return MealPlanProposalEntry(
      day: dayNumber,
      mealType: mealType!,
      dishId: dishId,
      name: name,
      servings: servings,
      nutritionPerServing: nutrition,
    );
  }

  static String? _text(Object? value, int maxLength) {
    if (value is! String) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.length > maxLength) return null;
    return trimmed;
  }

  static double? _number(Object? value, double max) {
    final number = value is num ? value.toDouble() : null;
    if (number == null || !number.isFinite || number < 0 || number > max) {
      return null;
    }
    return number;
  }

  /// Plan items for the week from [weekStart], marked as AI-made. Entries
  /// at the positions in [removed] are left out. A dish id that is not in
  /// [dishes] becomes a free-text item, so a made-up id is never saved.
  List<MealPlanItem> toItems(
    DateTime weekStart, {
    Set<int> removed = const {},
    Map<String, Dish> dishes = const {},
    DateTime? now,
  }) {
    final start = MealPlanItem.dayOf(weekStart);
    final at = now ?? DateTime.now();
    return [
      for (final (index, entry) in entries.indexed)
        if (!removed.contains(index))
          MealPlanItem(
            id: 'proposal-$index',
            date: DateTime(start.year, start.month, start.day + entry.day - 1),
            mealType: entry.mealType,
            dishId: dishes.containsKey(entry.dishId) ? entry.dishId : null,
            name: dishes[entry.dishId]?.name ?? entry.name,
            servings: entry.servings,
            nutritionPerServing:
                dishes[entry.dishId]?.nutritionPerServing ??
                entry.nutritionPerServing,
            source: MealPlanSource.ai,
            createdAt: at,
            updatedAt: at,
          ),
    ];
  }
}
