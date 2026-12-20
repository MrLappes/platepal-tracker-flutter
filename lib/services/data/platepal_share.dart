import 'dart:convert';

import 'package:flutter/widgets.dart' show StringCharacters;

import '../../models/dish.dart';

/// Android package of the PlatePal app.
const String platePalPackageId = 'com.lappalis.plate_pal';

/// Play Store listing of the PlatePal app.
final Uri platePalPlayStoreUri = Uri.https(
  'play.google.com',
  '/store/apps/details',
  {'id': platePalPackageId},
);

/// Limits of the `create-plate` payload, version 1. Lengths are UTF-16 code
/// units, as PlatePal checks them. Name and description are cut to what the
/// PlatePal plate form accepts (50 / 300), the contract itself allows 100 / 500.
const int maxPlatePalSharePayloadBytes = 16 * 1024;
const int maxPlatePalShareNameLength = 50;
const int maxPlatePalShareDescriptionLength = 300;
const int maxPlatePalShareIngredients = 50;
const int maxPlatePalShareIngredientLength = 100;

/// C0/C1 controls, zero-width and bidi override/isolate characters, plus
/// unpaired surrogates (not valid UTF-8).
bool _isForbiddenRune(int rune) =>
    rune < 0x20 ||
    (rune >= 0x7F && rune <= 0x9F) ||
    (rune >= 0x200B && rune <= 0x200F) ||
    (rune >= 0x202A && rune <= 0x202E) ||
    (rune >= 0x2066 && rune <= 0x2069) ||
    rune == 0xFEFF ||
    (rune >= 0xD800 && rune <= 0xDFFF);

/// Strips characters PlatePal rejects. Single-line text has all whitespace
/// collapsed; with [keepNewlines] line breaks and tabs survive.
String sanitizePlatePalText(String input, {bool keepNewlines = false}) {
  final normalized = input.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final out = StringBuffer();
  for (final rune in normalized.runes) {
    if (rune == 0x0A || rune == 0x09) {
      out.writeCharCode(keepNewlines ? rune : 0x20);
    } else if (!_isForbiddenRune(rune)) {
      out.writeCharCode(rune);
    }
  }
  final text = out.toString();
  return (keepNewlines ? text : text.replaceAll(RegExp(r'\s+'), ' ')).trim();
}

/// [text] cut to at most [maxLength] UTF-16 code units without splitting a
/// user-perceived character.
String truncatePlatePalText(String text, int maxLength) {
  if (text.length <= maxLength) return text;
  final out = StringBuffer();
  for (final character in text.characters) {
    if (out.length + character.length > maxLength) break;
    out.write(character);
  }
  return out.toString().trimRight();
}

final RegExp _listMarker = RegExp(r'^(?:[-*–—]+\s*|\d{1,2}[.)]\s+)');

/// Ingredient names only (no amounts, no nutrition): sanitised, deduplicated
/// case-insensitively, at most 50 of at most 100 characters.
List<String> platePalShareIngredients(Iterable<String> names) {
  final result = <String>[];
  final seen = <String>{};
  for (final name in names) {
    final cleaned = truncatePlatePalText(
      sanitizePlatePalText(name).replaceFirst(_listMarker, '').trim(),
      maxPlatePalShareIngredientLength,
    );
    if (cleaned.isEmpty || !seen.add(cleaned.toLowerCase())) continue;
    result.add(cleaned);
    if (result.length == maxPlatePalShareIngredients) break;
  }
  return result;
}

/// `platepal://create-plate?d=<base64url(UTF-8 JSON), no padding>` for a
/// dish, or null when it has no usable name. Only the name, description and
/// ingredient names leave the app: never calories, macros, servings, images
/// or any profile data. PlatePal opens its plate form prefilled; nothing is
/// published without the user.
Uri? buildPlatePalCreateUri(Dish dish) {
  final name = truncatePlatePalText(
    sanitizePlatePalText(dish.name),
    maxPlatePalShareNameLength,
  );
  if (name.isEmpty) return null;
  final description = truncatePlatePalText(
    sanitizePlatePalText(dish.description ?? '', keepNewlines: true),
    maxPlatePalShareDescriptionLength,
  );
  final ingredients = platePalShareIngredients(
    dish.ingredients.map((i) => i.name),
  );
  final payload = <String, Object>{
    'v': 1,
    'source': 'platepal-tracker',
    'name': name,
    if (description.isNotEmpty) 'description': description,
    'ingredients': ingredients,
  };
  List<int> encode() => utf8.encode(jsonEncode(payload));
  var bytes = encode();
  while (bytes.length > maxPlatePalSharePayloadBytes &&
      ingredients.isNotEmpty) {
    ingredients.removeLast();
    bytes = encode();
  }
  if (bytes.length > maxPlatePalSharePayloadBytes) {
    payload.remove('description');
    bytes = encode();
  }
  if (bytes.length > maxPlatePalSharePayloadBytes) return null;
  return Uri(
    scheme: 'platepal',
    host: 'create-plate',
    queryParameters: {'d': base64Url.encode(bytes).replaceAll('=', '')},
  );
}
