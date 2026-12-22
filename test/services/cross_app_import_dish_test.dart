import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/services/data/platepal_dish_import.dart';

/// Contract vectors shared with the PlatePal app
/// (test/fixtures/cross_app/import_dish_v1.json is identical in both repos).
String? _d(String uri) => Uri.parse(uri).queryParameters['d'];

void main() {
  final fixture =
      jsonDecode(
            File(
              'test/fixtures/cross_app/import_dish_v1.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;

  group('import-dish v1 contract', () {
    for (final entry in fixture['build'] as List<dynamic>) {
      final c = entry as Map<String, dynamic>;
      if (c['uri'] == null) continue;
      test('accepts ${c['id']}', () {
        final uri = Uri.parse(c['uri'] as String);
        expect(platePalImportRedirect(uri), startsWith('/import-dish?d='));
        final payload = c['payload'] as Map<String, dynamic>;
        final draft = decodePlatePalDish(_d(c['uri'] as String));
        expect(draft.name, payload['name']);
        expect(draft.description, payload['description']);
        expect(draft.ingredients.map((i) => i.name), payload['ingredients']);
      });
    }

    for (final entry in fixture['acceptExtra'] as List<dynamic>) {
      final c = entry as Map<String, dynamic>;
      test('accepts ${c['id']}', () {
        final draft = decodePlatePalDish(_d(c['uri'] as String));
        expect(draft.name, c['name']);
        expect(draft.description, c['description']);
        expect(draft.ingredients.map((i) => i.name), c['ingredients']);
      });
    }

    for (final entry in fixture['reject'] as List<dynamic>) {
      final c = entry as Map<String, dynamic>;
      test('rejects ${c['id']} as ${c['error']}', () {
        expect(
          () => decodePlatePalDish(_d(c['uri'] as String)),
          throwsA(
            isA<PlatePalImportException>().having(
              (e) => e.error.name,
              'error',
              c['error'],
            ),
          ),
        );
      });
    }
  });
}
