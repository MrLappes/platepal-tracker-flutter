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

/// Steps within this share of the estimate are left out: they would look
/// like the estimate itself.
const double nearStepShare = 0.15;

/// The chips after the estimate chip: the fixed steps for [estimateGrams]
/// without those within [nearStepShare] of it.
List<double> offeredWeightSteps(double estimateGrams) => [
  for (final step in weightStepsFor(estimateGrams))
    if ((step - estimateGrams).abs() > nearStepShare * estimateGrams) step,
];

/// The grams the estimate chip shows ("~300 g").
double estimateChipGrams(double estimateGrams) {
  final rounded = estimateGrams.roundToDouble();
  return rounded < 1 ? 1 : rounded;
}

/// Grams of the chip that is selected while the dish weighs [totalGrams]:
/// the estimate chip or a step that equals the total, else null. A typed
/// weight is selected on its own, so then no chip is.
double? selectedWeight(WeightCheckState state, double totalGrams) {
  if (state.source == WeightSource.typed) return null;
  final chips = [
    estimateChipGrams(state.estimatedGrams),
    ...offeredWeightSteps(state.estimatedGrams),
  ];
  return chips.where((g) => (g - totalGrams).abs() < 0.5).firstOrNull;
}

/// Total weight of [dish] in g, with every ingredient counted by the grams
/// the calories of a chat dish use ([ingredientGrams]): ml as g, spoons, cups
/// and pieces by household size. Null only when no weight can be derived: no
/// ingredients, or an amount that is not a number.
double? dishWeightGrams(ProcessedDish dish) {
  if (dish.ingredients.isEmpty) return null;
  var total = 0.0;
  for (final i in dish.ingredients) {
    if (!i.amount.isFinite || i.amount < 0) return null;
    total += ingredientGrams(i.amount, i.unit);
  }
  return total;
}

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

/// [dish] after the user chose [grams] as its total. Choosing the estimate goes
/// back to the original dish. Any other total scales the dish as shown, so an
/// ingredient the user changed keeps its share; only a dish without any weight
/// left is scaled from the original.
ProcessedDish? withTotalWeight(
  ProcessedDish dish,
  WeightCheckState state,
  double grams,
) {
  final original = state.original;
  if (original != null && grams == state.estimatedGrams) return original;
  final empty = (dishWeightGrams(dish) ?? 0) <= 0;
  return scaleDishToWeight(empty ? original ?? dish : dish, grams);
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
  final perUnit = ingredientGrams(1, ingredient.unit);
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
    case 'g':
    case 'gram':
    case 'grams':
    case 'ml':
      return 10;
    case 'oz':
    case 'ounce':
    case 'ounces':
    case 'tbsp':
    case 'tablespoon':
    case 'tablespoons':
    case 'tsp':
    case 'teaspoon':
    case 'teaspoons':
      return 0.5;
    case 'kg':
    case 'l':
      return 0.1;
    case 'cup':
    case 'cups':
    case 'lb':
      return 0.25;
    default:
      return 1;
  }
}

/// The rule that keeps the card from overwriting anybody's edit: a saved copy
/// of a dish may be replaced by the card's adjusted dish only while it still
/// carries the card's own update time. Any save on the dish screen sets a new
/// one, and from then on the saved dish is left alone.
bool isUntouchedCopy(DateTime savedUpdatedAt, DateTime cardUpdatedAt) =>
    savedUpdatedAt.isAtSameMomentAs(cardUpdatedAt);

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

  /// The dish as estimated: what the estimate chip goes back to, and what a
  /// total is scaled from when every ingredient was set to 0 g.
  final ProcessedDish? original;

  const WeightCheckState({
    required this.estimatedGrams,
    this.confirmedGrams,
    this.source,
    this.original,
  });

  WeightCheckState copyWith({double? confirmedGrams, WeightSource? source}) =>
      WeightCheckState(
        estimatedGrams: estimatedGrams,
        confirmedGrams: confirmedGrams,
        source: source ?? this.source,
        original: original,
      );

  /// The calories lose their "~": the user settled the amount, or logged it.
  bool get isConfirmed => source != null;

  /// The user really chose the amount (not just logged the estimate).
  bool get isUserConfirmed => source != null && source != WeightSource.logged;

  Map<String, dynamic> toJson() => {
    'estimatedGrams': estimatedGrams,
    if (confirmedGrams != null) 'confirmedGrams': confirmedGrams,
    if (source != null) 'source': source!.name,
    if (original != null) 'original': original!.toJson(),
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
    ProcessedDish? original;
    try {
      final stored = raw['original'];
      if (stored is Map) {
        original = ProcessedDish.fromJson(Map<String, dynamic>.from(stored));
      }
    } catch (_) {
      original = null;
    }
    return WeightCheckState(
      estimatedGrams: estimated.toDouble(),
      confirmedGrams:
          confirmed is num && confirmed.isFinite ? confirmed.toDouble() : null,
      source: WeightSource.values.where((s) => s.name == name).firstOrNull,
      original: original,
    );
  }
}
