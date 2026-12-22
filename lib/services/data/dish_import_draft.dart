import 'package:uuid/uuid.dart';

import '../../models/dish.dart';
import '../../models/showcase_post.dart';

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

/// A post of the community as a draft for the dish form: every ingredient
/// with its amount, the stated whole-recipe values and the yield. Source is
/// `post:<id>`. The photo is not part of the draft: the community code saves
/// it after the user saved the dish.
DishImportDraft draftFromPost(
  ShowcasePost post, {
  required String attribution,
}) {
  final caption = post.caption?.trim();
  return DishImportDraft(
    name: post.title,
    description: caption == null || caption.isEmpty ? null : caption,
    ingredients: post.ingredients,
    servings: post.servings,
    nutrition: post.nutrition,
    source: 'post:${post.id}',
    attribution: attribution,
  );
}
