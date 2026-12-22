import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/themes/app_icons.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/screens/dish_create_screen.dart';
import 'package:platepal_tracker/services/ai/ai_consent_service.dart';
import 'package:platepal_tracker/services/ai/dish_nutrition_estimator.dart';
import 'package:platepal_tracker/services/chat/openai_service.dart';
import 'package:platepal_tracker/services/data/dish_import_draft.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeEstimator extends DishNutritionEstimator {
  _FakeEstimator({this.consent = true, this.configured = true, this.fail});

  bool consent;
  final bool configured;
  final DishNutritionFailure? fail;
  int calls = 0;
  Map<String, Object?>? last;

  @override
  Future<bool> isConfigured() async => configured;

  @override
  Future<bool> hasConsent() async => consent;

  @override
  Future<AiMode> mode() async => AiMode.managed;

  @override
  Future<DishNutritionEstimate> estimate({
    required String name,
    String? description,
    required List<String> ingredients,
    required double servings,
  }) async {
    calls++;
    last = {'name': name, 'ingredients': ingredients, 'servings': servings};
    if (fail != null) throw DishNutritionException(fail!);
    return const DishNutritionEstimate(
      calories: 640,
      protein: 31.5,
      carbs: 70,
      fat: 24,
      fiber: 6,
    );
  }
}

class _ConsentOpenAI extends OpenAIService {
  @override
  Future<bool> isConfigured() async => true;

  @override
  Future<ChatCompletionResponse> sendChatRequest({
    required List<Map<String, dynamic>> messages,
    double temperature = 0.7,
    int? maxTokens,
    Map<String, dynamic>? responseFormat,
    String? imageUri,
    List<Map<String, dynamic>>? tools,
    dynamic toolChoice,
  }) async => throw const AiConsentRequiredException(AiMode.managed);
}

Future<void> _pump(WidgetTester tester, DishNutritionEstimator estimator) {
  return tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: DishCreateScreenAdvanced(
        importedDraft: DishImportDraft.namesOnly(
          name: 'Veggie Curry',
          description: 'Mild',
          ingredientNames: const ['Rice', 'Chickpeas'],
          source: 'inbox',
        ),
        nutritionEstimator: estimator,
      ),
    ),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('parseDishNutrition', () {
    test('reads plausible numbers, also inside prose', () {
      final json = jsonEncode({
        'calories': 500,
        'protein_g': 20,
        'carbs_g': 60.5,
        'fat_g': 15,
        'fiber_g': 5,
      });
      expect(parseDishNutrition(json)!.carbs, 60.5);
      expect(parseDishNutrition('Here you go: $json')!.calories, 500);
    });

    test('rejects missing, negative, absurd and non-numeric values', () {
      for (final bad in [
        '',
        'no json',
        '{"calories": 500}',
        '{"calories":-1,"protein_g":1,"carbs_g":1,"fat_g":1,"fiber_g":1}',
        '{"calories":99999,"protein_g":1,"carbs_g":1,"fat_g":1,"fiber_g":1}',
        '{"calories":"500","protein_g":1,"carbs_g":1,"fat_g":1,"fiber_g":1}',
      ]) {
        expect(parseDishNutrition(bad), isNull, reason: bad);
      }
    });
  });

  test('the estimator goes through the consent gate of the chat service', () {
    expect(
      DishNutritionEstimator(
        openAIService: _ConsentOpenAI(),
      ).estimate(name: 'x', ingredients: const [], servings: 1),
      throwsA(isA<AiConsentRequiredException>()),
    );
  });

  testWidgets('nothing is estimated until the user taps the button', (
    tester,
  ) async {
    final estimator = _FakeEstimator();
    await _pump(tester, estimator);
    await tester.pumpAndSettle();
    expect(estimator.calls, 0);
    expect(find.text('Fill in nutrition with AI'), findsOneWidget);
    expect(find.byKey(const ValueKey('platepal-ai-fill-note')), findsNothing);
  });

  testWidgets('tap fills editable values, shows the AI label and review note', (
    tester,
  ) async {
    final estimator = _FakeEstimator();
    await _pump(tester, estimator);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fill in nutrition with AI'));
    await tester.pumpAndSettle();

    expect(estimator.calls, 1);
    expect(estimator.last!['ingredients'], ['Rice', 'Chickpeas']);
    expect(find.byKey(const ValueKey('platepal-ai-fill-note')), findsOneWidget);
    expect(find.byIcon(AppIcons.sparkles), findsWidgets);
    // Nothing was saved: still the unsaved form with its save button.
    expect(find.byType(DishCreateScreenAdvanced), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets(
    'without consent the sheet opens and "Not now" estimates nothing',
    (tester) async {
      final estimator = _FakeEstimator(consent: false);
      await _pump(tester, estimator);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fill in nutrition with AI'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Not now'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pump(const Duration(seconds: 1));
      expect(estimator.calls, 0);
      expect(find.byKey(const ValueKey('platepal-ai-fill-note')), findsNothing);
    },
  );

  testWidgets('AI not set up and failures are explained, nothing is filled', (
    tester,
  ) async {
    final notConfigured = _FakeEstimator(configured: false);
    await _pump(tester, notConfigured);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fill in nutrition with AI'));
    await tester.pumpAndSettle();
    expect(
      find.text('Set up AI in the settings to estimate nutrition.'),
      findsOneWidget,
    );
    expect(notConfigured.calls, 0);

    final failing = _FakeEstimator(fail: DishNutritionFailure.invalidAnswer);
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, failing);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fill in nutrition with AI'));
    await tester.pumpAndSettle();
    expect(find.textContaining("Couldn't estimate"), findsOneWidget);
    expect(find.byKey(const ValueKey('platepal-ai-fill-note')), findsNothing);
  });

  testWidgets('the photo is optional and PlatePal photos are not transferred', (
    tester,
  ) async {
    await _pump(tester, _FakeEstimator());
    await tester.pumpAndSettle();
    expect(
      find.text(
        "PlatePal's photo is not transferred. You can add your own below.",
      ),
      findsOneWidget,
    );
    // The existing image picker entry point is on the form (camera/gallery).
    expect(find.byIcon(AppIcons.imageAdd), findsWidgets);
  });
}
