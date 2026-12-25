import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:platepal_tracker/models/chat_types.dart';
import 'package:platepal_tracker/models/dish_models.dart';
import 'package:platepal_tracker/repositories/dish_repository.dart';
import 'package:platepal_tracker/repositories/meal_repository.dart';
import 'package:platepal_tracker/repositories/user_profile_repository.dart';
import 'package:platepal_tracker/services/chat/chat_agent_service.dart';
import 'package:platepal_tracker/services/chat/food_photo_settings.dart';
import 'package:platepal_tracker/services/chat/openai_service.dart';
import 'package:platepal_tracker/services/chat/system_prompts.dart';
import 'package:platepal_tracker/services/secure_key_store.dart';
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:platepal_tracker/services/storage/dish_service.dart';
import 'package:platepal_tracker/services/user_session_service.dart';
import 'package:platepal_tracker/utils/unit_conversion.dart';
import 'package:platepal_tracker/utils/weight_check.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/ai_consent_prefs.dart';

const _bot = BotConfiguration(
  type: 'nutritionist',
  name: 'PlatePal',
  behaviorType: 'helpful',
);

const _token = 'pptr_aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

/// What the food photo model answers: rounded like the backend does, so the
/// sums of the ingredients differ from the totals.
Map<String, dynamic> _foodPhotoAnswer() => {
  'model': 'calorie-lens',
  'recognized': true,
  'ingredients': [
    {
      'id': 'white_rice',
      'name': {'en': 'white rice', 'de': 'weißer Reis', 'es': 'arroz blanco'},
      'grams': 180.3,
      'kcal': 234.4,
      'protein_g': 4.3,
      'carb_g': 51.0,
      'fat_g': 0.4,
      'confidence': 0.93,
    },
    {
      'id': 'chicken',
      'name': {'en': 'chicken', 'de': 'Hähnchen', 'es': 'pollo'},
      'grams': 119.8,
      'kcal': 197.7,
      'protein_g': 30.0,
      'carb_g': 0.0,
      'fat_g': 8.0,
    },
  ],
  'totals': {
    'grams': 300.1,
    'kcal': 432.3,
    'protein_g': 34.3,
    'carb_g': 51.0,
    'fat_g': 8.4,
  },
};

http.Response _completion(Map<String, dynamic> message, {String? finish}) =>
    http.Response(
      jsonEncode({
        'id': 'cmpl-1',
        'object': 'chat.completion',
        'created': 0,
        'model': 'gpt-4o',
        'choices': [
          {
            'index': 0,
            'finish_reason': finish ?? 'stop',
            'message': message,
          },
        ],
      }),
      200,
    );

Map<String, dynamic> _toolCall(String name, Map<String, dynamic> args, [int n = 1]) => {
  'id': 'call_$n',
  'type': 'function',
  'function': {'name': name, 'arguments': jsonEncode(args)},
};

/// The chat model's own idea of the dish: different ingredients and numbers.
Map<String, dynamic> _chatDish(String name, String reply, {String? recommendation}) =>
    _toolCall('create_new_dish', {
      'name': name,
      'reply_text': reply,
      if (recommendation != null) 'recommendation': recommendation,
      'ingredients': [
        {
          'name': 'Pasta',
          'quantity': 500,
          'unit': 'g',
          'calories_per_100': 350,
          'protein_per_100': 12,
          'carbs_per_100': 70,
          'fat_per_100': 2,
        },
      ],
    });

/// Fake PlatePal backend: the food photo endpoint and the chat model.
class _Backend {
  int foodPhotoCalls = 0;
  int thinkingCalls = 0;
  int verificationCalls = 0;
  final chatRequests = <Map<String, dynamic>>[];

  Future<http.Response> Function() foodPhoto =
      () async => http.Response(jsonEncode(_foodPhotoAnswer()), 200);

  /// Tool calls of response generation; one list per request.
  List<Map<String, dynamic>> toolCalls = [_chatDish('Pasta', 'Nice pasta.')];

  /// Verification decisions in order; then `continueNormally`.
  List<String> verification = [];

  List<Map<String, dynamic>> get responseRequests =>
      chatRequests.where((r) => r['tools'] != null).toList();

  late final client = MockClient((request) async {
    if (request.url.path.endsWith('/food-photo')) {
      foodPhotoCalls++;
      return foodPhoto();
    }
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    chatRequests.add(body);
    final messages = body['messages'] as List<dynamic>;
    final system = (messages.first as Map)['content'];
    if (body['tools'] != null) {
      return _completion({
        'role': 'assistant',
        'content': null,
        'tool_calls': toolCalls,
      }, finish: 'tool_calls');
    }
    if (system is String &&
        system.startsWith(SystemPrompts.analysisPrompt.substring(0, 60))) {
      thinkingCalls++;
      return _completion({
        'role': 'assistant',
        'content': jsonEncode({
          'userIntent': 'The user shows a meal',
          'contextRequirements': {
            'needsNutritionAdvice': true,
            'needsConversationHistory': false,
          },
          'responseRequirements': ['dish_creation'],
        }),
      });
    }
    verificationCalls++;
    final decision =
        verification.isNotEmpty ? verification.removeAt(0) : 'continueNormally';
    return _completion({
      'role': 'assistant',
      'content': jsonEncode({
        'decision': decision,
        'confidence': 0.95,
        'reasoning': 'Fine.',
      }),
    });
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late _Backend backend;
  late Directory dir;
  late String photo;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('food_photo_pipeline');
    final image = img.Image(width: 640, height: 480);
    img.fill(image, color: img.ColorRgb8(200, 160, 90));
    photo = '${dir.path}/meal.jpg';
    await File(photo).writeAsBytes(img.encodeJpg(image));
  });

  tearDownAll(() => dir.delete(recursive: true));

  Future<ChatAgentService> buildService({
    bool deepSearch = false,
    bool managed = true,
    bool allowed = true,
    bool? switchOn,
    String language = 'en',
  }) async {
    SecureKeyStore.resetForTesting();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({
      ...aiConsentPrefs(),
      if (managed) 'openai_ai_mode': 'managed' else 'openai_api_key': 'sk-test',
      if (allowed) FoodPhotoSettings.allowedKey: true,
      if (switchOn != null) FoodPhotoSettings.enabledKey: switchOn,
      'deep_search_enabled': deepSearch,
      'app_locale': language,
    });
    if (managed) await SecureKeyStore.writeAccountToken(_token);
    await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
    final session = UserSessionService(await SharedPreferences.getInstance());
    backend = _Backend();
    return ChatAgentService(
      openaiService: OpenAIService(httpClient: backend.client),
      dishRepository: DishRepository(),
      mealRepository: MealRepository(userSessionService: session),
      userProfileRepository: UserProfileRepository(userSessionService: session),
      dishService: DishService(),
    );
  }

  Future<ChatResponse> send(
    ChatAgentService service, {
    String? image,
    bool Function()? isCancelled,
  }) => service.processMessage(
    userMessage: 'What is this?',
    conversationHistory: const [],
    botConfig: _bot,
    imageUri: image ?? photo,
    isCancelled: isCancelled,
  );

  List<Map<String, dynamic>> cards(ChatResponse response) =>
      ((response.metadata!['dishesProcessed'] as Map)['validatedDishes'] as List)
          .cast<Map<String, dynamic>>();

  String systemPrompt() =>
      ((backend.responseRequests.first['messages'] as List).first
              as Map)['content']
          as String;

  /// The one dish of the answer is the food photo model's, to the number.
  void expectModelDish(ChatResponse response, {String language = 'en'}) {
    final list = cards(response);
    expect(list, hasLength(1));
    final dish = ProcessedDish.fromJson(list.single);
    expect(dish.totalNutrition.calories, 432.3);
    expect(dish.totalNutrition.protein, 34.3);
    expect(dish.totalNutrition.carbs, 51.0);
    expect(dish.totalNutrition.fat, 8.4);
    expect(dish.ingredients, hasLength(2));
    expect(dish.ingredients.map((i) => i.unit).toSet(), {'g'});
    expect(dish.ingredients.map((i) => i.amount), [180.3, 119.8]);
    expect(dish.ingredients.map((i) => i.name).toList(), switch (language) {
      'de' => ['weißer Reis', 'Hähnchen'],
      'es' => ['arroz blanco', 'pollo'],
      _ => ['white rice', 'chicken'],
    });
    expect((response.metadata!['foodPhoto'] as Map)['model'], 'calorie-lens');
    expect(response.metadata!['hasImage'], isTrue);
    final one = response.dishes!.single;
    expect(one.nutrition.calories, 432.3);
    expect(one.ingredients, hasLength(2));
    expect(one.id, dish.id);
  }

  for (final deepSearch in [false, true]) {
    group(deepSearch ? 'deep search pipeline' : 'default pipeline', () {
      test('asks the model once and gives the chat model fixed facts', () async {
        final service = await buildService(deepSearch: deepSearch);
        final response = await send(service);

        expect(backend.foodPhotoCalls, 1);
        expect(backend.responseRequests, hasLength(1));
        final prompt = systemPrompt();
        expect(prompt, contains('[Food photo analysis - fixed facts]'));
        expect(prompt, contains('- white rice: 180.3 g, 234.4 kcal'));
        expect(prompt, contains('Total: 300.1 g, 432.3 kcal'));
        expect(prompt, contains('only'));
        expectModelDish(response);
        expect(response.dishes!.single.name, 'Pasta');
      });

      test('replaces what the chat model returned for the dish', () async {
        final service = await buildService(deepSearch: deepSearch);
        final response = await send(service);

        // The chat model said 500 g pasta, 1750 kcal; none of it survives.
        expectModelDish(response);
        final dish = ProcessedDish.fromJson(cards(response).single);
        expect(dish.name, 'Pasta');
        expect(
          dish.ingredients.map((i) => i.name),
          isNot(contains('Pasta')),
        );
      });

      test('also when the chat model returned no dish', () async {
        final service = await buildService(deepSearch: deepSearch);
        backend.toolCalls = [
          _toolCall('provide_chat_response', {'reply_text': 'Looks tasty!'}),
        ];
        final response = await send(service);

        expectModelDish(response);
        expect(response.replyText, 'Looks tasty!');
        expect(response.dishes!.single.name, 'white rice, chicken');
      });

      test('also when the chat model returned several dishes', () async {
        final service = await buildService(deepSearch: deepSearch);
        backend.toolCalls = [
          _chatDish('First plate', 'Two plates!'),
          _toolCall('create_new_dish', {
            'name': 'Second plate',
            'reply_text': 'Two plates!',
            'ingredients': [
              {
                'name': 'Cake',
                'quantity': 100,
                'unit': 'g',
                'calories_per_100': 400,
                'protein_per_100': 5,
                'carbs_per_100': 50,
                'fat_per_100': 20,
              },
            ],
          }, 2),
        ];
        final response = await send(service);

        expectModelDish(response);
        expect(response.dishes!.single.name, 'First plate');
      });

      test('also when the chat model pointed to a saved dish', () async {
        final service = await buildService(deepSearch: deepSearch);
        backend.toolCalls = [
          _toolCall('reference_existing_dish', {
            'dish_id': 'saved-dish-1',
            'dish_name': 'My saved lasagne',
            'reply_text': 'This is your lasagne.',
          }),
        ];
        final response = await send(service);

        expectModelDish(response);
        final dish = ProcessedDish.fromJson(cards(response).single);
        expect(dish.id, isNot('saved-dish-1'));
        expect(cards(response).single['reference'], isNot(true));
      });

      test('ingredient names and the neutral reply follow the app language', () async {
        for (final language in ['de', 'es']) {
          final service = await buildService(
            deepSearch: deepSearch,
            language: language,
          );
          backend.toolCalls = [
            _chatDish('Teller', 'Das sind genau 1750 Kalorien.'),
          ];
          final response = await send(service);

          expectModelDish(response, language: language);
          expect(
            response.replyText,
            language == 'de'
                ? contains('Ich habe dein Foto analysiert')
                : contains('He analizado tu foto'),
          );
        }
      });

      test('contradicting calories in the reply are replaced', () async {
        final service = await buildService(deepSearch: deepSearch);
        backend.toolCalls = [
          _chatDish(
            'Pasta',
            'That is roughly 1750 kcal.',
            recommendation: 'Aim for 600 g of vegetables.',
          ),
        ];
        final response = await send(service);

        expect(response.replyText, startsWith('I analysed your photo.'));
        expect(response.replyText, isNot(contains('1750')));
        expect(response.recommendation, isNull);
        expectModelDish(response);
      });

      test('a reply that agrees with the dish is kept', () async {
        final service = await buildService(deepSearch: deepSearch);
        backend.toolCalls = [
          _chatDish(
            'Rice bowl',
            'A bowl with about 432 kcal and 180 g of rice. Enjoy!',
            recommendation: 'Add some vegetables.',
          ),
        ];
        final response = await send(service);

        expect(response.replyText, contains('432 kcal'));
        expect(response.recommendation, 'Add some vegetables.');
      });

      test('the weight check works on the dish unchanged', () async {
        final service = await buildService(deepSearch: deepSearch);
        final response = await send(service);
        final dish = ProcessedDish.fromJson(cards(response).single);

        expect(dishWeightGrams(dish), closeTo(300.1, 0.001));
        final scaled = withTotalWeight(
          dish,
          WeightCheckState(estimatedGrams: 300.1, original: dish),
          600,
        )!;
        expect(dishWeightGrams(scaled), closeTo(600, 0.01));
        expect(
          scaled.totalNutrition.calories,
          closeTo(432.3 * 600 / 300.1, 0.01),
        );
        final lessRice = withIngredientAmount(dish, 0, 100)!;
        final delta = (180.3 - 100) * (234.4 / 180.3);
        expect(
          lessRice.totalNutrition.calories,
          closeTo(432.3 - delta, 0.01),
        );
        expect(
          ingredientGrams(lessRice.ingredients[0].amount, 'g'),
          100,
        );
      });

      test('nothing is asked again for internal restarts', () async {
        final service = await buildService(deepSearch: deepSearch);
        backend.verification = ['restartThinking', 'retryWithAdditions'];
        final response = await send(service);

        expect(backend.foodPhotoCalls, 1);
        expectModelDish(response);
        if (deepSearch) {
          expect(
            backend.thinkingCalls,
            greaterThan(1),
            reason: 'the pipeline really restarted',
          );
        }
      });

      test('a message dropped while it was processed is not analysed', () async {
        final service = await buildService(deepSearch: deepSearch);
        final response = await send(service, isCancelled: () => true);

        expect(backend.foodPhotoCalls, 0);
        expect(response.metadata!.containsKey('foodPhoto'), isFalse);
        expect(response.dishes!.single.name, 'Pasta');
        expect(response.dishes!.single.ingredients.single.name, 'Pasta');
      });
    });
  }

  test('a message dropped during the analysis ignores its result', () async {
    final service = await buildService();
    var dropped = false;
    backend.foodPhoto = () async {
      dropped = true;
      return http.Response(jsonEncode(_foodPhotoAnswer()), 200);
    };
    final response = await send(service, isCancelled: () => dropped);

    expect(backend.foodPhotoCalls, 1);
    expect(response.metadata!.containsKey('foodPhoto'), isFalse);
    expect(systemPrompt(), isNot(contains('Food photo analysis')));
    expect(response.dishes!.single.ingredients.single.name, 'Pasta');
  });

  group('exactly as before', () {
    Future<void> expectPreviousFlow(
      ChatResponse response,
      _Backend backend, {
      required int foodPhotoCalls,
    }) async {
      expect(backend.foodPhotoCalls, foodPhotoCalls);
      expect(response.metadata!.containsKey('foodPhoto'), isFalse);
      expect(
        backend.responseRequests.single['messages'].toString(),
        isNot(contains('Food photo analysis')),
      );
      final dish = response.dishes!.single;
      expect(dish.name, 'Pasta');
      expect(dish.ingredients.single.name, 'Pasta');
      expect(dish.nutrition.calories, closeTo(1750, 0.01));
      expect(response.replyText, 'Nice pasta.');
    }

    test('own-key mode', () async {
      final service = await buildService(managed: false);
      final response = await send(service);
      await expectPreviousFlow(response, backend, foodPhotoCalls: 0);
    });

    test('text-only message', () async {
      final service = await buildService();
      final response = await service.processMessage(
        userMessage: 'What is a good breakfast?',
        conversationHistory: const [],
        botConfig: _bot,
      );
      await expectPreviousFlow(response, backend, foodPhotoCalls: 0);
    });

    test('switch off', () async {
      final service = await buildService(switchOn: false);
      final response = await send(service);
      await expectPreviousFlow(response, backend, foodPhotoCalls: 0);
    });

    test('account without the flag', () async {
      final service = await buildService(allowed: false);
      final response = await send(service);
      await expectPreviousFlow(response, backend, foodPhotoCalls: 0);
    });

    test('nothing recognised', () async {
      final service = await buildService();
      backend.foodPhoto =
          () async => http.Response(
            jsonEncode({
              'model': 'calorie-lens',
              'recognized': false,
              'ingredients': [],
              'totals': {
                'grams': 0,
                'kcal': 0,
                'protein_g': 0,
                'carb_g': 0,
                'fat_g': 0,
              },
            }),
            200,
          );
      final response = await send(service);
      await expectPreviousFlow(response, backend, foodPhotoCalls: 1);
    });

    for (final status in [400, 401, 403, 429, 503]) {
      test('error $status', () async {
        final service = await buildService();
        backend.foodPhoto =
            () async => http.Response('{"error": {"code": "x"}}', status);
        final response = await send(service);
        await expectPreviousFlow(response, backend, foodPhotoCalls: 1);
      });
    }

    test('timeout', () async {
      final service = await buildService();
      backend.foodPhoto = () async => throw TimeoutException('slow');
      final response = await send(service);
      await expectPreviousFlow(response, backend, foodPhotoCalls: 1);
    });

    test('a malformed answer', () async {
      final service = await buildService();
      backend.foodPhoto = () async => http.Response('{"recognized": true}', 200);
      final response = await send(service);
      await expectPreviousFlow(response, backend, foodPhotoCalls: 1);
    });
  });
}
