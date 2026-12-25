double nutritionMultiplier(double amount, String unit) {
  // Approximate 1 ml as 1 g for volume-based units (density 1 g/ml).
  final grams = switch (unit.toLowerCase().trim()) {
    'piece' || 'pieces' || 'slice' || 'slices' => null,
    'kg' || 'l' => amount * 1000,
    'oz' => amount * 28.3495,
    'cup' => amount * 240,
    'tbsp' => amount * 15,
    'tsp' => amount * 5,
    _ => amount,
  };
  return grams == null ? amount : grams / 100;
}

/// Total amount of a dish in g, or in ml when every ingredient is a liquid
/// measure. Null when any ingredient is counted (piece) or measured by
/// spoon/cup, or when there are no ingredients.
({double amount, String unit})? totalDishWeight(
  Iterable<({double amount, String unit})> ingredients,
) {
  var total = 0.0;
  var allVolume = true;
  var any = false;
  for (final ingredient in ingredients) {
    final unit = ingredient.unit.toLowerCase().trim();
    final (factor, isVolume) = switch (unit) {
      'g' => (1.0, false),
      'kg' => (1000.0, false),
      'oz' => (28.3495, false),
      'ml' => (1.0, true),
      'l' => (1000.0, true),
      _ => (null, false),
    };
    if (factor == null || !ingredient.amount.isFinite) return null;
    total += ingredient.amount * factor;
    allVolume &= isVolume;
    any = true;
  }
  if (!any || total <= 0) return null;
  return (amount: total, unit: allVolume ? 'ml' : 'g');
}

/// Weight in g of [amount] of an ingredient measured in [unit], as the chat
/// dishes count it: ml as g, spoons and cups by household size, a piece or
/// item as 100 g, and an unknown unit as g. These are the grams the calories
/// of a suggested dish are computed with, so a total made from them matches.
double ingredientGrams(double amount, String unit) {
  switch (unit.toLowerCase().trim()) {
    case 'kg':
    case 'kilogram':
    case 'kilograms':
    case 'l':
    case 'liter':
    case 'liters':
      return amount * 1000;
    case 'oz':
    case 'ounce':
    case 'ounces':
      return amount * 28.35;
    case 'lb':
    case 'pound':
    case 'pounds':
      return amount * 453.592;
    case 'cup':
    case 'cups':
      return amount * 240;
    case 'tbsp':
    case 'tablespoon':
    case 'tablespoons':
      return amount * 15;
    case 'tsp':
    case 'teaspoon':
    case 'teaspoons':
      return amount * 5;
    case 'piece':
    case 'pieces':
    case 'item':
    case 'items':
      return amount * 100;
    default:
      return amount;
  }
}
