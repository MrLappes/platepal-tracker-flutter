import '../models/dish_models.dart';
import 'number_parsing.dart';
import 'unit_conversion.dart';

/// Quick weight check on the card of a dish estimated from a meal photo.
///
/// Everything here is pure: the card keeps the state and persists it.

/// Chips offered for an estimate of 100 g or more, in g. One constant so the
/// steps can be tuned after a user test.
const List<double> weightSteps = [150, 250, 400, 600];

/// Chips for estimates below [smallWeightLimit] (a snack, a drink, a side).
const List<double> smallWeightSteps = [25, 50, 100, 150];

/// Estimates below this use [smallWeightSteps].
const double smallWeightLimit = 100;

/// The step that carries the hint "about a full plate".
const double fullPlateGrams = 400;

/// Upper bound for a total and for one ingredient, in g.
const double maxDishGrams = 10000;

/// Chips for an estimate of [estimateGrams].
List<double> weightStepsFor(double estimateGrams) =>
    estimateGrams < smallWeightLimit ? smallWeightSteps : weightSteps;

/// The chip nearest to [estimateGrams]; the smaller one on a tie.
double nearestWeightStep(double estimateGrams) {
  final steps = weightStepsFor(estimateGrams);
  var best = steps.first;
  for (final step in steps.skip(1)) {
    if ((step - estimateGrams).abs() < (best - estimateGrams).abs()) {
      best = step;
    }
  }
  return best;
}

/// Total weight of [dish] in g (ml counts as g), or null when it cannot be
/// told: no ingredients, or any counted or spoon-measured ingredient.
/// 0 when all amounts are 0.
double? dishWeightGrams(ProcessedDish dish) {
  final total = totalDishWeight(
    dish.ingredients.map((i) => (amount: i.amount, unit: i.unit)),
  );
  if (total != null) return total.amount;
  if (dish.ingredients.isEmpty) return null;
  final allZero = dish.ingredients.every((i) => i.amount == 0);
  if (!allZero) return null;
  final probe = totalDishWeight(
    dish.ingredients.map((i) => (amount: 1.0, unit: i.unit)),
  );
  return probe == null ? null : 0;
}

/// Weight in g of one [unit] of an ingredient.
double _gramsPerUnit(String unit) => nutritionMultiplier(1, unit) * 100;

double _round(double value) => (value * 1000).round() / 1000;

/// Scales every ingredient and the stored totals of [dish] in proportion so
/// that it weighs [targetGrams]. Null when that is not possible (weight
/// unknown or 0, target not a positive number).
ProcessedDish? scaleDishToWeight(ProcessedDish dish, double targetGrams) {
  final current = dishWeightGrams(dish);
  if (current == null || current <= 0) return null;
  if (!(targetGrams > 0) || targetGrams.isNaN) return null;
  final target = targetGrams > maxDishGrams ? maxDishGrams : targetGrams;
  final factor = target / current;
  return dish.copyWith(
    ingredients: [
      for (final i in dish.ingredients)
        i.copyWith(amount: _round(i.amount * factor)),
    ],
    totalNutrition: dish.totalNutrition * factor,
  );
}

/// Sets ingredient [index] of [dish] to [amount] (in the unit of that
/// ingredient) and leaves the others alone. The totals change by what that
/// ingredient contributes: its own nutrition per 100 g when it has one, else
/// the average density of the dish. Null for a bad index or amount.
ProcessedDish? withIngredientAmount(
  ProcessedDish dish,
  int index,
  double amount,
) {
  if (index < 0 || index >= dish.ingredients.length) return null;
  if (!amount.isFinite || amount < 0) return null;
  final before = dishWeightGrams(dish);
  if (before == null) return null;
  final ingredient = dish.ingredients[index];
  final perUnit = _gramsPerUnit(ingredient.unit);
  final limit = maxDishGrams / perUnit;
  final next = _round(amount > limit ? limit : amount);
  final deltaGrams = (next - ingredient.amount) * perUnit;

  final own = ingredient.nutrition;
  final delta =
      own != null
          ? own * (deltaGrams / 100)
          : before > 0
          ? dish.totalNutrition * (deltaGrams / before)
          : BasicNutrition.empty();
  final sum = dish.totalNutrition + delta;
  BasicNutrition floored(BasicNutrition n) => BasicNutrition(
    calories: n.calories < 0 ? 0 : n.calories,
    protein: n.protein < 0 ? 0 : n.protein,
    carbs: n.carbs < 0 ? 0 : n.carbs,
    fat: n.fat < 0 ? 0 : n.fat,
    fiber: n.fiber < 0 ? 0 : n.fiber,
    sugar: n.sugar < 0 ? 0 : n.sugar,
    sodium: n.sodium < 0 ? 0 : n.sodium,
  );
  return dish.copyWith(
    ingredients: [
      for (var i = 0; i < dish.ingredients.length; i++)
        i == index ? ingredient.copyWith(amount: next) : dish.ingredients[i],
    ],
    totalNutrition: floored(sum),
  );
}

/// Amount change of the minus and plus buttons for [unit].
double ingredientStep(String unit) {
  switch (unit.toLowerCase().trim()) {
    case 'oz':
      return 0.5;
    case 'kg':
    case 'l':
      return 0.1;
    default:
      return 10;
  }
}

/// A typed weight, with comma or dot; null unless it is a positive number.
double? parseWeightInput(String input) {
  final value = parseLocalizedDouble(input);
  return value != null && value > 0 ? value : null;
}

/// How the amount was settled.
enum WeightSource {
  /// One of the chips.
  chip,

  /// A weight typed in.
  typed,

  /// An ingredient was changed.
  ingredient,

  /// The dish was logged without touching the amount: the estimate was
  /// accepted, but the user never confirmed an amount.
  logged,
}

/// What is remembered about the weight check of one dish in a chat message.
class WeightCheckState {
  /// Total weight in g the assistant estimated from the photo.
  final double estimatedGrams;

  /// Total weight in g the user confirmed by chip, typed weight or ingredient
  /// change; null while unconfirmed and when only logged.
  final double? confirmedGrams;

  /// How the amount was settled; null while untouched.
  final WeightSource? source;

  const WeightCheckState({
    required this.estimatedGrams,
    this.confirmedGrams,
    this.source,
  });

  /// The calories lose their "~": the user settled the amount, or logged it.
  bool get isConfirmed => source != null;

  /// The user really chose the amount (not just logged the estimate).
  bool get isUserConfirmed => source != null && source != WeightSource.logged;

  Map<String, dynamic> toJson() => {
    'estimatedGrams': estimatedGrams,
    if (confirmedGrams != null) 'confirmedGrams': confirmedGrams,
    if (source != null) 'source': source!.name,
  };

  factory WeightCheckState.fromJson(Map<String, dynamic> json) =>
      tryParse(json)!;

  /// Null when [raw] is not a usable state, so a damaged message still loads.
  static WeightCheckState? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final estimated = raw['estimatedGrams'];
    if (estimated is! num || !estimated.isFinite) return null;
    final confirmed = raw['confirmedGrams'];
    final name = raw['source'];
    return WeightCheckState(
      estimatedGrams: estimated.toDouble(),
      confirmedGrams:
          confirmed is num && confirmed.isFinite ? confirmed.toDouble() : null,
      source: WeightSource.values.where((s) => s.name == name).firstOrNull,
    );
  }
}
