import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/models/dish.dart';
import 'package:platepal_tracker/models/meal_plan.dart';
import 'package:platepal_tracker/models/user_profile.dart';
import 'package:platepal_tracker/screens/meal_plan_screen.dart';
import 'package:platepal_tracker/services/health_service.dart';
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:platepal_tracker/services/storage/dish_service.dart';
import 'package:platepal_tracker/services/storage/meal_plan_service.dart';
import 'package:platepal_tracker/themes/app_icons.dart';
import 'package:platepal_tracker/themes/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/screenshots.dart';

class _OfflineHealth implements HealthService {
  @override
  bool get isConnected => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _targets = FitnessGoals(
  goal: 'maintain_weight',
  targetWeight: 70,
  targetCalories: 2000,
  targetProtein: 120,
  targetCarbs: 220,
  targetFat: 70,
  targetFiber: 28,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late DishService dishes;
  late MealPlanService plans;
  // Wednesday 16 Dec 2026; the en locale starts weeks on Sunday the 13th.
  final now = DateTime(2026, 12, 16, 10);
  final shot = GlobalKey();

  setUpAll(loadScreenshotFonts);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
    dishes = DishService(healthService: _OfflineHealth());
    plans = MealPlanService(dishService: dishes);
  });

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    String locale = 'en',
  }) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(400 * 2, 1400 * 2);
    addTearDown(tester.view.reset);
    final theme = dark ? AppThemes.dark : AppThemes.light;
    await tester.pumpWidget(
      RepaintBoundary(
        key: shot,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: screenshotTheme(theme.materialTheme),
          locale: Locale(locale),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MealPlanScreen(
            mealPlanService: plans,
            dishService: dishes,
            loadTargets: () async => _targets,
            now: () => now,
          ),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    // sqflite ffi answers outside the fake clock.
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> seed() async {
    final oats = await dishes.saveDish(
      Dish(
        id: 'oats',
        name: 'Overnight oats',
        ingredients: const [],
        nutrition: const NutritionInfo(
          calories: 420,
          protein: 18,
          carbs: 60,
          fat: 12,
        ),
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
    );
    final sunday = DateTime(2026, 12, 13);
    final monday = DateTime(2026, 12, 14);
    await plans.addDish(dish: oats, date: monday, mealType: 'breakfast');
    await plans.addFreeText(
      name: 'Lentil soup',
      date: monday,
      mealType: 'lunch',
      nutritionPerServing: const NutritionInfo(
        calories: 520,
        protein: 26,
        carbs: 70,
        fat: 12,
      ),
      source: MealPlanSource.ai,
    );
    await plans.addFreeText(
      name: 'Leftovers',
      date: monday,
      mealType: 'dinner',
    );
    await plans.addFreeText(
      name: 'Pizza night',
      date: sunday,
      mealType: 'dinner',
      servings: 2,
      nutritionPerServing: const NutritionInfo(
        calories: 700,
        protein: 28,
        carbs: 80,
        fat: 28,
      ),
    );
  }

  testWidgets('empty week shows the mascot and every day', (tester) async {
    await tester.runAsync(() async {});
    await pump(tester);
    expect(find.text('Nothing planned yet.'), findsOneWidget);
    expect(find.text('Nothing planned.'), findsNWidgets(7));
    expect(find.text('Dec 13 – Dec 19, 2026'), findsOneWidget);
    await takeScreenshot(
      tester,
      'meal_plan_empty_light',
      finder: find.byKey(shot),
    );
  });

  testWidgets('describes planned totals next to the target', (tester) async {
    await tester.runAsync(seed);
    await pump(tester, dark: true);

    expect(find.text('Overnight oats'), findsOneWidget);
    expect(find.text('Lentil soup'), findsOneWidget);
    expect(find.text('AI SUGGESTION'), findsOneWidget);
    // Monday: 420 + 520, dinner has no values.
    expect(
      find.text('Planned: 940 kcal · P 44 g · C 130 g · F 24 g'),
      findsOneWidget,
    );
    expect(
      find.text('1060 kcal under your target of 2000 kcal'),
      findsOneWidget,
    );
    expect(find.text('1 item has no nutrition values.'), findsOneWidget);
    // Sunday: 2 x 700.
    expect(
      find.text('600 kcal under your target of 2000 kcal'),
      findsOneWidget,
    );
    await takeScreenshot(
      tester,
      'meal_plan_week_dark',
      finder: find.byKey(shot),
    );
  });

  testWidgets('log this writes a diary entry and marks the item', (
    tester,
  ) async {
    await tester.runAsync(seed);
    await pump(tester);

    await tester.tap(find.byTooltip('Options for Lentil soup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log this'));
    await settle(tester);

    expect(find.text('Logged for Monday.'), findsOneWidget);
    expect(find.text('LOGGED'), findsOneWidget);
    final logs = await tester.runAsync(
      () => dishes.getDishLogsForDate(DateTime(2026, 12, 14)),
    );
    expect(logs!.single.dishName, 'Lentil soup');
    expect(logs.single.loggedAt, DateTime(2026, 12, 14, 12, 30));
  });

  testWidgets('a free-text item without values asks for them', (tester) async {
    await tester.runAsync(seed);
    await pump(tester);

    await tester.tap(find.byTooltip('Options for Leftovers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log this'));
    await tester.pumpAndSettle();
    expect(find.text('Add values to log it'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, '450');
    await tester.tap(find.widgetWithText(FilledButton, 'Log this'));
    await settle(tester);

    final logs = await tester.runAsync(
      () => dishes.getDishLogsForDate(DateTime(2026, 12, 14)),
    );
    expect(logs!.single.calories, 450);
  });

  testWidgets('adds a free-text entry from the add sheet', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Add to Tuesday'));
    await settle(tester);
    await tester.tap(find.text('Free text'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'What do you plan to eat?'),
      'Pasta salad',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Energy (kcal)'),
      '600',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await settle(tester);

    expect(find.text('Pasta salad'), findsOneWidget);
    final items = await tester.runAsync(() => plans.allItems());
    expect(items!.single.date, DateTime(2026, 12, 15));
    expect(items.single.nutritionPerServing?.calories, 600);
  });

  testWidgets('copy last week and clear week', (tester) async {
    await tester.runAsync(() async {
      await plans.addFreeText(
        name: 'Last week soup',
        date: DateTime(2026, 12, 8),
        mealType: 'lunch',
      );
    });
    await pump(tester);

    await tester.tap(find.byTooltip('Show menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy last week'));
    await settle(tester);
    expect(find.text('Copied 1 item from last week.'), findsOneWidget);
    expect(find.text('Last week soup'), findsOneWidget);

    await tester.tap(find.byTooltip('Show menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear week'));
    await tester.pumpAndSettle();
    expect(find.text('Clear this week?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Clear'));
    await settle(tester);
    expect(find.text('Last week soup'), findsNothing);
    final remaining = await tester.runAsync(() => plans.allItems());
    expect(remaining!.single.date, DateTime(2026, 12, 8));
  });

  testWidgets('German week starts on Monday', (tester) async {
    await tester.runAsync(seed);
    await pump(tester, locale: 'de');
    expect(find.text('14. Dez. – 20. Dez. 2026'), findsOneWidget);
    await takeScreenshot(
      tester,
      'meal_plan_week_de_light',
      finder: find.byKey(shot),
    );
  });
}
