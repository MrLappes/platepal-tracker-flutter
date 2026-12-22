import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/components/dishes/dish_form/ingredient_form_modal.dart';
import 'package:platepal_tracker/components/dishes/dish_form/smart_nutrition_card.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/models/dish.dart';
import 'package:platepal_tracker/screens/dish_create_screen.dart';
import 'package:platepal_tracker/services/data/dish_import_draft.dart';
import 'package:platepal_tracker/services/storage/dish_service.dart';

class RecordingDishService extends DishService {
  int saves = 0;

  @override
  Future<Dish> saveDish(Dish dish) async {
    saves++;
    return dish;
  }
}

Ingredient ingredient(
  String name, {
  double amount = 0,
  String unit = 'g',
  double? kcalPer100,
}) => Ingredient(
  id: name,
  name: name,
  amount: amount,
  unit: unit,
  nutrition:
      kcalPer100 == null
          ? null
          : NutritionInfo(calories: kcalPer100, protein: 10, carbs: 20, fat: 1),
);

DishImportDraft draft({
  required List<Ingredient> ingredients,
  NutritionInfo? nutrition,
  String? description,
  String? attribution,
  double? servings,
}) => DishImportDraft(
  name: 'Linsensuppe',
  description: description,
  ingredients: ingredients,
  servings: servings,
  nutrition: nutrition,
  source: 'post:abc',
  attribution: attribution,
);

final lentils160g = ingredient('Rote Linsen', amount: 160, kcalPer100: 353);
final rice150g = ingredient('Reis', amount: 150, kcalPer100: 350);
final coconutMilkNoValues = ingredient('Kokosmilch', amount: 200);

late AppLocalizations l10n;
late RecordingDishService service;

Future<void> pumpEditor(
  WidgetTester tester,
  DishImportDraft value, {
  bool viaRoute = false,
}) async {
  tester.view.physicalSize = const Size(900, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  service = RecordingDishService();
  final editor = DishCreateScreenAdvanced(
    importedDraft: value,
    dishService: service,
  );
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home:
          viaRoute
              ? Builder(
                builder:
                    (context) => TextButton(
                      onPressed:
                          () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => editor),
                          ),
                      child: const Text('open'),
                    ),
              )
              : editor,
    ),
  );
  if (viaRoute) {
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }
  await tester.pump();
  l10n = AppLocalizations.of(tester.element(find.byType(Scaffold).first));
}

double totalCalories(WidgetTester tester) {
  final field =
      find
          .descendant(
            of: find.byType(SmartNutritionCard),
            matching: find.byType(TextField),
          )
          .first;
  return double.tryParse(tester.widget<TextField>(field).controller!.text) ?? 0;
}

Finder amountField(int index) =>
    find.byKey(ValueKey('ingredient-amount-$index'));

Future<void> enterAmount(WidgetTester tester, int index, String text) async {
  await tester.ensureVisible(amountField(index));
  await tester.enterText(amountField(index), text);
  await tester.pump();
}

String amountText(WidgetTester tester, int index) =>
    tester.widget<TextField>(amountField(index)).controller!.text;

int incompleteRows(WidgetTester tester) =>
    find.text(l10n.screensDishCreateIngredientNeedsDetails).evaluate().length;

String nutritionText(WidgetTester tester, int index) {
  final fields = find.descendant(
    of: find.byType(SmartNutritionCard),
    matching: find.byType(TextField),
  );
  return tester.widget<TextField>(fields.at(index)).controller!.text;
}

Future<void> setServings(WidgetTester tester, String text) async {
  await tester.enterText(
    find.byKey(const ValueKey('dish-create-servings')),
    text,
  );
  await tester.pump();
}

void main() {
  testWidgets(
    'every ingredient is a row with its amount and totals are the sum',
    (tester) async {
      await pumpEditor(tester, draft(ingredients: [lentils160g, rice150g]));
      expect(find.text('Rote Linsen'), findsOneWidget);
      expect(find.text('Reis'), findsOneWidget);
      expect(amountText(tester, 0), '160');
      expect(amountText(tester, 1), '150');
      expect(totalCalories(tester), closeTo(565 + 525, 1));
    },
  );

  testWidgets('changing an amount recalculates at once', (tester) async {
    await pumpEditor(tester, draft(ingredients: [lentils160g, rice150g]));
    await enterAmount(tester, 0, '80');
    expect(totalCalories(tester), closeTo(565 + 525 - 282, 1));
  });

  testWidgets('deleting a row removes its share', (tester) async {
    await pumpEditor(tester, draft(ingredients: [lentils160g, rice150g]));
    await tester.ensureVisible(find.text('Rote Linsen'));
    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.componentsDishesDishCardDelete).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.componentsDishesDishCardDelete).last);
    await tester.pumpAndSettle();
    expect(find.text('Rote Linsen'), findsNothing);
    expect(totalCalories(tester), closeTo(525, 1));
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets(
    'servings scale amounts when ticked and only the yield when not',
    (tester) async {
      await pumpEditor(tester, draft(ingredients: [lentils160g], servings: 2));
      expect(find.text(l10n.dishFormScaleAmounts), findsOneWidget);
      await setServings(tester, '4');
      expect(amountText(tester, 0), '320');

      await tester.ensureVisible(find.byType(Checkbox));
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await setServings(tester, '8');
      expect(amountText(tester, 0), '320');
    },
  );

  testWidgets(
    'a known total is kept until the user edits, then the warning shows',
    (tester) async {
      const total1130 = NutritionInfo(
        calories: 1130,
        protein: 40,
        carbs: 100,
        fat: 30,
      );
      await pumpEditor(
        tester,
        draft(
          ingredients: [lentils160g, coconutMilkNoValues],
          nutrition: total1130,
        ),
      );
      expect(totalCalories(tester), 1130);
      expect(find.text(l10n.dishFormSomeValuesMissing), findsNothing);
      expect(find.text(l10n.dishFormValuesNotChecked), findsOneWidget);
      await enterAmount(tester, 0, '100');
      expect(find.text(l10n.dishFormSomeValuesMissing), findsOneWidget);
      expect(find.text(l10n.dishFormValuesNotChecked), findsNothing);
      expect(totalCalories(tester), closeTo(353, 1));
      await tester.pump(const Duration(seconds: 5));
    },
  );

  testWidgets(
    'import with unknown unit and missing values keeps finite totals',
    (tester) async {
      await pumpEditor(
        tester,
        draft(
          ingredients: [
            ingredient('Salz', amount: 1, unit: 'Prise'),
            ingredient('Brot', amount: 0, unit: 'g'),
          ],
        ),
      );
      expect(totalCalories(tester).isFinite, isTrue);
      expect(incompleteRows(tester), 2);
    },
  );

  testWidgets('nothing is saved until Save, and leaving asks to discard', (
    tester,
  ) async {
    await pumpEditor(tester, draft(ingredients: [lentils160g]), viaRoute: true);
    expect(service.saves, 0);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      find.text(l10n.screensSettingsMacroCustomizationDiscardChanges),
      findsOneWidget,
    );
    expect(service.saves, 0);
    await tester.tap(
      find.text(l10n.screensSettingsMacroCustomizationDiscardChanges),
    );
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
    expect(service.saves, 0);
  });

  testWidgets(
    'the attribution line is the last line of the description and can be deleted',
    (tester) async {
      await pumpEditor(
        tester,
        draft(
          ingredients: [lentils160g],
          description: 'Wärmt.',
          attribution: 'From @mike on plate-pal.de/recipes',
        ),
      );
      final field = find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            (w.controller?.text.contains('plate-pal.de') ?? false),
      );
      expect(
        tester.widget<TextField>(field).controller!.text,
        'Wärmt.\nFrom @mike on plate-pal.de/recipes',
      );
      await tester.enterText(field, 'Wärmt.');
      await tester.pump();
      expect(find.textContaining('plate-pal.de'), findsNothing);
    },
  );

  group('totals and scaling', () {
    final namesOnly = draft(
      ingredients: [ingredient('Reis'), ingredient('Salz')],
      servings: 2,
    );

    testWidgets('names-only drafts start with empty totals', (tester) async {
      await pumpEditor(tester, namesOnly);
      expect(nutritionText(tester, 0), isEmpty);
    });

    testWidgets('typed totals survive amount and servings edits', (
      tester,
    ) async {
      await pumpEditor(tester, namesOnly);
      final calories =
          find
              .descendant(
                of: find.byType(SmartNutritionCard),
                matching: find.byType(TextField),
              )
              .first;
      await tester.enterText(calories, '800');
      await enterAmount(tester, 0, '150');
      expect(nutritionText(tester, 0), '800');
      await setServings(tester, '4');
      expect(nutritionText(tester, 0), '800');
      expect(amountText(tester, 0), '300');
    });

    testWidgets('repeated servings edits scale from the author values', (
      tester,
    ) async {
      const stated = NutritionInfo(
        calories: 1130,
        protein: 40,
        carbs: 100,
        fat: 0.4,
      );
      await pumpEditor(
        tester,
        draft(
          ingredients: [lentils160g, coconutMilkNoValues],
          nutrition: stated,
          servings: 4,
        ),
      );
      await setServings(tester, '3');
      await setServings(tester, '12');
      expect(nutritionText(tester, 4), '1.2');
      expect(totalCalories(tester), closeTo(3390, 0.1));
      expect(amountText(tester, 0), '480');
      await setServings(tester, '4');
      expect(nutritionText(tester, 4), '0.4');
      expect(amountText(tester, 0), '160');
      await setServings(tester, '12');
      expect(find.text(l10n.dishFormValuesScaledNotChecked), findsOneWidget);
      expect(find.text(l10n.dishFormValuesNotChecked), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('a total typed over the author totals is not scaled away', (
      tester,
    ) async {
      const stated = NutritionInfo(
        calories: 1130,
        protein: 40,
        carbs: 100,
        fat: 0.4,
      );
      await pumpEditor(
        tester,
        draft(
          ingredients: [lentils160g, coconutMilkNoValues],
          nutrition: stated,
          servings: 4,
        ),
      );
      final calories =
          find
              .descendant(
                of: find.byType(SmartNutritionCard),
                matching: find.byType(TextField),
              )
              .first;
      await tester.enterText(calories, '800');
      await tester.pump();
      await setServings(tester, '8');
      expect(nutritionText(tester, 0), '800');
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('no scaling without servings in the draft', (tester) async {
      await pumpEditor(tester, draft(ingredients: [lentils160g]));
      expect(find.byType(Checkbox), findsNothing);
      await setServings(tester, '4');
      expect(amountText(tester, 0), '160');
    });

    testWidgets('comma amounts, empty input and the upper limit', (
      tester,
    ) async {
      await pumpEditor(tester, draft(ingredients: [lentils160g]));
      await enterAmount(tester, 0, '12,5');
      expect(totalCalories(tester), closeTo(44.1, 0.1));
      await enterAmount(tester, 0, '');
      expect(totalCalories(tester), 0);
      expect(incompleteRows(tester), 1);
      await enterAmount(tester, 0, '999999');
      expect(amountText(tester, 0), '100000');
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('an added ingredient joins the sum', (tester) async {
      await pumpEditor(tester, draft(ingredients: [rice150g]));
      await tester.ensureVisible(
        find.text(
          l10n.componentsDishesDishFormIngredientFormModalAddIngredient
              .toUpperCase(),
        ),
      );
      await tester.tap(
        find.text(
          l10n.componentsDishesDishFormIngredientFormModalAddIngredient
              .toUpperCase(),
        ),
      );
      await tester.pumpAndSettle();
      final modalFields = find.descendant(
        of: find.byType(IngredientFormModal),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(modalFields.first, 'Öl');
      await tester.enterText(modalFields.at(1), '10');
      await tester.enterText(modalFields.at(2), '900');
      await tester.tap(
        find.text(l10n.componentsChatBotProfileCustomizationDialogSave),
      );
      await tester.pumpAndSettle();
      expect(find.text('Öl'), findsOneWidget);
      expect(totalCalories(tester), closeTo(525 + 90, 1));
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('an existing dish is not touched by draft code', (
      tester,
    ) async {
      final now = DateTime(2025);
      final dish = Dish(
        id: 'd1',
        name: 'Suppe',
        ingredients: [lentils160g],
        nutrition: const NutritionInfo(
          calories: 565,
          protein: 1,
          carbs: 1,
          fat: 1,
        ),
        createdAt: now,
        updatedAt: now,
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DishCreateScreenAdvanced(dish: dish),
        ),
      );
      await tester.pump();
      expect(find.byType(Checkbox), findsNothing);
      expect(amountField(0), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('dish-create-servings')),
        '4',
      );
      await tester.pump();
      expect(nutritionText(tester, 0), '565.0');
    });

    Future<void> deleteRow(WidgetTester tester, int index) async {
      await tester.ensureVisible(
        find.byType(PopupMenuButton<String>).at(index),
      );
      await tester.tap(find.byType(PopupMenuButton<String>).at(index));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.componentsDishesDishCardDelete).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.componentsDishesDishCardDelete).last);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
    }

    testWidgets('deleting the only row with values clears the totals', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        draft(ingredients: [lentils160g, ingredient('Salz', amount: 1)]),
      );
      expect(totalCalories(tester), closeTo(565, 1));
      await deleteRow(tester, 0);
      expect(nutritionText(tester, 0), isEmpty);
    });

    testWidgets('deleting every row clears the totals', (tester) async {
      await pumpEditor(tester, draft(ingredients: [lentils160g]));
      await deleteRow(tester, 0);
      expect(nutritionText(tester, 0), isEmpty);
    });

    testWidgets('deleting one of two rows leaves the other as the total', (
      tester,
    ) async {
      await pumpEditor(tester, draft(ingredients: [lentils160g, rice150g]));
      await deleteRow(tester, 1);
      expect(totalCalories(tester), closeTo(565, 1));
    });

    testWidgets('typed totals stay when a names-only row is deleted', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        draft(ingredients: [ingredient('Reis'), ingredient('Salz')]),
      );
      await tester.enterText(
        find
            .descendant(
              of: find.byType(SmartNutritionCard),
              matching: find.byType(TextField),
            )
            .first,
        '800',
      );
      await deleteRow(tester, 0);
      expect(nutritionText(tester, 0), '800');
    });
  });
}
