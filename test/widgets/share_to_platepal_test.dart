import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/components/dishes/share_to_platepal.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/models/dish.dart';
import 'package:platepal_tracker/services/data/platepal_share.dart';

Dish _dish(String name) => Dish(
  id: 'd',
  name: name,
  ingredients: const [
    Ingredient(id: 'i', name: 'Rice', amount: 100, unit: 'g'),
  ],
  nutrition: const NutritionInfo(calories: 500, protein: 1, carbs: 1, fat: 1),
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

Future<BuildContext> _pump(WidgetTester tester) async {
  late BuildContext captured;
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
      ),
    ),
  );
  return captured;
}

void main() {
  testWidgets('opens PlatePal with the create-plate link', (tester) async {
    final context = await _pump(tester);
    final opened = <Uri>[];
    await shareDishToPlatePal(
      context,
      _dish('Risotto'),
      opener: (uri) async {
        opened.add(uri);
        return true;
      },
    );
    expect(opened, hasLength(1));
    expect(opened.single.scheme, 'platepal');
    expect(opened.single.host, 'create-plate');
    expect(opened.single.toString(), isNot(contains('500')));
  });

  testWidgets('offers the Play Store when PlatePal is missing', (tester) async {
    final context = await _pump(tester);
    final opened = <Uri>[];
    final future = shareDishToPlatePal(
      context,
      _dish('Risotto'),
      opener: (uri) async {
        opened.add(uri);
        return uri.scheme != 'platepal';
      },
    );
    await tester.pumpAndSettle();
    expect(find.text("PlatePal isn't installed"), findsOneWidget);
    await tester.tap(find.text('Get PlatePal'));
    await future;
    expect(opened.last, platePalPlayStoreUri);
    expect(
      platePalPlayStoreUri.queryParameters['id'],
      'com.lappalis.plate_pal',
    );
  });

  testWidgets('a nameless dish is not shared', (tester) async {
    final context = await _pump(tester);
    var calls = 0;
    await shareDishToPlatePal(
      context,
      _dish('  '),
      opener: (uri) async {
        calls++;
        return true;
      },
    );
    await tester.pump();
    expect(calls, 0);
    expect(find.textContaining("can't be shared"), findsOneWidget);
  });
}
