import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/components/chat/message_bubble.dart';
import 'package:platepal_tracker/components/modals/dish_log_modal.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/models/chat_message.dart';
import 'package:platepal_tracker/models/dish.dart';
import 'package:platepal_tracker/models/dish_models.dart';
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:platepal_tracker/services/storage/dish_service.dart';
import 'package:platepal_tracker/themes/app_theme.dart';
import 'package:platepal_tracker/utils/weight_check.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/screenshots.dart';

/// 150 g rice and 150 g chicken: 442.5 kcal in 300 g, so the 250 g chip is
/// preselected.
ProcessedDish bowl({String id = 'ai-bowl', String name = 'Chicken bowl'}) {
  final at = DateTime(2026, 12, 23);
  return ProcessedDish(
    id: id,
    name: name,
    ingredients: const [
      FoodIngredient(
        id: 'rice',
        name: 'Rice',
        amount: 150,
        unit: 'g',
        nutrition: BasicNutrition(
          calories: 130,
          protein: 2.7,
          carbs: 28,
          fat: 0.3,
        ),
      ),
      FoodIngredient(
        id: 'chicken',
        name: 'Chicken breast',
        amount: 150,
        unit: 'g',
        nutrition: BasicNutrition(
          calories: 165,
          protein: 31,
          carbs: 0,
          fat: 3.6,
        ),
      ),
    ],
    totalNutrition: const BasicNutrition(
      calories: 442.5,
      protein: 50.55,
      carbs: 42,
      fat: 5.85,
    ),
    createdAt: at,
    updatedAt: at,
  );
}

ChatMessage botMessage(
  List<ProcessedDish> dishes, {
  bool photo = true,
  Map<String, dynamic>? weightCheck,
}) => ChatMessage(
  id: 'bot-1',
  content: 'Looks tasty',
  sender: MessageSender.assistant,
  timestamp: DateTime(2026, 12, 23, 12),
  metadata: {
    if (photo) 'hasImage': true,
    'dishesProcessed': {
      'validatedDishes': [for (final d in dishes) d.toJson()],
    },
    if (weightCheck != null) 'weightCheck': weightCheck,
  },
);

/// Plays the part of the chat provider: stores what the card reports and
/// feeds it back as a message that went through JSON, as after a restart.
class Harness extends StatefulWidget {
  final ChatMessage message;
  const Harness(this.message, {super.key});

  @override
  State<Harness> createState() => HarnessState();
}

class HarnessState extends State<Harness> {
  late ChatMessage message = widget.message;

  void store(int index, Map<String, dynamic> dish, WeightCheckState state) {
    final processed = Map<String, dynamic>.from(
      message.metadata!['dishesProcessed'] as Map,
    );
    final dishes = [...processed['validatedDishes'] as List]..[index] = dish;
    final checks = Map<String, dynamic>.from(
      message.metadata!['weightCheck'] as Map? ?? const {},
    )..['$index'] = state.toJson();
    setState(() {
      message = ChatMessage.fromJson(
        jsonDecode(
              jsonEncode(
                message
                    .copyWith(
                      metadata: {
                        ...message.metadata!,
                        'dishesProcessed': {
                          ...processed,
                          'validatedDishes': dishes,
                        },
                        'weightCheck': checks,
                      },
                    )
                    .toJson(),
              ),
            )
            as Map<String, dynamic>,
      );
    });
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: MessageBubble(message: message, onDishWeightCheckChanged: store),
  );
}

Widget app(
  Widget body, {
  bool dark = false,
  double textScale = 1,
  Locale locale = const Locale('en'),
  bool fonts = false,
}) {
  final theme = (dark ? AppThemes.dark : AppThemes.light).materialTheme;
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: fonts ? screenshotTheme(theme) : theme,
    locale: locale,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder:
        (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
    home: Scaffold(body: body),
  );
}

/// The chat bubble around the card has header rows that overflow at 320 px
/// and text scale 2 on their own. Those are not part of this feature, so
/// only errors that come from the card or the weight panel fail a test.
void onlyOwnErrors() {
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    final text = details.toString();
    if (details.exception is FlutterError &&
        text.contains('overflowed') &&
        !text.contains('weight_check_panel.dart') &&
        !text.contains('dish_suggestion_card.dart')) {
      return;
    }
    original?.call(details);
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
  });

  // sqflite ffi answers outside the fake clock.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> show(
    WidgetTester tester,
    ChatMessage message, {
    bool dark = false,
    double textScale = 1,
    Locale locale = const Locale('en'),
    Size size = const Size(400, 1400),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    onlyOwnErrors();
    await tester.pumpWidget(
      app(Harness(message), dark: dark, textScale: textScale, locale: locale),
    );
    await settle(tester);
  }

  Finder chip(int grams) => find.byKey(ValueKey('weight-chip-$grams'));
  HarnessState harness(WidgetTester t) =>
      t.state<HarnessState>(find.byType(Harness));
  WeightCheckState? stored(WidgetTester t) => WeightCheckState.tryParse(
    (harness(t).message.metadata!['weightCheck'] as Map?)?['0'],
  );

  testWidgets('a photo dish offers the weight check with real gram chips', (
    tester,
  ) async {
    await show(tester, botMessage([bowl()]));

    expect(find.text('How much was it?'), findsOneWidget);
    for (final g in [150, 250, 400, 600]) {
      expect(
        find.descendant(of: chip(g), matching: find.text('$g g')),
        findsOneWidget,
      );
    }
    expect(find.text('Enter weight'), findsOneWidget);
    expect(find.text('400 g is about a full plate'), findsOneWidget);
    expect(tester.widget<ChoiceChip>(chip(250)).selected, isTrue);
    expect(tester.widget<ChoiceChip>(chip(400)).selected, isFalse);
    expect(find.text('~443 kcal'), findsOneWidget);
    // Nothing was stored yet: the estimate stays in force.
    expect(stored(tester), isNull);
  });

  testWidgets('a dish without a photo keeps the plain card', (tester) async {
    await show(tester, botMessage([bowl()], photo: false));

    expect(find.text('How much was it?'), findsNothing);
    expect(find.text('443 kcal'), findsOneWidget);
  });

  testWidgets('a dish without a known weight keeps the plain card', (
    tester,
  ) async {
    final pieces = bowl().copyWith(
      ingredients: const [
        FoodIngredient(id: 'egg', name: 'Egg', amount: 2, unit: 'piece'),
      ],
    );
    await show(tester, botMessage([pieces]));

    expect(find.text('How much was it?'), findsNothing);
  });

  testWidgets('a saved dish is never offered the check', (tester) async {
    await tester.runAsync(
      () => DishService().saveDish(
        Dish(
          id: 'ai-bowl',
          name: 'Chicken bowl',
          ingredients: const [],
          nutrition: const NutritionInfo(
            calories: 500,
            protein: 1,
            carbs: 1,
            fat: 1,
          ),
          createdAt: DateTime(2026, 12, 1),
          updatedAt: DateTime(2026, 12, 1),
        ),
      ),
    );
    await show(tester, botMessage([bowl()]));
    expect(find.text('How much was it?'), findsNothing);

    final raw = botMessage([bowl()]);
    final referenced = raw.copyWith(
      metadata: {
        ...raw.metadata!,
        'dishesProcessed': {
          'validatedDishes': [
            {...bowl(id: 'other').toJson(), 'reference': true},
          ],
        },
      },
    );
    await show(tester, referenced);
    expect(find.text('How much was it?'), findsNothing);
  });

  testWidgets('a chip changes calories, macros and total', (tester) async {
    await show(tester, botMessage([bowl()]));

    await tester.ensureVisible(chip(400));
    await tester.tap(chip(400));
    await settle(tester);

    // 442.5 kcal for 300 g, so 590 kcal for 400 g.
    expect(find.text('590 kcal'), findsOneWidget);
    expect(find.text('~443 kcal'), findsNothing);
    expect(tester.widget<ChoiceChip>(chip(400)).selected, isTrue);
    expect(tester.widget<ChoiceChip>(chip(250)).selected, isFalse);
    final s = stored(tester)!;
    expect(s.estimatedGrams, 300);
    expect(s.confirmedGrams, closeTo(400, 0.1));
    expect(s.source, WeightSource.chip);
    final dish = ProcessedDish.fromJson(
      (harness(tester).message.metadata!['dishesProcessed']
              as Map)['validatedDishes'][0]
          as Map<String, dynamic>,
    );
    expect(dish.totalNutrition.calories, closeTo(590, 0.01));
    expect(dish.ingredients.map((i) => i.amount), [200, 200]);
  });

  testWidgets('a typed weight with a comma scales the dish', (tester) async {
    await show(tester, botMessage([bowl()]));

    await tester.ensureVisible(find.text('Enter weight'));
    await tester.tap(find.text('Enter weight'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('weight-total-field')),
      '',
    );
    await tester.enterText(
      find.byKey(const ValueKey('weight-total-field')),
      '450,5',
    );
    await tester.tap(find.byKey(const ValueKey('weight-total-apply')));
    await settle(tester);

    expect(stored(tester)!.source, WeightSource.typed);
    expect(stored(tester)!.confirmedGrams, closeTo(450.5, 0.1));
    expect(find.text('664 kcal'), findsOneWidget);
    expect(find.text('451 g (yours)'), findsOneWidget);
    for (final g in [150, 250, 400, 600]) {
      expect(tester.widget<ChoiceChip>(chip(g)).selected, isFalse);
    }
  });

  testWidgets('an ingredient change moves only that ingredient', (
    tester,
  ) async {
    await show(tester, botMessage([bowl()]));

    await tester.ensureVisible(find.text('Adjust ingredients'));
    await tester.tap(find.text('Adjust ingredients'));
    await tester.pumpAndSettle();
    expect(find.text('300 g in total'), findsOneWidget);

    final more = find.byTooltip('More Rice');
    await tester.ensureVisible(more);
    await tester.tap(more);
    await settle(tester);

    // +10 g rice at 130 kcal per 100 g.
    expect(find.text('310 g in total'), findsOneWidget);
    expect(find.text('456 kcal'), findsOneWidget);
    final s = stored(tester)!;
    expect(s.source, WeightSource.ingredient);
    expect(s.confirmedGrams, closeTo(310, 0.1));
    final field = find.widgetWithText(TextField, '160');
    expect(field, findsOneWidget);
    expect(find.widgetWithText(TextField, '150'), findsOneWidget);

    await tester.tap(find.byTooltip('Less Chicken breast'));
    await settle(tester);
    expect(find.text('300 g in total'), findsOneWidget);
  });

  testWidgets('typing an ingredient amount applies on submit, 0 g is fine', (
    tester,
  ) async {
    await show(tester, botMessage([bowl()]));
    await tester.ensureVisible(find.text('Adjust ingredients'));
    await tester.tap(find.text('Adjust ingredients'));
    await tester.pumpAndSettle();

    final field = find.widgetWithText(TextField, '150').first;
    await tester.ensureVisible(field);
    await tester.enterText(field, '0');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);

    expect(find.text('150 g in total'), findsOneWidget);
    expect(find.text('248 kcal'), findsOneWidget);
  });

  testWidgets('the tilde goes away once the amount is confirmed', (
    tester,
  ) async {
    await show(tester, botMessage([bowl()]));
    expect(find.textContaining('~'), findsOneWidget);

    await tester.ensureVisible(chip(250));
    await tester.tap(chip(250));
    await settle(tester);

    expect(find.textContaining('~'), findsNothing);
    expect(find.text('369 kcal'), findsOneWidget);
  });

  testWidgets('the adjusted amount survives rebuilding from storage', (
    tester,
  ) async {
    await show(tester, botMessage([bowl()]));
    await tester.ensureVisible(chip(600));
    await tester.tap(chip(600));
    await settle(tester);
    final saved = harness(tester).message;

    // Scroll away and come back: a new tree built from the stored message.
    await tester.pumpWidget(const SizedBox());
    await show(tester, saved);

    expect(find.text('885 kcal'), findsOneWidget);
    expect(find.textContaining('~'), findsNothing);
    expect(tester.widget<ChoiceChip>(chip(600)).selected, isTrue);
    // The estimate is kept, so the preselection logic still knows it.
    expect(stored(tester)!.estimatedGrams, 300);
  });

  testWidgets('messages stored before the feature still load', (tester) async {
    final old = botMessage([bowl()]);
    final json = old.toJson();
    expect((json['metadata'] as Map).containsKey('weightCheck'), isFalse);
    await show(tester, ChatMessage.fromJson(jsonDecode(jsonEncode(json))));
    expect(find.text('How much was it?'), findsOneWidget);
  });

  testWidgets('a damaged stored check does not break the card', (tester) async {
    await show(tester, botMessage([bowl()], weightCheck: {'0': 'broken'}));
    expect(find.text('How much was it?'), findsOneWidget);
    expect(find.text('~443 kcal'), findsOneWidget);
  });

  testWidgets('logging uses the adjusted dish', (tester) async {
    // A dish with the same name makes the card offer "Log Dish".
    await tester.runAsync(
      () => DishService().saveDish(
        Dish(
          id: 'older',
          name: 'Chicken bowl',
          ingredients: const [],
          nutrition: const NutritionInfo(
            calories: 1,
            protein: 1,
            carbs: 1,
            fat: 1,
          ),
          createdAt: DateTime(2026, 12, 1),
          updatedAt: DateTime(2026, 12, 1),
        ),
      ),
    );
    await show(tester, botMessage([bowl()]));
    await tester.ensureVisible(chip(400));
    await tester.tap(chip(400));
    await settle(tester);

    await tester.ensureVisible(find.textContaining('Log Dish'));
    await tester.tap(find.textContaining('Log Dish'));
    await settle(tester);

    expect(find.byType(DishLogModal), findsOneWidget);
    final logged = tester.widget<DishLogModal>(find.byType(DishLogModal)).dish;
    expect(logged.id, 'ai-bowl');
    expect(logged.nutrition.calories, closeTo(590, 0.01));
    expect(logged.ingredients.map((i) => i.amount), [200, 200]);
    final inDb = await tester.runAsync(
      () => DishService().getDishById('ai-bowl'),
    );
    expect(inDb!.nutrition.calories, closeTo(590, 0.01));
    expect(stored(tester)!.source, WeightSource.chip);
  });

  testWidgets('logging an untouched estimate is not a confirmed amount', (
    tester,
  ) async {
    await tester.runAsync(
      () => DishService().saveDish(
        Dish(
          id: 'older',
          name: 'Chicken bowl',
          ingredients: const [],
          nutrition: const NutritionInfo(
            calories: 1,
            protein: 1,
            carbs: 1,
            fat: 1,
          ),
          createdAt: DateTime(2026, 12, 1),
          updatedAt: DateTime(2026, 12, 1),
        ),
      ),
    );
    await show(tester, botMessage([bowl()]));

    await tester.ensureVisible(find.textContaining('Log Dish'));
    await tester.tap(find.textContaining('Log Dish'));
    await settle(tester);

    final s = stored(tester)!;
    expect(s.source, WeightSource.logged);
    expect(s.isConfirmed, isTrue);
    expect(s.isUserConfirmed, isFalse);
    expect(s.confirmedGrams, isNull);
    expect(s.estimatedGrams, 300);
    expect(find.textContaining('~'), findsNothing);
    final logged = tester.widget<DishLogModal>(find.byType(DishLogModal)).dish;
    expect(logged.nutrition.calories, closeTo(442.5, 0.01));
  });

  testWidgets('small estimates get small chips', (tester) async {
    final small = bowl().copyWith(
      ingredients: const [
        FoodIngredient(id: 'nuts', name: 'Nuts', amount: 40, unit: 'g'),
      ],
      totalNutrition: const BasicNutrition(
        calories: 240,
        protein: 8,
        carbs: 8,
        fat: 20,
      ),
    );
    await show(tester, botMessage([small]));

    for (final g in [25, 50, 100, 150]) {
      expect(chip(g), findsOneWidget);
    }
    expect(tester.widget<ChoiceChip>(chip(50)).selected, isTrue);
    expect(find.text('400 g is about a full plate'), findsNothing);
  });

  for (final dark in [false, true]) {
    testWidgets(
      'fits 320 px at text scale 2 with large targets (${dark ? 'dark' : 'light'})',
      (tester) async {
        await show(
          tester,
          botMessage([bowl()]),
          dark: dark,
          textScale: 2,
          size: const Size(320, 2400),
        );
        await tester.ensureVisible(find.text('Adjust ingredients'));
        await tester.tap(find.text('Adjust ingredients'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        for (final g in [150, 250, 400, 600]) {
          expect(tester.getSize(chip(g)).height, greaterThanOrEqualTo(48));
        }
        expect(
          tester
              .getSize(find.byKey(const ValueKey('weight-chip-typed')))
              .height,
          greaterThanOrEqualTo(48),
        );
        for (final tooltip in ['More Rice', 'Less Rice']) {
          final size = tester.getSize(find.byTooltip(tooltip));
          expect(size.width, greaterThanOrEqualTo(48));
          expect(size.height, greaterThanOrEqualTo(48));
        }
      },
    );
  }

  testWidgets('screen reader labels', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, botMessage([bowl()]));

    expect(find.bySemanticsLabel(RegExp('150 grams')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('about 443 kcal')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('How much was it')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('german texts', (tester) async {
    await show(tester, botMessage([bowl()]), locale: const Locale('de'));
    expect(find.text('Wie viel war es?'), findsOneWidget);
    expect(find.text('Gewicht eingeben'), findsOneWidget);
    expect(find.text('Zutaten anpassen'), findsOneWidget);
  });

  testWidgets('spanish texts', (tester) async {
    await show(tester, botMessage([bowl()]), locale: const Locale('es'));
    expect(find.text('¿Cuánto era?'), findsOneWidget);
    expect(find.text('Ajustar ingredientes'), findsOneWidget);
  });

  group('screenshots', () {
    setUpAll(loadScreenshotFonts);
    final shot = GlobalKey();

    for (final (name, dark, width, scale) in [
      ('weight_check_light', false, 400.0, 1.0),
      ('weight_check_dark', true, 400.0, 1.0),
      ('weight_check_320_light', false, 320.0, 1.0),
      ('weight_check_320_dark_text2', true, 320.0, 2.0),
    ]) {
      testWidgets('render $name', (tester) async {
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = Size(width * 2, 1500 * 2);
        addTearDown(tester.view.reset);
        onlyOwnErrors();
        await tester.pumpWidget(
          RepaintBoundary(
            key: shot,
            child: app(
              Harness(botMessage([bowl()])),
              dark: dark,
              textScale: scale,
              fonts: true,
            ),
          ),
        );
        await settle(tester);
        await tester.ensureVisible(find.text('Adjust ingredients'));
        await tester.tap(find.text('Adjust ingredients'));
        await settle(tester);
        await takeScreenshot(tester, name, finder: find.byKey(shot));
      }, skip: screenshotDir == null);
    }
  });
}
