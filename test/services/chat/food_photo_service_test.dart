import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:platepal_tracker/services/chat/food_photo_service.dart';
import 'package:platepal_tracker/services/chat/openai_service.dart';
import 'package:platepal_tracker/services/integrity/play_integrity_service.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';
import 'package:platepal_tracker/utils/image_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/ai_consent_prefs.dart';

const _token = 'pptr_aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

Map<String, dynamic> _response({
  bool recognized = true,
  List<Map<String, dynamic>>? ingredients,
  Map<String, dynamic>? totals,
}) {
  final list =
      ingredients ??
      [
        {
          'id': 'white_rice',
          'name': {'en': 'white rice', 'de': 'weißer Reis', 'es': 'arroz blanco'},
          'grams': 180.0,
          'kcal': 234.0,
          'protein_g': 4.3,
          'carb_g': 51.0,
          'fat_g': 0.4,
          'confidence': 0.93,
        },
        {
          'id': 'chicken',
          'name': {'en': 'chicken', 'de': 'Hähnchen', 'es': 'pollo'},
          'grams': 120.0,
          'kcal': 198.0,
          'protein_g': 30.0,
          'carb_g': 0.0,
          'fat_g': 8.0,
        },
      ];
  return {
    'model': 'calorie-lens',
    'recognized': recognized,
    'ingredients': recognized ? list : [],
    'totals':
        totals ??
        {
          'grams': 300.0,
          'kcal': 432.0,
          'protein_g': 34.3,
          'carb_g': 51.0,
          'fat_g': 8.4,
        },
  };
}

class _Integrity implements IntegrityTokenSource {
  @override
  Future<String?> tokenFor(String requestBody) async => 'integrity-token';

  @override
  Future<String?> tokenForBytes(List<int> requestBody) async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late String photo;
  late IntegrityTokenSource previousIntegrity;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('food_photo_test');
    final big = img.Image(width: 3000, height: 2000);
    img.fill(big, color: img.ColorRgb8(200, 120, 40));
    photo = '${dir.path}/meal.png';
    await File(photo).writeAsBytes(img.encodePng(big));
  });

  tearDownAll(() async {
    await dir.delete(recursive: true);
  });

  setUp(() async {
    SecureKeyStore.resetForTesting();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues(aiConsentPrefs());
    await SecureKeyStore.writeAccountToken(_token);
    previousIntegrity = PlayIntegrityService.instance;
    PlayIntegrityService.instance = _Integrity();
  });

  tearDown(() => PlayIntegrityService.instance = previousIntegrity);

  FoodPhotoService serviceFor(
    Future<http.Response> Function(http.Request) handler, {
    List<http.Request>? seen,
  }) => FoodPhotoService(
    openaiService: OpenAIService(
      httpClient: MockClient((request) {
        seen?.add(request);
        return handler(request);
      }),
    ),
  );

  group('request', () {
    test('uses the managed base URL, bearer token and integrity header', () async {
      final seen = <http.Request>[];
      final service = serviceFor(
        (_) async => http.Response(jsonEncode(_response()), 200),
        seen: seen,
      );

      final analysis = await service.analyze(photo);

      expect(analysis, isNotNull);
      final request = seen.single;
      expect(request.method, 'POST');
      expect(
        request.url.toString(),
        '${OpenAIService.managedBaseUrl}/food-photo',
      );
      expect(request.headers['Authorization'], 'Bearer $_token');
      expect(request.headers['X-PlatePal-Integrity'], 'integrity-token');
      expect(request.headers['Content-Type'], startsWith('application/json'));
    });

    test('sends a JPEG with a long side of about 1280 px, below 5 MB', () async {
      final seen = <http.Request>[];
      final service = serviceFor(
        (_) async => http.Response(jsonEncode(_response()), 200),
        seen: seen,
      );
      await service.analyze(photo);

      final body = jsonDecode(seen.single.body) as Map<String, dynamic>;
      expect(body.keys, ['image']);
      final image = body['image'] as String;
      expect(image, startsWith('data:image/jpeg;base64,'));
      final bytes = base64Decode(image.substring(image.indexOf(',') + 1));
      expect(bytes.length, lessThan(foodPhotoMaxBytes));
      final decoded = img.decodeJpg(bytes)!;
      expect([decoded.width, decoded.height].reduce((a, b) => a > b ? a : b), 1280);
    });

    test('small photos are not enlarged', () {
      final small = img.Image(width: 400, height: 300);
      final jpeg = prepareFoodPhotoJpeg(
        img.encodePng(small),
      );
      final decoded = img.decodeJpg(jpeg)!;
      expect((decoded.width, decoded.height), (400, 300));
    });

    test('an unreadable photo is not available and sends nothing', () async {
      final seen = <http.Request>[];
      final service = serviceFor(
        (_) async => http.Response(jsonEncode(_response()), 200),
        seen: seen,
      );
      final broken = '${dir.path}/broken.jpg';
      await File(broken).writeAsBytes([1, 2, 3]);

      expect(await service.analyze(broken), isNull);
      expect(await service.analyze('${dir.path}/missing.jpg'), isNull);
      expect(seen, isEmpty);
    });

    test('without consent or account nothing is sent', () async {
      final seen = <http.Request>[];
      final service = serviceFor(
        (_) async => http.Response(jsonEncode(_response()), 200),
        seen: seen,
      );

      SharedPreferences.setMockInitialValues({});
      expect(await service.analyze(photo), isNull);

      SharedPreferences.setMockInitialValues(aiConsentPrefs());
      await SecureKeyStore.deleteAccountToken();
      expect(await service.analyze(photo), isNull);
      expect(seen, isEmpty);
    });

    test('never prints the photo or the token', () async {
      final service = serviceFor(
        (_) async => http.Response('{"error": "$_token"}', 503),
      );
      final logs = <String>[];
      final original = debugPrint;
      debugPrint = (message, {wrapWidth}) => logs.add(message ?? '');
      try {
        await service.analyze(photo);
        final throwing = serviceFor((_) async => throw Exception(_token));
        await throwing.analyze(photo);
      } finally {
        debugPrint = original;
      }
      final all = logs.join('\n');
      expect(all, isNot(contains(_token)));
      expect(all, isNot(contains('base64')));
    });
  });

  group('answers', () {
    Future<FoodPhotoAnalysis?> analyzeWith(http.Response response) =>
        serviceFor((_) async => response).analyze(photo);

    test('a recognised meal keeps ingredients, names and totals', () async {
      final analysis = await analyzeWith(
        http.Response(jsonEncode(_response()), 200),
      );

      expect(analysis!.model, 'calorie-lens');
      expect(analysis.ingredients, hasLength(2));
      final rice = analysis.ingredients.first;
      expect(rice.grams, 180);
      expect(rice.kcal, 234);
      expect(rice.nameFor('de'), 'weißer Reis');
      expect(rice.nameFor('es'), 'arroz blanco');
      expect(rice.nameFor('fr'), 'white rice');
      expect(analysis.totalGrams, 300);
      expect(analysis.totalKcal, 432);
      expect(analysis.totalProtein, 34.3);
    });

    test('recognized false is not available', () async {
      expect(
        await analyzeWith(
          http.Response(jsonEncode(_response(recognized: false)), 200),
        ),
        isNull,
      );
    });

    test('every error status is not available', () async {
      for (final status in [400, 401, 403, 429, 500, 503]) {
        expect(
          await analyzeWith(
            http.Response(jsonEncode(_response()), status),
          ),
          isNull,
          reason: '$status',
        );
      }
    });

    test('a timeout or a dead connection is not available', () async {
      expect(
        await serviceFor((_) async => throw TimeoutException('slow')).analyze(photo),
        isNull,
      );
      expect(
        await serviceFor(
          (_) async => throw const SocketException('offline'),
        ).analyze(photo),
        isNull,
      );
    });

    test('malformed, negative and non-finite answers are not available', () {
      Map<String, dynamic> withIngredient(Map<String, dynamic> change) {
        final base = _response();
        final first = {
          ...(base['ingredients'] as List).first as Map<String, dynamic>,
          ...change,
        };
        return {
          ...base,
          'ingredients': [first, (base['ingredients'] as List).last],
        };
      }

      final bad = <String, Object?>{
        'not json object': 'text',
        'list': <Object?>[],
        'recognized as string': {..._response(), 'recognized': 'true'},
        'no ingredients': {..._response(), 'ingredients': <Object?>[]},
        'ingredients not a list': {..._response(), 'ingredients': 'rice'},
        'no totals': {..._response()}..remove('totals'),
        'negative kcal': withIngredient({'kcal': -1.0}),
        'negative grams': withIngredient({'grams': -180.0}),
        'zero grams': withIngredient({'grams': 0}),
        'string grams': withIngredient({'grams': '180'}),
        'missing id': withIngredient({'id': null}),
        'missing macro': withIngredient({'fat_g': null}),
        'ingredient not an object': {
          ..._response(),
          'ingredients': ['rice'],
        },
        'negative total': _response(
          totals: {
            'grams': 300.0,
            'kcal': -432.0,
            'protein_g': 34.3,
            'carb_g': 51.0,
            'fat_g': 8.4,
          },
        ),
        'totals that are not the sums': _response(
          totals: {
            'grams': 300.0,
            'kcal': 900.0,
            'protein_g': 34.3,
            'carb_g': 51.0,
            'fat_g': 8.4,
          },
        ),
      };
      for (final entry in bad.entries) {
        expect(
          FoodPhotoAnalysis.tryParse(entry.value),
          isNull,
          reason: entry.key,
        );
      }
    });

    test('infinity from an overflowing number is not available', () async {
      final text = jsonEncode(_response()).replaceFirst('234.0', '1e999');
      expect(await analyzeWith(http.Response(text, 200)), isNull);
    });

    test('a body that is not JSON is not available', () async {
      expect(await analyzeWith(http.Response('<html>', 200)), isNull);
      expect(await analyzeWith(http.Response('', 200)), isNull);
    });

    test('sums that differ from the totals only by rounding are fine', () {
      final analysis = FoodPhotoAnalysis.tryParse(
        _response(
          totals: {
            'grams': 300.4,
            'kcal': 431.6,
            'protein_g': 34.3,
            'carb_g': 51.0,
            'fat_g': 8.4,
          },
        ),
      );
      expect(analysis, isNotNull);
      expect(analysis!.totalKcal, 431.6);
    });

    test('a missing name falls back to the id without underscores', () {
      final analysis = FoodPhotoAnalysis.tryParse(
        _response(
          ingredients: [
            {
              'id': 'white_rice',
              'grams': 300.0,
              'kcal': 432.0,
              'protein_g': 34.3,
              'carb_g': 51.0,
              'fat_g': 8.4,
            },
          ],
        ),
      );
      expect(analysis!.ingredients.single.nameFor('de'), 'white rice');
    });
  });
}
