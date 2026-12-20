import '../../models/dish.dart';
import '../../models/user_profile.dart';

/// "Merge duplicates" rules for imports. The local copy always wins: merging
/// only fills gaps and adds what is missing, it never replaces or removes
/// user data.
///
/// Per entity:
/// - dishes: description, photo and category are filled when empty locally;
///   nutrition values that are 0 locally are filled from the file; ingredients
///   are united by name (case-insensitive), local ones first; favorite stays
///   on if either copy has it.
/// - profiles: scalar values and goals stay; allergies, dislikes and cuisines
///   are united; the diet type is filled when the local one is empty.
/// - ingredients: barcode and nutrition are filled when missing.
/// - fitness goals and meal logs are never merged field by field: goals that
///   already exist are skipped, and meal logs that are already in the ledger
///   are never added twice.

String? _filled(String? local, String? imported) =>
    local != null && local.trim().isNotEmpty ? local : imported;

double _filledNumber(double local, double imported) =>
    local == 0 ? imported : local;

NutritionInfo mergeNutrition(NutritionInfo local, NutritionInfo imported) =>
    NutritionInfo(
      calories: _filledNumber(local.calories, imported.calories),
      protein: _filledNumber(local.protein, imported.protein),
      carbs: _filledNumber(local.carbs, imported.carbs),
      fat: _filledNumber(local.fat, imported.fat),
      fiber: _filledNumber(local.fiber, imported.fiber),
      sugar: _filledNumber(local.sugar, imported.sugar),
      sodium: _filledNumber(local.sodium, imported.sodium),
    );

Dish mergeDish(Dish local, Dish imported, {DateTime? now}) {
  final names = {
    for (final i in local.ingredients) i.name.trim().toLowerCase(),
  };
  final added = <Ingredient>[];
  for (final i in imported.ingredients) {
    if (names.add(i.name.trim().toLowerCase())) added.add(i);
  }
  final merged = local.copyWith(
    description: _filled(local.description, imported.description),
    imageUrl: _filled(local.imageUrl, imported.imageUrl),
    category: _filled(local.category, imported.category),
    nutrition: mergeNutrition(local.nutrition, imported.nutrition),
    ingredients: [...local.ingredients, ...added],
    isFavorite: local.isFavorite || imported.isFavorite,
  );
  final changed =
      merged.description != local.description ||
      merged.imageUrl != local.imageUrl ||
      merged.category != local.category ||
      added.isNotEmpty ||
      merged.isFavorite != local.isFavorite ||
      merged.nutrition.toJson().toString() !=
          local.nutrition.toJson().toString();
  return changed ? merged.copyWith(updatedAt: now ?? DateTime.now()) : local;
}

List<String> _union(List<String> a, List<String> b) {
  final seen = {for (final v in a) v.trim().toLowerCase()};
  return [
    ...a,
    for (final v in b)
      if (seen.add(v.trim().toLowerCase())) v,
  ];
}

UserProfile mergeUserProfile(UserProfile local, UserProfile imported) {
  final l = local.preferences;
  final i = imported.preferences;
  final preferences =
      l == null
          ? i
          : i == null
          ? l
          : DietaryPreferences(
            allergies: _union(l.allergies, i.allergies),
            dislikes: _union(l.dislikes, i.dislikes),
            dietType: l.dietType.isEmpty ? i.dietType : l.dietType,
            preferOrganic: l.preferOrganic || i.preferOrganic,
            cuisinePreferences: _union(
              l.cuisinePreferences,
              i.cuisinePreferences,
            ),
          );
  return local.copyWith(
    name: _filled(local.name, imported.name),
    email: _filled(local.email, imported.email),
    preferences: preferences,
  );
}
