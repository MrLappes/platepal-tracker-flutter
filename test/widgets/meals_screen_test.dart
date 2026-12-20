import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/models/dish.dart';
import 'package:platepal_tracker/screens/meals_screen.dart';
import 'package:platepal_tracker/services/storage/dish_service.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

class _StubDishService extends DishService {
  _StubDishService(this.dishes);

  final List<Dish> dishes;
  int loadCount = 0;

  @override
  Future<List<Dish>> getAllDishes() async {
    loadCount++;
    return dishes;
  }
}

class _FailingDishService extends DishService {
  @override
  Future<List<Dish>> getAllDishes() async =>
      throw StateError('Private dish data');
}

void main() {
  testWidgets('meals load once and do not reload on locale changes', (
    tester,
  ) async {
    final service = _StubDishService([]);
    Widget screen(Locale locale) => MaterialApp(
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MealsScreen(dishService: service),
    );

    await tester.pumpWidget(screen(const Locale('en')));
    await tester.pumpAndSettle();
    expect(service.loadCount, 1);

    await tester.pumpWidget(screen(const Locale('es')));
    await tester.pumpAndSettle();
    expect(service.loadCount, 1);
  });

  testWidgets('meal load failure shows localized guidance, not exception', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MealsScreen(dishService: _FailingDishService()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No se pudieron cargar tus platos. Inténtalo de nuevo.'),
      findsOneWidget,
    );
    expect(find.textContaining('Private dish data'), findsNothing);
  });

  testWidgets('meals page has one primary create action and pullable content', (
    tester,
  ) async {
    final service = _StubDishService([]);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MealsScreen(dishService: service),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No dishes yet'), findsOneWidget);
    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    // The only app bar action is the link to the weekly plan; creating
    // stays the single primary action in the body.
    expect(appBar.actions, hasLength(1));
    expect(find.byTooltip('Weekly meal plan'), findsOneWidget);
    expect(find.byIcon(AppIcons.refresh), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.text('Create Dish'), findsWidgets);

    final scrollViews = tester.widgetList<CustomScrollView>(
      find.byType(CustomScrollView),
    );
    expect(scrollViews, isNotEmpty);
    expect(
      scrollViews.every(
        (scrollView) => scrollView.physics is AlwaysScrollableScrollPhysics,
      ),
      isTrue,
    );

    final previousLoads = service.loadCount;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(service.loadCount, greaterThan(previousLoads));
  });

  testWidgets('first-run empty state offers scan and search too', (
    tester,
  ) async {
    for (final (locale, labels) in [
      (const Locale('en'), ['Create Dish', 'Scan barcode', 'Search food']),
      (
        const Locale('de'),
        ['Barcode scannen', 'Lebensmittel suchen'],
      ),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MealsScreen(dishService: _StubDishService([])),
        ),
      );
      await tester.pumpAndSettle();

      for (final label in labels) {
        expect(find.text(label), findsWidgets);
      }
      expect(find.byIcon(AppIcons.barcodeScan), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('short dish list stays refreshable and labels are localized', (
    tester,
  ) async {
    final now = DateTime.now();
    final service = _StubDishService([
      Dish(
        id: 'dish-1',
        name: 'Sopa',
        ingredients: const [],
        nutrition: const NutritionInfo(
          calories: 100,
          protein: 5,
          carbs: 8,
          fat: 2,
        ),
        createdAt: now,
        updatedAt: now,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MealsScreen(dishService: service),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SOPA'), findsOneWidget);
    expect(find.text('OTROS'), findsOneWidget);
    expect(find.text('Proteína'), findsOneWidget);

    final previousLoads = service.loadCount;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(service.loadCount, greaterThan(previousLoads));
  });

  testWidgets('dish card shows kcal for an English US locale', (tester) async {
    final now = DateTime.now();
    final service = _StubDishService([
      Dish(
        id: 'dish-1',
        name: 'Soup',
        ingredients: const [],
        nutrition: const NutritionInfo(
          calories: 100,
          protein: 5,
          carbs: 8,
          fat: 2,
        ),
        createdAt: now,
        updatedAt: now,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en', 'US'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MealsScreen(dishService: service),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SOUP'), findsOneWidget);
    expect(find.text('100'), findsOneWidget);
    expect(find.text('kcal'), findsOneWidget);
    expect(find.text('Cal'), findsNothing);
  });

  testWidgets('dish list offers log food first and a favorite star', (
    tester,
  ) async {
    final now = DateTime.now();
    final service = _FavoriteRecordingDishService([
      Dish(
        id: 'dish-1',
        name: 'Soup',
        ingredients: const [],
        nutrition: const NutritionInfo(
          calories: 100,
          protein: 5,
          carbs: 8,
          fat: 2,
        ),
        createdAt: now,
        updatedAt: now,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MealsScreen(dishService: service),
      ),
    );
    await tester.pumpAndSettle();

    final logFood = find.widgetWithText(FloatingActionButton, 'Log food');
    final createDish = find.byTooltip('Create Dish');
    expect(logFood, findsOneWidget);
    expect(createDish, findsOneWidget);
    expect(
      tester.getTopLeft(createDish).dy,
      lessThan(tester.getTopLeft(logFood).dy),
    );

    await tester.tap(find.byTooltip('Add to Favorites'));
    await tester.pumpAndSettle();
    expect(service.favorites, {'dish-1': true});
  });

  testWidgets('the list leaves room below the last card for both FABs', (
    tester,
  ) async {
    final now = DateTime.now();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MealsScreen(
          dishService: _StubDishService([
            Dish(
              id: 'dish-1',
              name: 'Soup',
              ingredients: const [],
              nutrition: const NutritionInfo(
                calories: 100,
                protein: 5,
                carbs: 8,
                fat: 2,
              ),
              createdAt: now,
              updatedAt: now,
            ),
          ]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fabTop = find
        .byType(FloatingActionButton)
        .evaluate()
        .map((element) => tester.getRect(find.byWidget(element.widget)).top)
        .reduce((a, b) => a < b ? a : b);
    final listBottom = tester.getRect(find.byType(CustomScrollView)).bottom;
    final padding = tester.widget<SliverPadding>(
      find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(SliverPadding),
      ),
    );
    expect(
      (padding.padding as EdgeInsets).bottom,
      greaterThanOrEqualTo(listBottom - fabTop),
    );
  });
}

class _FavoriteRecordingDishService extends _StubDishService {
  _FavoriteRecordingDishService(super.dishes);

  final Map<String, bool> favorites = {};

  @override
  Future<void> setFavorite(String dishId, bool isFavorite) async {
    favorites[dishId] = isFavorite;
  }
}
