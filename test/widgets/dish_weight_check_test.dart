import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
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

/// 150 g rice, 155 g chicken and one tablespoon of oil: 320 g, 583 kcal.
ProcessedDish oilBowl() {
  final at = DateTime(2026, 12, 23);
  const rice = BasicNutrition(calories: 130, protein: 2.7, carbs: 28, fat: 0.3);
  const chicken = BasicNutrition(
    calories: 165,
    protein: 31,
    carbs: 0,
    fat: 3.6,
  );
  const oil = BasicNutrition(calories: 884, protein: 0, carbs: 0, fat: 100);
  return ProcessedDish(
    id: 'ai-oil-bowl',
    name: 'Chicken bowl',
    ingredients: const [
      FoodIngredient(
        id: 'rice',
        name: 'Rice',
        amount: 150,
        unit: 'g',
        nutrition: rice,
      ),
      FoodIngredient(
        id: 'chicken',
        name: 'Chicken breast',
        amount: 155,
        unit: 'g',
        nutrition: chicken,
      ),
      FoodIngredient(
        id: 'oil',
        name: 'Olive oil',
        amount: 1,
        unit: 'tbsp',
        nutrition: oil,
      ),
    ],
    totalNutrition: rice * 1.5 + chicken * 1.55 + oil * 0.15,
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

final pixels = GlobalKey();

double contrast(Color a, Color b) {
  final hi = a.computeLuminance() > b.computeLuminance() ? a : b;
  final lo = identical(hi, a) ? b : a;
  return (hi.computeLuminance() + 0.05) / (lo.computeLuminance() + 0.05);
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
      RepaintBoundary(
        key: pixels,
        child: app(
          Harness(message),
          dark: dark,
          textScale: textScale,
          locale: locale,
        ),
      ),
    );
    await settle(tester);
  }

  Finder chip(int grams) => find.byKey(ValueKey('weight-chip-$grams'));
  final estimate = find.byKey(const ValueKey('weight-chip-estimate'));
  // The chips that look selected, by their text.
  List<String> selectedChips(WidgetTester t) => [
    for (final c in t.widgetList<ChoiceChip>(find.byType(ChoiceChip)))
      if (c.selected) (c.label as Text).data!,
  ];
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
    // The first chip is the estimate itself and is selected: the calories
    // are for 300 g, not for a nearby step.
    expect(
      find.descendant(of: estimate, matching: find.text('~300 g')),
      findsOneWidget,
    );
    for (final g in [150, 250, 400, 600]) {
      expect(
        find.descendant(of: chip(g), matching: find.text('$g g')),
        findsOneWidget,
      );
    }
    expect(selectedChips(tester), ['~300 g']);
    expect(find.text('Enter weight'), findsOneWidget);
    expect(find.text('400 g is about a full plate'), findsOneWidget);
    expect(find.text('~443 kcal'), findsOneWidget);
    // Nothing was stored yet: the estimate stays in force.
    expect(stored(tester), isNull);
  });

  testWidgets('a dish without a photo keeps the plain card', (tester) async {
    await show(tester, botMessage([bowl()], photo: false));

    expect(find.text('How much was it?'), findsNothing);
    expect(find.text('443 kcal'), findsOneWidget);
  });

  testWidgets('a dish without ingredients has no weight and keeps the card', (
    tester,
  ) async {
    await show(tester, botMessage([bowl().copyWith(ingredients: const [])]));

    expect(find.text('How much was it?'), findsNothing);
  });

  testWidgets('pieces count with 100 g each', (tester) async {
    final eggs = bowl().copyWith(
      ingredients: const [
        FoodIngredient(id: 'egg', name: 'Egg', amount: 2, unit: 'piece'),
      ],
    );
    await show(tester, botMessage([eggs]));

    expect(find.text('~200 g'), findsOneWidget);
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
    expect(selectedChips(tester), ['400 g']);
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
    expect(selectedChips(tester), isEmpty);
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
    // 310 g is no chip: none is selected, the total is shown instead.
    expect(selectedChips(tester), isEmpty);
    final s = stored(tester)!;
    expect(s.source, WeightSource.ingredient);
    expect(s.confirmedGrams, closeTo(310, 0.1));
    final field = find.widgetWithText(TextField, '160');
    expect(field, findsOneWidget);
    expect(find.widgetWithText(TextField, '150'), findsOneWidget);

    await tester.tap(find.byTooltip('Less Chicken breast'));
    await settle(tester);
    expect(find.text('300 g in total'), findsOneWidget);
    // Back on the estimate: its chip is selected again.
    expect(selectedChips(tester), ['~300 g']);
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
    expect(find.textContaining(RegExp(r'~\d+ kcal')), findsOneWidget);

    await tester.ensureVisible(chip(250));
    await tester.tap(chip(250));
    await settle(tester);

    expect(find.textContaining(RegExp(r'~\d+ kcal')), findsNothing);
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
    expect(find.textContaining(RegExp(r'~\d+ kcal')), findsNothing);
    expect(selectedChips(tester), ['600 g']);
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
    expect(find.textContaining(RegExp(r'~\d+ kcal')), findsNothing);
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
    expect(selectedChips(tester), ['~40 g']);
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

  Future<void> closeLogSheet(WidgetTester tester) async {
    Navigator.of(tester.element(find.byType(DishLogModal))).pop();
    await settle(tester);
  }

  DishLogModal loggedSheet(WidgetTester tester) =>
      tester.widget<DishLogModal>(find.byType(DishLogModal));

  Future<void> seedSameName(WidgetTester tester) =>
      tester.runAsync(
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
          )
          as Future<void>;

  /// What saving on the dish screen does to the saved dish.
  Future<void> editOnDishScreen(WidgetTester tester, String name) async {
    await tester.runAsync(() async {
      final saved = (await DishService().getDishById('ai-bowl'))!;
      await DishService().saveDish(
        saved.copyWith(name: name, updatedAt: DateTime.now()),
      );
    });
  }

  testWidgets('a spoon of oil counts with its grams and shows in tbsp', (
    tester,
  ) async {
    await show(tester, botMessage([oilBowl()]));

    expect(find.text('How much was it?'), findsOneWidget);
    expect(find.text('~320 g'), findsOneWidget);
    expect(selectedChips(tester), ['~320 g']);
    expect(find.text('~583 kcal'), findsOneWidget);

    await tester.ensureVisible(find.text('Adjust ingredients'));
    await tester.tap(find.text('Adjust ingredients'));
    await tester.pumpAndSettle();
    expect(find.text('320 g in total'), findsOneWidget);
    expect(find.text('tbsp'), findsOneWidget);
    expect(find.widgetWithText(TextField, '1'), findsOneWidget);

    final more = find.byTooltip('More Olive oil');
    await tester.ensureVisible(more);
    await tester.tap(more);
    await settle(tester);

    // Half a tablespoon more oil is 7.5 g and 66 kcal.
    expect(find.widgetWithText(TextField, '1.5'), findsOneWidget);
    expect(find.text('328 g in total'), findsOneWidget);
    expect(find.text('650 kcal'), findsOneWidget);
    expect(selectedChips(tester), isEmpty);
  });

  testWidgets('the estimate chip goes back and counts as confirmed', (
    tester,
  ) async {
    await show(tester, botMessage([bowl()]));
    await tester.ensureVisible(chip(400));
    await tester.tap(chip(400));
    await settle(tester);
    expect(find.text('590 kcal'), findsOneWidget);

    await tester.ensureVisible(estimate);
    await tester.tap(estimate);
    await settle(tester);

    expect(find.text('443 kcal'), findsOneWidget);
    expect(find.textContaining('~443'), findsNothing);
    expect(selectedChips(tester), ['~300 g']);
    final s = stored(tester)!;
    expect(s.source, WeightSource.chip);
    expect(s.confirmedGrams, closeTo(300, 0.01));
  });

  testWidgets('the estimate chip comes last above 600 g', (tester) async {
    final big = scaleDishToWeight(bowl(), 800)!;
    await show(tester, botMessage([big]));

    expect(find.text('~800 g'), findsOneWidget);
    for (final g in [150, 250, 400, 600]) {
      expect(chip(g), findsOneWidget);
    }
    expect(selectedChips(tester), ['~800 g']);
  });

  testWidgets('steps within 15 % of the estimate are left out', (tester) async {
    await show(tester, botMessage([scaleDishToWeight(bowl(), 280)!]));

    expect(find.text('~280 g'), findsOneWidget);
    expect(chip(250), findsNothing);
    expect(chip(150), findsOneWidget);
    expect(chip(400), findsOneWidget);
  });

  testWidgets('the chips are in order of size, estimate included', (
    tester,
  ) async {
    await show(tester, botMessage([bowl()]));

    final labels =
        tester
            .widgetList<ChoiceChip>(find.byType(ChoiceChip))
            .map((c) => (c.label as Text).data)
            .toList();
    expect(labels, ['150 g', '250 g', '~300 g', '400 g', '600 g']);
  });

  testWidgets('a total keeps the share of an ingredient changed before', (
    tester,
  ) async {
    await show(tester, botMessage([bowl()]));
    await tester.ensureVisible(find.text('Adjust ingredients'));
    await tester.tap(find.text('Adjust ingredients'));
    await tester.pumpAndSettle();
    final rice = find.widgetWithText(TextField, '150').first;
    await tester.ensureVisible(rice);
    await tester.enterText(rice, '50');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(find.text('200 g in total'), findsOneWidget);

    List<double> amounts() =>
        ProcessedDish.fromJson(
          (harness(tester).message.metadata!['dishesProcessed']
                  as Map)['validatedDishes'][0]
              as Map<String, dynamic>,
        ).ingredients.map((i) => i.amount).toList();

    await tester.ensureVisible(chip(400));
    await tester.tap(chip(400));
    await settle(tester);
    expect(amounts(), [100, 300]);

    // The estimate chip is the way back to the untouched dish.
    await tester.ensureVisible(estimate);
    await tester.tap(estimate);
    await settle(tester);
    expect(amounts(), [150, 150]);
  });

  testWidgets('chips work again after every ingredient was set to 0 g', (
    tester,
  ) async {
    await show(tester, botMessage([bowl()]));
    await tester.ensureVisible(find.text('Adjust ingredients'));
    await tester.tap(find.text('Adjust ingredients'));
    await tester.pumpAndSettle();

    for (var i = 0; i < 2; i++) {
      final field = find.widgetWithText(TextField, '150').first;
      await tester.ensureVisible(field);
      await tester.enterText(field, '0');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
    }
    expect(find.text('0 g in total'), findsOneWidget);
    expect(find.text('0 kcal'), findsOneWidget);

    await tester.ensureVisible(chip(250));
    await tester.tap(chip(250));
    await settle(tester);

    expect(find.text('250 g in total'), findsOneWidget);
    expect(find.text('369 kcal'), findsOneWidget);
    expect(selectedChips(tester), ['250 g']);
    final dish = ProcessedDish.fromJson(
      (harness(tester).message.metadata!['dishesProcessed']
              as Map)['validatedDishes'][0]
          as Map<String, dynamic>,
    );
    expect(dish.ingredients.map((i) => i.amount), [125, 125]);
  });

  testWidgets('an older stored check without the original still works', (
    tester,
  ) async {
    await show(
      tester,
      botMessage(
        [scaleDishToWeight(bowl(), 400)!],
        weightCheck: {
          '0': {'estimatedGrams': 300, 'confirmedGrams': 400, 'source': 'chip'},
        },
      ),
    );
    expect(selectedChips(tester), ['400 g']);

    await tester.ensureVisible(chip(150));
    await tester.tap(chip(150));
    await settle(tester);
    expect(find.text('221 kcal'), findsOneWidget);
    expect(selectedChips(tester), ['150 g']);
  });

  group('edits are never lost', () {
    testWidgets('a rename on the dish screen survives Log', (tester) async {
      await seedSameName(tester);
      await show(tester, botMessage([bowl()]));
      await tester.ensureVisible(chip(400));
      await tester.tap(chip(400));
      await settle(tester);
      await tester.ensureVisible(find.textContaining('Log Dish'));
      await tester.tap(find.textContaining('Log Dish'));
      await settle(tester);
      expect(loggedSheet(tester).dish.nutrition.calories, closeTo(590, 0.01));
      await closeLogSheet(tester);

      await editOnDishScreen(tester, 'My own bowl');
      await tester.tap(find.textContaining('Log Dish'));
      await settle(tester);

      expect(loggedSheet(tester).dish.name, 'My own bowl');
      final saved = await tester.runAsync(
        () => DishService().getDishById('ai-bowl'),
      );
      expect(saved!.name, 'My own bowl');
      expect(saved.nutrition.calories, closeTo(590, 0.01));
    });

    testWidgets('a weight set after cancelling the log sheet takes effect', (
      tester,
    ) async {
      await seedSameName(tester);
      await show(tester, botMessage([bowl()]));
      await tester.ensureVisible(find.textContaining('Log Dish'));
      await tester.tap(find.textContaining('Log Dish'));
      await settle(tester);
      expect(loggedSheet(tester).dish.nutrition.calories, closeTo(442.5, 0.01));
      await closeLogSheet(tester);

      await tester.ensureVisible(chip(600));
      await tester.tap(chip(600));
      await settle(tester);
      await tester.tap(find.textContaining('Log Dish'));
      await settle(tester);

      expect(loggedSheet(tester).dish.nutrition.calories, closeTo(885, 0.01));
      final saved = await tester.runAsync(
        () => DishService().getDishById('ai-bowl'),
      );
      expect(saved!.nutrition.calories, closeTo(885, 0.01));
    });

    testWidgets('the card never changes a saved dish it did not write', (
      tester,
    ) async {
      final at = bowl().updatedAt;
      await tester.runAsync(
        () => DishService().saveDish(
          Dish(
            id: 'ai-bowl',
            name: 'Chicken bowl',
            ingredients: const [],
            nutrition: const NutritionInfo(
              calories: 111,
              protein: 1,
              carbs: 1,
              fat: 1,
            ),
            createdAt: at,
            updatedAt: at,
          ),
        ),
      );
      await show(tester, botMessage([bowl()]));
      expect(find.text('How much was it?'), findsNothing);

      await tester.ensureVisible(find.textContaining('Log Dish'));
      await tester.tap(find.textContaining('Log Dish'));
      await settle(tester);

      expect(loggedSheet(tester).dish.nutrition.calories, 111);
      final saved = await tester.runAsync(
        () => DishService().getDishById('ai-bowl'),
      );
      expect(saved!.nutrition.calories, 111);
    });

    testWidgets('after an edit on the dish screen the check is gone', (
      tester,
    ) async {
      await seedSameName(tester);
      await show(tester, botMessage([bowl()]));
      await tester.ensureVisible(chip(400));
      await tester.tap(chip(400));
      await settle(tester);
      await tester.tap(find.textContaining('Log Dish'));
      await settle(tester);
      await closeLogSheet(tester);
      expect(find.text('How much was it?'), findsOneWidget);

      await editOnDishScreen(tester, 'My own bowl');
      final message = harness(tester).message;
      await tester.pumpWidget(const SizedBox());
      await show(tester, message);

      expect(find.text('How much was it?'), findsNothing);
    });
  });

  group('text contrast on the card', () {
    for (final (dark, oil) in [
      (false, false),
      (true, false),
      (false, true),
      (true, true),
    ]) {
      testWidgets('hint and chips reach 4.5:1 (${dark ? 'dark' : 'light'}, '
          '${oil ? 'balanced blue' : 'high protein green'} card)', (
        tester,
      ) async {
        await show(tester, botMessage([oil ? oilBowl() : bowl()]), dark: dark);
        final boundary =
            pixels.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final bytes =
            (await tester.runAsync(() async {
              final image = await boundary.toImage();
              final data = await image.toByteData(
                format: ui.ImageByteFormat.rawRgba,
              );
              return (image.width, data!);
            }))!;
        Color pixel(Offset at) {
          final i = ((at.dy.round()) * bytes.$1 + at.dx.round()) * 4;
          final d = bytes.$2;
          return Color.fromARGB(
            255,
            d.getUint8(i),
            d.getUint8(i + 1),
            d.getUint8(i + 2),
          );
        }

        Color textColor(Finder f) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(of: f, matching: find.byType(RichText)).first,
          );
          return paragraph.text.style!.color!;
        }

        void check(String what, Finder text) {
          final rect = tester.getRect(text);
          final background = pixel(Offset(rect.left - 4, rect.center.dy));
          final color = Color.alphaBlend(textColor(text), background);
          expect(
            contrast(color, background),
            greaterThanOrEqualTo(4.5),
            reason: what,
          );
        }

        for (final g in [150, 250]) {
          await tester.ensureVisible(chip(g));
        }
        await tester.pump();
        check('hint', find.text('400 g is about a full plate'));
        check('unselected chip', find.text('150 g'));
        check('selected chip', find.text(oil ? '~320 g' : '~300 g'));
        check('unselected chip 600', find.text('600 g'));
        check('enter weight', find.text('Enter weight'));
        check('total', find.text(oil ? '320 g in total' : '300 g in total'));
      });
    }
  });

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

    for (final (name, dark, width, scale, oil) in [
      ('weight_check_light', false, 400.0, 1.0, false),
      ('weight_check_dark', true, 400.0, 1.0, false),
      ('weight_check_320_light', false, 320.0, 1.0, false),
      ('weight_check_320_dark_text2', true, 320.0, 2.0, false),
      ('weight_check_oil_light', false, 400.0, 1.0, true),
      ('weight_check_oil_320_dark', true, 320.0, 1.0, true),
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
              Harness(botMessage([oil ? oilBowl() : bowl()])),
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
