import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/models/dish.dart';
import 'package:platepal_tracker/services/community/post_payload.dart';

const _per100 = NutritionInfo(
  calories: 352,
  protein: 24,
  carbs: 60,
  fat: 1.5,
  fiber: 11,
  sugar: 2,
  sodium: 0.01,
);

Dish dishWith({
  String name = 'Linsen-Dal',
  List<Ingredient>? ingredients,
  NutritionInfo? nutrition,
  String? category = 'Dinner',
  double servings = 4,
}) => Dish(
  id: 'dish-id-1234',
  name: name,
  description: 'Private note',
  imageUrl: '/data/user/0/app/photo.jpg',
  ingredients:
      ingredients ??
      const [
        Ingredient(
          id: 'ing-secret-1',
          name: 'Rote Linsen',
          amount: 250,
          unit: 'g',
          nutrition: _per100,
          barcode: '4000000000017',
        ),
        Ingredient(id: 'ing-secret-2', name: 'Salz', amount: 1, unit: 'Prise'),
      ],
  nutrition:
      nutrition ??
      const NutritionInfo(
        calories: 880,
        protein: 60,
        carbs: 150,
        fat: 4,
        fiber: 27,
        sugar: 5,
        sodium: 1,
      ),
  createdAt: DateTime(2026, 1, 1),
  updatedAt: DateTime(2026, 1, 2),
  isFavorite: true,
  category: category,
  servings: servings,
);

Map<String, dynamic> build(
  Dish dish, {
  String caption = 'Schnell.',
  String lang = 'de',
  bool nutrition = true,
}) => buildPostPayload(
  dish,
  caption: caption,
  lang: lang,
  includeNutrition: nutrition,
);

void expectError(void Function() body, PostPayloadError error) {
  expect(
    body,
    throwsA(isA<PostPayloadException>().having((e) => e.error, 'error', error)),
  );
}

void main() {
  test('payload has exactly the v1 keys', () {
    final p = build(dishWith());
    expect(p.keys.toSet(), {
      'v',
      'title',
      'caption',
      'lang',
      'servings',
      'category',
      'ingredients',
      'nutrition',
    });
    expect(p['v'], 1);
    expect(p['category'], 'dinner');
    expect((p['ingredients'] as List)[0].keys.toSet(), {
      'name',
      'amount',
      'unit',
      'nutrition',
      'barcode',
    });
    expect((p['nutrition'] as Map).keys.toSet(), {
      'calories',
      'protein',
      'carbs',
      'fat',
      'fiber',
      'sugar',
      'sodium',
    });
  });

  test('turning nutrition off removes every nutrition key', () {
    final text = jsonEncode(build(dishWith(), nutrition: false));
    expect(text, isNot(contains('nutrition')));
  });

  test('nothing from the diary or the device is in the payload', () {
    final text = jsonEncode(build(dishWith()));
    for (final leak in [
      'dish-id-1234',
      'ing-secret',
      'createdAt',
      'isFavorite',
      'imageUrl',
      'photo.jpg',
      'Private note',
      'loggedAt',
      'mealType',
      'goal',
      'weight',
      '@',
    ]) {
      expect(text, isNot(contains(leak)));
    }
  });

  test('limits throw the matching error', () {
    expectError(
      () => build(dishWith(name: 'x' * 81)),
      PostPayloadError.titleTooLong,
    );
    expectError(() => build(dishWith(name: '  ')), PostPayloadError.emptyTitle);
    expectError(
      () => build(dishWith(), caption: 'x' * 601),
      PostPayloadError.captionTooLong,
    );
    expectError(
      () => build(dishWith(ingredients: const [])),
      PostPayloadError.noIngredients,
    );
    expectError(
      () => build(
        dishWith(
          ingredients: [
            for (var i = 0; i < 51; i++)
              Ingredient(id: '$i', name: 'Zutat $i', amount: 1, unit: 'g'),
          ],
        ),
      ),
      PostPayloadError.tooManyIngredients,
    );
    expectError(
      () => build(dishWith(), caption: 'see https://x.example'),
      PostPayloadError.containsLink,
    );
    expectError(
      () => build(dishWith(name: 'Mail me a@b.de')),
      PostPayloadError.containsLink,
    );
    expectError(
      () => build(dishWith(), caption: 'Ruf an 0151 234 5678 9'),
      PostPayloadError.containsLink,
    );
  });

  test('a payload over 32 KiB is too large', () {
    final rows = [
      for (var i = 0; i < 50; i++)
        Ingredient(id: '$i', name: 'ä' * 100, amount: 1, unit: 'g'),
    ];
    // 50 * 100 two-byte characters is about 10 KiB; add a 600 character
    // caption of four-byte emoji to stay below, then grow the unit.
    expect(() => build(dishWith(ingredients: rows)), returnsNormally);
    final big = [
      for (var i = 0; i < 50; i++)
        Ingredient(
          id: '$i',
          name: '𝔸' * 100, // 4 bytes each, 20 KiB over the 50 rows
          amount: 1,
          unit: '𝔸' * 20,
          nutrition: _per100,
          barcode: '1' * 32,
        ),
    ];
    expectError(
      () => build(dishWith(ingredients: big)),
      PostPayloadError.tooLarge,
    );
  });

  test(
    'NaN, infinite, negative and negative zero numbers are written as 0',
    () {
      final p = build(
        dishWith(
          ingredients: [
            Ingredient(
              id: '1',
              name: 'A',
              amount: double.nan,
              unit: 'g',
              nutrition: const NutritionInfo(
                calories: -5,
                protein: double.infinity,
                carbs: -0.0,
                fat: 1,
              ),
            ),
          ],
          nutrition: const NutritionInfo(
            calories: -1,
            protein: double.nan,
            carbs: 0,
            fat: 0,
          ),
        ),
      );
      final row = (p['ingredients'] as List).single as Map;
      expect(row['amount'], 0);
      expect(row['nutrition'], {
        'calories': 0,
        'protein': 0,
        'carbs': 0,
        'fat': 1,
        'fiber': 0,
        'sugar': 0,
        'sodium': 0,
      });
      expect(jsonEncode(p), isNot(contains('-0')));
      expect((p['nutrition'] as Map)['calories'], 0);
    },
  );

  test('values the server would refuse are refused before upload', () {
    expectError(
      () => build(
        dishWith(
          ingredients: [
            const Ingredient(id: '1', name: 'A', amount: 100001, unit: 'g'),
          ],
        ),
      ),
      PostPayloadError.valueTooLarge,
    );
    expectError(
      () => build(
        dishWith(
          ingredients: [
            const Ingredient(
              id: '1',
              name: 'A',
              amount: 1,
              unit: 'g',
              nutrition: NutritionInfo(
                calories: 901,
                protein: 0,
                carbs: 0,
                fat: 0,
              ),
            ),
          ],
        ),
      ),
      PostPayloadError.valueTooLarge,
    );
    expectError(
      () => build(
        dishWith(
          nutrition: const NutritionInfo(
            calories: 20001,
            protein: 0,
            carbs: 0,
            fat: 0,
          ),
        ),
      ),
      PostPayloadError.valueTooLarge,
    );
    // Without nutrition the numbers are not sent and cannot be refused.
    expect(
      () => build(
        dishWith(
          nutrition: const NutritionInfo(
            calories: 20001,
            protein: 0,
            carbs: 0,
            fat: 0,
          ),
        ),
        nutrition: false,
      ),
      returnsNormally,
    );
  });

  test(
    'emoji with a joiner pass; stray joiners and zero-width spaces fail',
    () {
      expect(
        build(dishWith(name: 'Familien 👨‍👩‍👧 Pasta'))['title'],
        'Familien 👨‍👩‍👧 Pasta',
      );
      for (final bad in [
        '\u200dPasta',
        'Pasta\u200d',
        'Pa\u200bsta',
        'Pa\u200d sta',
      ]) {
        expectError(
          () => build(dishWith(name: bad)),
          PostPayloadError.invalidText,
        );
      }
    },
  );

  test('barcode, category and servings are normalised', () {
    final p = build(
      dishWith(
        category: 'Soup',
        servings: 1000,
        ingredients: const [
          Ingredient(
            id: '1',
            name: 'A',
            amount: 1.23456,
            unit: 'g',
            barcode: '12 34',
          ),
        ],
      ),
    );
    expect(p['category'], isNull);
    expect(p['servings'], 100);
    final row = (p['ingredients'] as List).single as Map;
    expect(row['barcode'], isNull);
    expect(row['amount'], 1.235);
    expect(row.containsKey('nutrition'), isFalse);
    expect(build(dishWith(), lang: 'cs')['lang'], 'en');
  });

  test('a payload built from a sample dish passes the backend rules', () {
    // Runs the real server validator when python and ai_backend are at hand;
    // the server must accept the payload unchanged.
    final python = Platform.environment['PLATEPAL_PYTHON'] ?? 'python3';
    const check = '''
import json, sys
sys.path.insert(0, "ai_backend")
from showcase import clean_payload, canonical_json
data = json.load(open(sys.argv[1], encoding="utf-8"))
out = clean_payload(data["payload"], data["include"])
assert canonical_json(out) == canonical_json(data["payload"]), "server changed the payload"
''';
    final probe = _python(python, [
      '-c',
      'import sys; sys.path.insert(0, "ai_backend"); import showcase',
    ]);
    if (probe == null || probe.exitCode != 0) {
      markTestSkipped('python backend not importable here');
      return;
    }
    final dir = Directory.systemTemp.createTempSync('payload_check');
    try {
      for (final include in [true, false]) {
        final file = File('${dir.path}/in.json')..writeAsStringSync(
          jsonEncode({
            'payload': build(dishWith(), nutrition: include),
            'include': include,
          }),
        );
        final run = _python(python, ['-c', check, file.path])!;
        expect(run.exitCode, 0, reason: '${run.stderr}');
      }
    } finally {
      dir.deleteSync(recursive: true);
    }
  });
}

ProcessResult? _python(String python, List<String> args) {
  try {
    return Process.runSync(python, ['-I', ...args]);
  } on ProcessException {
    return null;
  }
}
