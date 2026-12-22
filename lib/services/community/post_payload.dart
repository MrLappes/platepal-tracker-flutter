import 'dart:convert';

import '../../models/dish.dart';

/// Why a dish cannot be posted as it is. The server refuses the same cases
/// (`platepal_bad_post`); checking here gives the author a message before the
/// photo is uploaded.
enum PostPayloadError {
  emptyTitle,
  titleTooLong,
  captionTooLong,
  noIngredients,
  tooManyIngredients,

  /// A link, e-mail address or phone number in the title or caption.
  containsLink,
  tooLarge,

  /// Title, caption or an ingredient text with characters that draw nothing
  /// (zero-width space, stray joiner, control characters).
  invalidText,

  /// An ingredient with an empty or over-long name or unit.
  invalidIngredient,

  /// A number above what the server accepts (amount, per-100 or recipe
  /// nutrition).
  valueTooLarge,
}

class PostPayloadException implements Exception {
  const PostPayloadException(this.error);

  final PostPayloadError error;

  @override
  String toString() => 'PostPayloadException(${error.name})';
}

// Limits mirrored from ai_backend/showcase.py; keep both in step.
const int _titleMax = 80;
const int _captionMax = 600;
const int _ingredientsMax = 50;
const int _nameMax = 100;
const int _unitMax = 20;
const double _amountMax = 100000;
const double _per100KcalMax = 900;
const double _per100GramsMax = 100;
const double _recipeKcalMax = 20000;
const double _recipeGramsMax = 5000;
const double _recipeSodiumMax = 1000;
const int _maxPayloadBytes = 32 * 1024;
const Set<String> _categories = {'breakfast', 'lunch', 'dinner', 'snack'};
const Set<String> _languages = {'de', 'en', 'es'};

final RegExp _url = RegExp(r'https?://|www\.', caseSensitive: false);
final RegExp _domain = RegExp(
  r'[\p{L}\p{N}]\.[A-Za-z]{2,10}(?![A-Za-z])',
  unicode: true,
);
final RegExp _email = RegExp(r'\S@\S');
final RegExp _phoneRun = RegExp(r'[\d\s+\-/()]+');
final RegExp _barcode = RegExp(r'^[0-9]{1,32}$');

final RegExp _letterNumberSymbol = RegExp(
  r'^[\p{L}\p{N}\p{P}\p{S}]$',
  unicode: true,
);
final RegExp _mark = RegExp(r'^\p{M}$', unicode: true);
const String _blankLooking = '\u115f\u1160\u17b4\u17b5\u180e\u2800\u3164\uffa0';
const int _zwj = 0x200d;
const int _vs16 = 0xfe0f;

bool _visible(int? rune) {
  if (rune == null) return false;
  final ch = String.fromCharCode(rune);
  if (_blankLooking.contains(ch)) return false;
  return _letterNumberSymbol.hasMatch(ch);
}

/// True when [text] has a visible character and nothing invisible or
/// direction-changing; the same rule as `is_visible_text` on the server.
bool _isVisibleText(String text, {bool newlines = false}) {
  final runes = text.runes.toList(growable: false);
  var seenVisible = false;
  for (var i = 0; i < runes.length; i++) {
    final rune = runes[i];
    final before = i > 0 ? runes[i - 1] : null;
    final after = i + 1 < runes.length ? runes[i + 1] : null;
    final ch = String.fromCharCode(rune);
    if (ch == ' ' || (newlines && (ch == '\n' || ch == '\t'))) continue;
    if (rune == _vs16) {
      if (!(before != null && (_visible(before) || before == 0x20e3))) {
        return false;
      }
    } else if (rune == _zwj) {
      if (!((_visible(before) || before == _vs16) && _visible(after))) {
        return false;
      }
    } else if (_mark.hasMatch(ch)) {
      final variation =
          (rune >= 0xfe00 && rune <= 0xfe0f) ||
          (rune >= 0xe0100 && rune <= 0xe01ef);
      if (before == null || variation) return false;
    } else if (!_visible(rune)) {
      return false;
    } else {
      seenVisible = true;
    }
  }
  return seenVisible;
}

bool _hasContactDetails(String text) {
  if (_url.hasMatch(text) || _domain.hasMatch(text) || _email.hasMatch(text)) {
    return true;
  }
  for (final run in _phoneRun.allMatches(text)) {
    var digits = 0;
    for (final unit in run.group(0)!.codeUnits) {
      if (unit >= 0x30 && unit <= 0x39) digits++;
    }
    if (digits >= 7) return true;
  }
  return false;
}

/// A finite non-negative number, else 0 (so -0.0, NaN, infinity and negatives
/// become 0); at most three decimals, whole numbers as integers. Above [max]
/// the post cannot be sent.
num _number(double value, double max) {
  if (!value.isFinite || value <= 0) return 0;
  if (value > max) {
    throw const PostPayloadException(PostPayloadError.valueTooLarge);
  }
  final rounded = (value * 1000).roundToDouble() / 1000;
  return rounded == rounded.truncateToDouble() ? rounded.toInt() : rounded;
}

Map<String, num> _nutrition(
  NutritionInfo info, {
  required double kcalMax,
  required double gramsMax,
  required double sodiumMax,
}) => {
  'calories': _number(info.calories, kcalMax),
  'protein': _number(info.protein, gramsMax),
  'carbs': _number(info.carbs, gramsMax),
  'fat': _number(info.fat, gramsMax),
  'fiber': _number(info.fiber, gramsMax),
  'sugar': _number(info.sugar, gramsMax),
  'sodium': _number(info.sodium, sodiumMax),
};

/// The recipe of [dish] as the server's payload v1: title, [caption],
/// servings, category, ingredients and, with [includeNutrition], the nutrition
/// of the ingredients (per 100) and of the whole recipe. Nothing else leaves
/// the device: no dish or ingredient ids, diary entries, goals or photo paths.
///
/// Throws [PostPayloadException] for what the server would refuse.
Map<String, dynamic> buildPostPayload(
  Dish dish, {
  required String caption,
  required String lang,
  required bool includeNutrition,
}) {
  final title = dish.name.trim();
  if (title.isEmpty) {
    throw const PostPayloadException(PostPayloadError.emptyTitle);
  }
  if (title.runes.length > _titleMax) {
    throw const PostPayloadException(PostPayloadError.titleTooLong);
  }
  final cleanCaption = caption.trim();
  if (cleanCaption.runes.length > _captionMax) {
    throw const PostPayloadException(PostPayloadError.captionTooLong);
  }
  if (_hasContactDetails(title) || _hasContactDetails(cleanCaption)) {
    throw const PostPayloadException(PostPayloadError.containsLink);
  }
  if (!_isVisibleText(title) ||
      (cleanCaption.isNotEmpty &&
          !_isVisibleText(cleanCaption, newlines: true))) {
    throw const PostPayloadException(PostPayloadError.invalidText);
  }
  if (dish.ingredients.isEmpty) {
    throw const PostPayloadException(PostPayloadError.noIngredients);
  }
  if (dish.ingredients.length > _ingredientsMax) {
    throw const PostPayloadException(PostPayloadError.tooManyIngredients);
  }

  final ingredients = <Map<String, dynamic>>[];
  for (final ingredient in dish.ingredients) {
    final name = ingredient.name.trim();
    final unit = ingredient.unit.trim();
    if (name.isEmpty ||
        name.runes.length > _nameMax ||
        !_isVisibleText(name) ||
        unit.runes.length > _unitMax ||
        (unit.isNotEmpty && !_isVisibleText(unit))) {
      throw const PostPayloadException(PostPayloadError.invalidIngredient);
    }
    final barcode = ingredient.barcode;
    final perHundred = ingredient.nutrition;
    ingredients.add({
      'name': name,
      'amount': _number(ingredient.amount, _amountMax),
      'unit': unit,
      if (includeNutrition && perHundred != null)
        'nutrition': _nutrition(
          perHundred,
          kcalMax: _per100KcalMax,
          gramsMax: _per100GramsMax,
          sodiumMax: _per100GramsMax,
        ),
      'barcode': barcode != null && _barcode.hasMatch(barcode) ? barcode : null,
    });
  }

  final category = dish.category?.trim().toLowerCase();
  final payload = <String, dynamic>{
    'v': 1,
    'title': title,
    'caption': cleanCaption,
    'lang': _languages.contains(lang) ? lang : 'en',
    'servings': _number(Dish.normalizeServings(dish.servings), 100),
    'category': _categories.contains(category) ? category : null,
    'ingredients': ingredients,
    if (includeNutrition)
      'nutrition': _nutrition(
        dish.nutrition,
        kcalMax: _recipeKcalMax,
        gramsMax: _recipeGramsMax,
        sodiumMax: _recipeSodiumMax,
      ),
  };
  if (utf8.encode(jsonEncode(payload)).length > _maxPayloadBytes) {
    throw const PostPayloadException(PostPayloadError.tooLarge);
  }
  return payload;
}
