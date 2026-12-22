import 'package:uuid/uuid.dart';

import '../../models/dish.dart';

/// A dish on its way into the dish form: from a PlatePal link, the PlatePal
/// inbox or a post of the community.
class DishImportDraft {
  const DishImportDraft({
    required this.name,
    this.description,
    required this.ingredients,
    this.servings,
    this.nutrition,
    this.imageUrl,
    required this.source,
    this.attribution,
  });

  /// Ingredients known by name only: amount 0 and no nutrition.
  factory DishImportDraft.namesOnly({
    required String name,
    String? description,
    required List<String> ingredientNames,
    int? servings,
    required String source,
  }) {
    const uuid = Uuid();
    return DishImportDraft(
      name: name,
      description: description,
      ingredients: [
        for (final ingredientName in ingredientNames)
          Ingredient(id: uuid.v4(), name: ingredientName, amount: 0, unit: 'g'),
      ],
      servings: servings?.toDouble(),
      source: source,
    );
  }

  final String name;
  final String? description;

  /// An amount of 0 or no nutrition means "not known".
  final List<Ingredient> ingredients;

  /// Servings the recipe makes.
  final double? servings;

  /// Whole recipe, as the author stated it.
  final NutritionInfo? nutrition;
  final String? imageUrl;

  /// One of 'platepalLink', 'inbox' or 'post:' followed by the post id.
  final String source;

  /// "From @handle on plate-pal.de/recipes".
  final String? attribution;
}
