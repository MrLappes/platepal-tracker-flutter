import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/models/dish_models.dart';
import 'package:platepal_tracker/utils/weight_check.dart';

FoodIngredient ing(
  String id,
  double amount, {
  String unit = 'g',
  BasicNutrition? per100,
}) => FoodIngredient(
  id: id,
  name: id,
  amount: amount,
  unit: unit,
  nutrition: per100,
);

ProcessedDish dish(
  List<FoodIngredient> ingredients, {
  double kcal = 500,
  double protein = 30,
}) => ProcessedDish(
  id: 'd',
  name: 'Bowl',
  ingredients: ingredients,
  totalNutrition: BasicNutrition(
    calories: kcal,
    protein: protein,
    carbs: 40,
    fat: 20,
  ),
  createdAt: DateTime(2026, 12, 1),
  updatedAt: DateTime(2026, 12, 1),
);

const rice = BasicNutrition(calories: 130, protein: 3, carbs: 28, fat: 0);

void main() {
  group('dishWeightGrams', () {
    test('sums g, kg, ml and l', () {
      final d = dish([
        ing('a', 200),
        ing('b', 0.1, unit: 'kg'),
        ing('c', 50, unit: 'ml'),
      ]);
      expect(dishWeightGrams(d), closeTo(350, 1e-9));
    });

    test('counts spoons, cups and pieces with the grams of the calories', () {
      final d = dish([
        ing('a', 300),
        ing('oil', 1, unit: 'tbsp'),
        ing('b', 2, unit: 'tsp'),
        ing('c', 0.5, unit: 'cup'),
        ing('d', 1, unit: 'piece'),
        ing('e', 20, unit: 'pinch'),
      ]);
      expect(dishWeightGrams(d), closeTo(300 + 15 + 10 + 120 + 100 + 20, 1e-9));
    });

    test('is null without ingredients', () {
      expect(dishWeightGrams(dish([])), isNull);
    });

    test('is zero when every known amount is zero', () {
      expect(dishWeightGrams(dish([ing('a', 0), ing('b', 0)])), 0);
    });

    test('is null for non finite amounts', () {
      expect(dishWeightGrams(dish([ing('a', double.nan)])), isNull);
    });
  });

  group('steps', () {
    test('normal steps', () {
      expect(weightStepsFor(300), [150, 250, 400, 600]);
      expect(weightStepsFor(100), [150, 250, 400, 600]);
    });
    test('small steps below 100 g', () {
      expect(weightStepsFor(99.9), [25, 50, 100, 150]);
      expect(weightStepsFor(0), [25, 50, 100, 150]);
    });
    test('offered steps leave out those within 15 % of the estimate', () {
      expect(offeredWeightSteps(300), [150, 250, 400, 600]);
      expect(offeredWeightSteps(280), [150, 400, 600]);
      expect(offeredWeightSteps(250), [150, 400, 600]);
      expect(offeredWeightSteps(420), [150, 250, 600]);
      expect(offeredWeightSteps(150), [250, 400, 600]);
      expect(offeredWeightSteps(48), [25, 100, 150]);
    });
    test('an estimate above the last step keeps all steps', () {
      expect(offeredWeightSteps(800), [150, 250, 400, 600]);
      expect(offeredWeightSteps(650), [150, 250, 400]);
    });
    test('the estimate chip is the rounded estimate', () {
      expect(estimateChipGrams(299.6), 300);
      expect(estimateChipGrams(0.2), 1);
    });
  });

  group('scaleDishToWeight', () {
    test('scales amounts and nutrition in proportion', () {
      final d = dish([ing('a', 100), ing('b', 100, per100: rice)]);
      final s = scaleDishToWeight(d, 400)!;
      expect(s.ingredients.map((i) => i.amount), [200, 200]);
      expect(s.totalNutrition.calories, closeTo(1000, 1e-9));
      expect(s.totalNutrition.protein, closeTo(60, 1e-9));
      expect(s.ingredients[1].nutrition!.calories, 130);
      expect(dishWeightGrams(s), closeTo(400, 0.05));
    });

    test('keeps mismatching stored totals proportional', () {
      final d = dish([ing('a', 100)], kcal: 999);
      expect(
        scaleDishToWeight(d, 50)!.totalNutrition.calories,
        closeTo(499.5, 1e-9),
      );
    });

    test('keeps units of mixed g and ml dishes', () {
      final d = dish([ing('a', 100), ing('b', 100, unit: 'ml')]);
      final s = scaleDishToWeight(d, 100)!;
      expect(s.ingredients.map((i) => i.unit), ['g', 'ml']);
      expect(s.ingredients.map((i) => i.amount), [50, 50]);
    });

    test('scales spoons and pieces in their own unit', () {
      final d = dish([
        ing('a', 300),
        ing('oil', 1, unit: 'tbsp', per100: rice),
        ing('egg', 1, unit: 'piece'),
      ]);
      // 415 g in total.
      final s = scaleDishToWeight(d, 830)!;
      expect(s.ingredients.map((i) => i.amount), [600, 2, 2]);
      expect(s.ingredients.map((i) => i.unit), ['g', 'tbsp', 'piece']);
      expect(dishWeightGrams(s), closeTo(830, 0.01));
    });

    test('returns null when scaling is impossible', () {
      expect(scaleDishToWeight(dish([]), 100), isNull);
      expect(scaleDishToWeight(dish([ing('a', 0)]), 100), isNull);
      expect(scaleDishToWeight(dish([ing('a', 100)]), 0), isNull);
      expect(scaleDishToWeight(dish([ing('a', 100)]), -5), isNull);
      expect(scaleDishToWeight(dish([ing('a', 100)]), double.nan), isNull);
    });

    test('caps very large totals', () {
      final s = scaleDishToWeight(dish([ing('a', 100)]), 1e9)!;
      expect(dishWeightGrams(s), closeTo(maxDishGrams, 0.5));
    });
  });

  group('withIngredientAmount', () {
    test('uses the ingredient nutrition per 100 g', () {
      final d = dish([ing('a', 100), ing('b', 100, per100: rice)], kcal: 400);
      final s = withIngredientAmount(d, 1, 200)!;
      expect(s.ingredients[1].amount, 200);
      expect(s.ingredients[0].amount, 100);
      expect(s.totalNutrition.calories, closeTo(530, 1e-9));
      expect(s.totalNutrition.carbs, closeTo(68, 1e-9));
      expect(dishWeightGrams(s), 300);
    });

    test('handles other units of the ingredient', () {
      final d = dish([
        ing('a', 100),
        ing('b', 0.1, unit: 'kg', per100: rice),
      ], kcal: 400);
      final s = withIngredientAmount(d, 1, 0.2)!;
      expect(s.totalNutrition.calories, closeTo(530, 1e-9));
    });

    test('without ingredient nutrition uses the dish density', () {
      final d = dish([ing('a', 100), ing('b', 100)], kcal: 400);
      final s = withIngredientAmount(d, 0, 150)!;
      expect(s.totalNutrition.calories, closeTo(500, 1e-9));
    });

    test(
      'a change to 0 g removes the contribution and never goes negative',
      () {
        final d = dish([ing('a', 100), ing('b', 100, per100: rice)], kcal: 100);
        final s = withIngredientAmount(d, 1, 0)!;
        expect(s.ingredients[1].amount, 0);
        expect(s.totalNutrition.calories, 0);
        expect(s.totalNutrition.fat, greaterThanOrEqualTo(0));
        expect(dishWeightGrams(s), 100);
      },
    );

    test('everything at 0 g keeps a weight of 0', () {
      final s = withIngredientAmount(dish([ing('a', 100)]), 0, 0)!;
      expect(dishWeightGrams(s), 0);
      expect(s.totalNutrition.calories, 0);
    });

    test('works in spoons: 1 tbsp is 15 g', () {
      final d = dish([
        ing('a', 100),
        ing(
          'oil',
          1,
          unit: 'tbsp',
          per100: const BasicNutrition(
            calories: 800,
            protein: 0,
            carbs: 0,
            fat: 90,
          ),
        ),
      ], kcal: 500);
      final s = withIngredientAmount(d, 1, 2)!;
      expect(dishWeightGrams(s), 130);
      expect(s.totalNutrition.calories, closeTo(620, 1e-9));
      expect(s.ingredients[1].unit, 'tbsp');
    });

    test('rejects bad input', () {
      final d = dish([ing('a', 100)]);
      expect(withIngredientAmount(d, 3, 10), isNull);
      expect(withIngredientAmount(d, -1, 10), isNull);
      expect(withIngredientAmount(d, 0, -1), isNull);
      expect(withIngredientAmount(d, 0, double.infinity), isNull);
      expect(withIngredientAmount(dish([]), 0, 2), isNull);
    });

    test('caps very large amounts', () {
      final s = withIngredientAmount(dish([ing('a', 100)]), 0, 1e9)!;
      expect(s.ingredients[0].amount, maxDishGrams);
    });
  });

  group('ingredientStep', () {
    test('depends on the unit', () {
      expect(ingredientStep('g'), 10);
      expect(ingredientStep('ml'), 10);
      expect(ingredientStep('oz'), 0.5);
      expect(ingredientStep('kg'), 0.1);
      expect(ingredientStep('l'), 0.1);
      expect(ingredientStep('tbsp'), 0.5);
      expect(ingredientStep('tsp'), 0.5);
      expect(ingredientStep('cup'), 0.25);
      expect(ingredientStep('piece'), 1);
      expect(ingredientStep('slices'), 1);
      expect(ingredientStep('clove'), 1);
    });
  });

  group('parseWeightInput', () {
    test('accepts comma and dot', () {
      expect(parseWeightInput('320'), 320);
      expect(parseWeightInput('320,5'), 320.5);
      expect(parseWeightInput(' 12.25 '), 12.25);
    });
    test('rejects empty, zero, negative and text', () {
      expect(parseWeightInput(''), isNull);
      expect(parseWeightInput('0'), isNull);
      expect(parseWeightInput('-4'), isNull);
      expect(parseWeightInput('abc'), isNull);
    });
  });

  group('WeightCheckState', () {
    test('round trips and tells real confirmation from logging', () {
      const s = WeightCheckState(
        estimatedGrams: 310,
        confirmedGrams: 400,
        source: WeightSource.chip,
      );
      final back = WeightCheckState.fromJson(s.toJson());
      expect(back.estimatedGrams, 310);
      expect(back.confirmedGrams, 400);
      expect(back.source, WeightSource.chip);
      expect(back.isConfirmed, isTrue);
      expect(back.isUserConfirmed, isTrue);

      const logged = WeightCheckState(
        estimatedGrams: 310,
        source: WeightSource.logged,
      );
      expect(logged.isConfirmed, isTrue);
      expect(logged.isUserConfirmed, isFalse);
      expect(logged.confirmedGrams, isNull);
      expect(
        WeightCheckState.fromJson(logged.toJson()).source,
        WeightSource.logged,
      );

      expect(const WeightCheckState(estimatedGrams: 1).isConfirmed, isFalse);
    });

    test('keeps the original estimate dish', () {
      final original = dish([ing('a', 100)]);
      final s = WeightCheckState(estimatedGrams: 100, original: original);
      final back = WeightCheckState.fromJson(s.toJson());
      expect(back.original!.ingredients.single.amount, 100);
      expect(back.original!.id, 'd');
      expect(
        WeightCheckState.tryParse({
          'estimatedGrams': 100,
          'original': {'broken': true},
        })!.original,
        isNull,
      );
    });

    test('ignores broken stored data', () {
      expect(WeightCheckState.tryParse(null), isNull);
      expect(WeightCheckState.tryParse('x'), isNull);
      expect(WeightCheckState.tryParse({'estimatedGrams': 'a'}), isNull);
      expect(
        WeightCheckState.tryParse({
          'estimatedGrams': 200,
          'source': 'zzz',
        })!.source,
        isNull,
      );
    });
  });

  group('selectedWeight', () {
    const state = WeightCheckState(estimatedGrams: 299.6);

    test('the estimate chip is selected at the start', () {
      expect(selectedWeight(state, 299.6), 300);
    });
    test('a step is selected when the total equals it', () {
      expect(selectedWeight(state, 400), 400);
      expect(selectedWeight(state, 399.7), 400);
    });
    test('nothing is selected when the total hits no chip', () {
      expect(selectedWeight(state, 310), isNull);
      expect(selectedWeight(state, 0), isNull);
    });
    test('a step within 15 % of the estimate is no chip', () {
      expect(selectedWeight(state, 250), 250);
      expect(
        selectedWeight(const WeightCheckState(estimatedGrams: 280), 250),
        isNull,
      );
    });
    test('a typed weight is selected on its own, never a chip', () {
      const typed = WeightCheckState(
        estimatedGrams: 300,
        confirmedGrams: 400,
        source: WeightSource.typed,
      );
      expect(selectedWeight(typed, 400), isNull);
    });
  });

  group('scaling from the original estimate', () {
    test('chips work again after every ingredient was set to 0 g', () {
      final original = dish([
        ing('a', 200, per100: rice),
        ing('oil', 1, unit: 'tbsp'),
      ], kcal: 400);
      var current = original;
      for (var i = 0; i < 2; i++) {
        current = withIngredientAmount(current, i, 0)!;
      }
      expect(dishWeightGrams(current), 0);
      expect(scaleDishToWeight(current, 215), isNull);
      final back = scaleDishToWeight(original, 430)!;
      expect(back.ingredients.map((i) => i.amount), [400, 2]);
      expect(back.totalNutrition.calories, closeTo(800, 1e-9));
    });

    test('scaling twice from the original does not drift', () {
      final original = dish([ing('a', 100), ing('b', 33.333)]);
      final once = scaleDishToWeight(original, 777)!;
      final again = scaleDishToWeight(original, 777)!;
      expect(
        again.ingredients.map((i) => i.amount),
        once.ingredients.map((i) => i.amount),
      );
    });
  });

  group('isUntouchedCopy', () {
    final at = DateTime(2026, 12, 23, 12, 0, 0, 123, 456);
    test('a saved copy with the same update time is the card\'s own', () {
      expect(isUntouchedCopy(DateTime.parse(at.toIso8601String()), at), isTrue);
    });
    test('an edit on the dish screen moves the update time', () {
      expect(isUntouchedCopy(at.add(const Duration(seconds: 5)), at), isFalse);
    });
  });
}
