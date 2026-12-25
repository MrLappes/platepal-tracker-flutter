import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/models/dish_models.dart';
import 'package:platepal_tracker/services/chat/food_photo_dish.dart';
import 'package:platepal_tracker/services/chat/food_photo_service.dart';
import 'package:platepal_tracker/utils/unit_conversion.dart';
import 'package:platepal_tracker/utils/weight_check.dart';

FoodPhotoIngredient _ing(
  String id,
  String en,
  double grams,
  double kcal, {
  String? de,
  String? es,
  double protein = 1,
  double carbs = 2,
  double fat = 0.5,
}) => FoodPhotoIngredient(
  id: id,
  names: {'en': en, if (de != null) 'de': de, if (es != null) 'es': es},
  grams: grams,
  kcal: kcal,
  protein: protein,
  carbs: carbs,
  fat: fat,
);

/// Rounded values like the backend sends: the sums differ from the totals.
FoodPhotoAnalysis _analysis() => FoodPhotoAnalysis(
  model: 'calorie-lens',
  ingredients: [
    _ing('white_rice', 'white rice', 180.3, 234.4,
        de: 'weißer Reis', es: 'arroz blanco', protein: 4.3, carbs: 51, fat: 0.4),
    _ing('chicken', 'chicken', 119.8, 197.7,
        de: 'Hähnchen', es: 'pollo', protein: 30, carbs: 0, fat: 8),
    _ing('broccoli', 'broccoli', 40.2, 13.6, protein: 1.1, carbs: 2.4, fat: 0.1),
  ],
  totalGrams: 340.3,
  totalKcal: 445.7,
  totalProtein: 35.4,
  totalCarbs: 53.4,
  totalFat: 8.5,
);

void main() {
  group('buildFoodPhotoDish', () {
    test('dish totals are the totals of the response, exactly', () {
      final dish = buildFoodPhotoDish(_analysis(), languageCode: 'en');
      expect(dish.totalNutrition.calories, 445.7);
      expect(dish.totalNutrition.protein, 35.4);
      expect(dish.totalNutrition.carbs, 53.4);
      expect(dish.totalNutrition.fat, 8.5);
    });

    test('per-100 g values give every ingredient its own values back', () {
      final analysis = _analysis();
      final dish = buildFoodPhotoDish(analysis, languageCode: 'en');
      var kcal = 0.0;
      for (var i = 0; i < dish.ingredients.length; i++) {
        final ingredient = dish.ingredients[i];
        final source = analysis.ingredients[i];
        expect(ingredient.unit, 'g');
        expect(ingredient.amount, source.grams);
        final grams = ingredientGrams(ingredient.amount, ingredient.unit);
        final contribution = ingredient.nutrition! * (grams / 100);
        expect(contribution.calories, closeTo(source.kcal, 1e-9));
        expect(contribution.protein, closeTo(source.protein, 1e-9));
        expect(contribution.carbs, closeTo(source.carbs, 1e-9));
        expect(contribution.fat, closeTo(source.fat, 1e-9));
        kcal += contribution.calories;
      }
      // Rounding below 1 kcal between the sum and the response total.
      expect((kcal - dish.totalNutrition.calories).abs(), lessThan(1));
    });

    test('the weight of the dish is the weight the model gave', () {
      final dish = buildFoodPhotoDish(_analysis(), languageCode: 'en');
      expect(dishWeightGrams(dish), closeTo(340.3, 1));
    });

    test('ingredient names follow the app language', () {
      String names(String lang) => buildFoodPhotoDish(
        _analysis(),
        languageCode: lang,
      ).ingredients.map((i) => i.name).join('|');
      expect(names('en'), 'white rice|chicken|broccoli');
      expect(names('de'), 'weißer Reis|Hähnchen|broccoli');
      expect(names('es'), 'arroz blanco|pollo|broccoli');
    });

    test('a new dish with its own id every time, and the given name', () {
      final a = buildFoodPhotoDish(_analysis(), languageCode: 'en', name: ' Bowl ');
      final b = buildFoodPhotoDish(_analysis(), languageCode: 'en', name: 'Bowl');
      expect(a.name, 'Bowl');
      expect(a.id, isNot(b.id));
      expect(a.ingredients.first.id, isNot(b.ingredients.first.id));
    });

    test('without a usable name the largest ingredients name the dish', () {
      for (final name in [null, '', '   ']) {
        final dish = buildFoodPhotoDish(
          _analysis(),
          languageCode: 'de',
          name: name,
        );
        expect(dish.name, 'weißer Reis, Hähnchen, broccoli');
      }
    });

    test('survives a stored message: the JSON round trip keeps everything', () {
      final dish = buildFoodPhotoDish(_analysis(), languageCode: 'en', name: 'Bowl');
      final back = ProcessedDish.fromJson(dish.toJson());
      expect(back.totalNutrition.calories, 445.7);
      expect(back.ingredients, hasLength(3));
    });
  });

  group('foodPhotoFacts', () {
    test('lists every ingredient in the app language with its numbers', () {
      final facts = foodPhotoFacts(_analysis(), 'de');
      expect(facts, contains('- weißer Reis: 180.3 g, 234.4 kcal'));
      expect(facts, contains('- Hähnchen: 119.8 g, 197.7 kcal'));
      expect(facts, contains('Total: 340.3 g, 445.7 kcal'));
    });

    test('tells the chat model to name the dish and write the reply only', () {
      final facts = foodPhotoFacts(_analysis(), 'en');
      expect(facts, contains('fixed facts'));
      expect(facts, contains('short, natural dish name'));
      expect(facts, contains('Do not write any calorie'));
      expect(facts, contains('Do not reference a saved dish'));
    });
  });

  group('replyContradicts', () {
    final analysis = _analysis();

    test('text without numbers is fine', () {
      expect(replyContradicts('Looks like a tasty rice bowl!', analysis), isFalse);
      expect(replyContradicts('', analysis), isFalse);
    });

    test('the dish calories and grams are fine, within rounding', () {
      expect(replyContradicts('That is about 446 kcal.', analysis), isFalse);
      expect(replyContradicts('Roughly 445.7 kcal in total', analysis), isFalse);
      expect(replyContradicts('Total weight 340 g', analysis), isFalse);
      expect(replyContradicts('with 180 g of rice and 120 g chicken', analysis), isFalse);
      expect(replyContradicts('197 Kalorien im Hähnchen', analysis), isFalse);
      expect(replyContradicts('35 g protein', analysis), isFalse);
    });

    test('other calories contradict, in every language and notation', () {
      for (final text in [
        'About 600 kcal.',
        'Das sind etwa 650 Kalorien.',
        'Son unos 520 calorías.',
        'Roughly 800 calories',
        '500kcal',
        '1,200 kcal',
        '1.200 kcal',
        'between 500-600 kcal',
        '1800 kJ',
        '600 cal',
        'Kalorien: 700 kcal',
      ]) {
        expect(replyContradicts(text, analysis), isTrue, reason: text);
      }
    });

    test('other weights contradict', () {
      for (final text in [
        'a plate of 500 g',
        'etwa 450 Gramm',
        'unos 500 gramos',
        '0.5 kg',
        '15 grams of salt',
        '300g of rice',
      ]) {
        expect(replyContradicts(text, analysis), isTrue, reason: text);
      }
    });

    test('numbers without a unit and other words are not looked at', () {
      expect(replyContradicts('Dish number 3 of 5 today', analysis), isFalse);
      expect(replyContradicts('Take 2 minutes, at 180 degrees', analysis), isFalse);
      expect(replyContradicts('a gigantic gram-free meal', analysis), isFalse);
    });

    test('the first mismatch is enough', () {
      expect(
        replyContradicts('446 kcal, but really 900 kcal', analysis),
        isTrue,
      );
    });
  });

  test('food the model could not identify never names the dish', () {
    Map<String, Object> row(String id, String de, double grams) => {
      'id': id,
      'name': {'en': id, 'de': de, 'es': id},
      'grams': grams,
      'kcal': grams,
      'protein_g': 1.0,
      'carb_g': 1.0,
      'fat_g': 1.0,
      'confidence': 0.9,
    };
    final analysis =
        FoodPhotoAnalysis.tryParse({
          'model': 'calorie-lens',
          'recognized': true,
          'ingredients': [
            row('rice', 'Reis', 100),
            row('other', 'Sonstiges (nicht erkannt)', 150),
          ],
          'totals': {
            'grams': 250.0,
            'kcal': 250.0,
            'protein_g': 2.0,
            'carb_g': 2.0,
            'fat_g': 2.0,
          },
        })!;
    final dish = buildFoodPhotoDish(analysis, languageCode: 'de');
    expect(dish.name, 'Reis');
    expect(dish.ingredients, hasLength(2));
    expect(dish.totalNutrition.calories, 250);
  });
}
