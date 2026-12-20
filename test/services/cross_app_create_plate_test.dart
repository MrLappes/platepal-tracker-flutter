import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/models/dish.dart';
import 'package:platepal_tracker/services/data/platepal_share.dart';

/// Contract vectors shared with the PlatePal app
/// (test/fixtures/cross_app/create_plate_v1.json is identical in both repos).
Dish _dish(Map<String, dynamic> json) => Dish(
  id: 'd',
  name: json['name'] as String,
  description: json['description'] as String?,
  ingredients: [
    for (final name in (json['ingredients'] as List).cast<String>())
      Ingredient(id: name, name: name, amount: 100, unit: 'g'),
  ],
  nutrition: NutritionInfo(
    calories: (json['calories'] as num?)?.toDouble() ?? 0,
    protein: (json['protein'] as num?)?.toDouble() ?? 0,
    carbs: 0,
    fat: 0,
  ),
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  servings: (json['servings'] as num?)?.toDouble() ?? 1,
  imageUrl: json['imageUrl'] as String?,
);

void main() {
  final fixture =
      jsonDecode(
            File(
              'test/fixtures/cross_app/create_plate_v1.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;

  group('create-plate v1 contract', () {
    for (final entry in fixture['build'] as List<dynamic>) {
      final c = entry as Map<String, dynamic>;
      test('builds ${c['id']}', () {
        final uri = buildPlatePalCreateUri(
          _dish(c['dish'] as Map<String, dynamic>),
        );
        if (c['uri'] == null) {
          expect(uri, isNull);
          return;
        }
        expect(uri.toString(), c['uri']);
        final d = uri!.queryParameters['d']!;
        expect(d.contains('='), isFalse);
        final json = utf8.decode(base64Url.decode(base64Url.normalize(d)));
        for (final secret in ['calor', 'protein', 'servings', 'imageUrl']) {
          expect(json.toLowerCase(), isNot(contains(secret.toLowerCase())));
        }
      });
    }
  });
}
