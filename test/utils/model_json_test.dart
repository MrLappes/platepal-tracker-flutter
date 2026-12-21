import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/utils/model_json.dart';

void main() {
  const body =
      '{\n  "replyText": "Hi! Bei mir läuft\'s super.",\n'
      '  "dishes": [],\n  "recommendation": "Trinke Wasser"\n}';

  group('ModelJson.extractObject', () {
    test('plain object', () {
      expect(ModelJson.extractObject(body)?['replyText'], contains('Hi!'));
    });

    test('```json fenced object', () {
      final r = ModelJson.extractObject('```json\n$body\n```');
      expect(r?['recommendation'], 'Trinke Wasser');
    });

    test('fence without language tag', () {
      expect(ModelJson.extractObject('```\n$body\n```')?['dishes'], isEmpty);
    });

    test('leading and trailing prose', () {
      final r = ModelJson.extractObject('Klar, hier:\n$body\nViel Spaß!');
      expect(r?['replyText'], contains('Hi!'));
    });

    test('braces inside strings do not confuse the scanner', () {
      final r = ModelJson.extractObject('Text {"replyText": "a } b {"} end');
      expect(r?['replyText'], 'a } b {');
    });

    test('plain non-json text returns null', () {
      expect(ModelJson.extractObject('Hallo, wie geht es dir?'), isNull);
      expect(ModelJson.extractObject(''), isNull);
    });

    test('truncated json returns null', () {
      expect(ModelJson.extractObject('```json\n{"replyText": "abc'), isNull);
    });
  });

  group('ModelJson.looksLikeJsonObject', () {
    test('detects bare and fenced objects', () {
      expect(ModelJson.looksLikeJsonObject('{"a":1'), isTrue);
      expect(ModelJson.looksLikeJsonObject('```json\n{"a":1'), isTrue);
      expect(ModelJson.looksLikeJsonObject('```\n{"a":1}\n```'), isTrue);
    });

    test('plain text is not json', () {
      expect(ModelJson.looksLikeJsonObject('Hallo {Welt}'), isFalse);
    });
  });
}
