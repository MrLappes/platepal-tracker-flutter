import 'package:uuid/uuid.dart';

import '../../models/dish_models.dart';
import '../../models/meal_type.dart';
import 'food_photo_service.dart';

/// The dish of a photo message built from what the food photo model found.
///
/// Ingredients are in grams; their nutrition is per 100 g (as everywhere in
/// chat dishes), so that each ingredient contributes exactly the values the
/// model gave for its grams. The dish totals are the totals of the response,
/// not recomputed from rounded per-100 g values.
ProcessedDish buildFoodPhotoDish(
  FoodPhotoAnalysis analysis, {
  required String languageCode,
  String? name,
  String? description,
  String? imageUrl,
  MealType? mealType,
  List<String> tags = const [],
  DateTime? now,
}) {
  const uuid = Uuid();
  final time = now ?? DateTime.now();
  final ingredients = [
    for (final ingredient in analysis.ingredients)
      FoodIngredient(
        id: uuid.v4(),
        name: ingredient.nameFor(languageCode),
        amount: ingredient.grams,
        unit: 'g',
        nutrition: BasicNutrition(
          calories: ingredient.kcal * 100 / ingredient.grams,
          protein: ingredient.protein * 100 / ingredient.grams,
          carbs: ingredient.carbs * 100 / ingredient.grams,
          fat: ingredient.fat * 100 / ingredient.grams,
        ),
      ),
  ];
  return ProcessedDish(
    id: uuid.v4(),
    name: _usableName(name) ?? _nameFromIngredients(analysis, languageCode),
    description: description,
    ingredients: ingredients,
    totalNutrition: BasicNutrition(
      calories: analysis.totalKcal,
      protein: analysis.totalProtein,
      carbs: analysis.totalCarbs,
      fat: analysis.totalFat,
    ),
    imageUrl: imageUrl,
    tags: tags,
    mealType: mealType,
    createdAt: time,
    updatedAt: time,
  );
}

String? _usableName(String? name) {
  final trimmed = name?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

/// Name for a dish the chat model gave none: its largest ingredients, without
/// the row for food the model could not identify.
String _nameFromIngredients(FoodPhotoAnalysis analysis, String languageCode) {
  final named = analysis.ingredients.where((i) => i.id != 'other').toList();
  final largest = (named.isEmpty ? [...analysis.ingredients] : named)
    ..sort((a, b) => b.grams.compareTo(a.grams));
  return largest.take(3).map((i) => i.nameFor(languageCode)).join(', ');
}

String _number(double value) {
  final rounded = value.round();
  return (value - rounded).abs() < 0.05
      ? '$rounded'
      : value.toStringAsFixed(1);
}

/// The block that tells the chat model what the food photo model found, as
/// facts it must not change. Ingredient names are in [languageCode].
String foodPhotoFacts(FoodPhotoAnalysis analysis, String languageCode) {
  final lines = [
    for (final i in analysis.ingredients)
      '- ${i.nameFor(languageCode)}: ${_number(i.grams)} g, '
          '${_number(i.kcal)} kcal, protein ${_number(i.protein)} g, '
          'carbs ${_number(i.carbs)} g, fat ${_number(i.fat)} g',
  ];
  return '''
[Food photo analysis - fixed facts]
A specialised food photo model analysed the photo of this message. Its result is final and is shown by the app on the dish card, which is built by the app from these values:
${lines.join('\n')}
Total: ${_number(analysis.totalGrams)} g, ${_number(analysis.totalKcal)} kcal, protein ${_number(analysis.totalProtein)} g, carbs ${_number(analysis.totalCarbs)} g, fat ${_number(analysis.totalFat)} g

Your task for this photo is only:
1. Give the meal a short, natural dish name in the user's language.
2. Write a short, friendly reply in your usual style.
Rules:
- Do not estimate, correct, add or remove ingredients, weights or nutrition values. Where the dish format requires ingredients, copy the list above unchanged.
- Do not write any calorie, kcal, gram or other nutrition numbers in replyText or recommendation. The dish card shows all numbers.
- Create exactly one dish for the photo. Do not reference a saved dish for it.''';
}

final _amount = r'(\d{1,3}(?:[.,]\d{3})+|\d+(?:[.,]\d+)?)';
final _energyUnit = r'(?:kcal|kj|kilo?kalor|kilocalor|kalor|calor|cal(?![a-zà-ÿ]))';
final _massUnit =
    r'(?:kg|grams?|gramm|gramme|gramos?|gramo|grs?|g)(?![a-zà-ÿ])';

final RegExp _energyPattern = RegExp(
  '$_amount\\s*(?:[-–]\\s*$_amount\\s*)?$_energyUnit',
  caseSensitive: false,
);
final RegExp _massPattern = RegExp(
  '$_amount\\s*(?:[-–]\\s*$_amount\\s*)?($_massUnit)',
  caseSensitive: false,
);

double? _parseAmount(String? raw) {
  if (raw == null) return null;
  final thousands = RegExp(r'^\d{1,3}(?:[.,]\d{3})+$').hasMatch(raw);
  return double.tryParse(
    thousands ? raw.replaceAll(RegExp(r'[.,]'), '') : raw.replaceAll(',', '.'),
  );
}

/// Whether [text] states a calorie or gram value that the photographed meal
/// does not have.
///
/// Every number written directly before a calorie unit (kcal, kJ, calories,
/// Kalorien, calorías, ...) must equal, within 1, the total or one ingredient
/// of [analysis]; every number before a weight unit (g, gram, Gramm, gramos,
/// kg) must equal, within 1, a gram or macro value of it. Ranges ("500-600
/// kcal") check both ends. Anything else, including a number without a unit
/// and numbers in words, is not looked at: the prompt forbids numbers, this
/// is the safety net for the ones that slip through.
bool replyContradicts(String text, FoodPhotoAnalysis analysis) {
  final energy = <double>[
    analysis.totalKcal,
    for (final i in analysis.ingredients) i.kcal,
  ];
  final mass = <double>[
    analysis.totalGrams,
    analysis.totalProtein,
    analysis.totalCarbs,
    analysis.totalFat,
    for (final i in analysis.ingredients) ...[i.grams, i.protein, i.carbs, i.fat],
  ];
  bool states(List<double> allowed, double? value, double factor) =>
      value != null && !allowed.any((a) => (a - value * factor).abs() <= 1.0);

  for (final match in _energyPattern.allMatches(text)) {
    for (final group in [1, 2]) {
      if (states(energy, _parseAmount(match.group(group)), 1)) return true;
    }
  }
  for (final match in _massPattern.allMatches(text)) {
    final factor = match.group(3)!.toLowerCase() == 'kg' ? 1000.0 : 1.0;
    for (final group in [1, 2]) {
      if (states(mass, _parseAmount(match.group(group)), factor)) return true;
    }
  }
  return false;
}
