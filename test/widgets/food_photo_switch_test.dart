import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/providers/chat_provider.dart';
import 'package:platepal_tracker/screens/settings/chat_agent_settings_screen.dart';
import 'package:platepal_tracker/services/chat/food_photo_settings.dart';
import 'package:platepal_tracker/services/storage/storage_service_provider.dart';
import 'package:platepal_tracker/themes/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final switchFinder = find.byKey(const ValueKey('food-photo-switch'));

  Future<void> pumpScreen(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Future<void> Function()? refresh,
    Size size = const Size(800, 1600),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final chatProvider = ChatProvider();
    final storage = StorageServiceProvider();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: chatProvider),
          ChangeNotifierProvider<StorageServiceProvider>.value(value: storage),
        ],
        child: MaterialApp(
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
          home: ChatAgentSettingsScreen(
            refreshFoodPhotoAccess: refresh ?? () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('hidden for accounts without the flag', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pumpScreen(tester);

    expect(switchFinder, findsNothing);
    expect(find.text('New food photo analysis (test)'), findsNothing);
  });

  testWidgets('hidden when the stored flag is false', (tester) async {
    SharedPreferences.setMockInitialValues({FoodPhotoSettings.allowedKey: false});
    await pumpScreen(tester);

    expect(switchFinder, findsNothing);
  });

  testWidgets('shown and on by default with the flag', (tester) async {
    SharedPreferences.setMockInitialValues({FoodPhotoSettings.allowedKey: true});
    await pumpScreen(tester);

    expect(find.text('New food photo analysis (test)'), findsOneWidget);
    expect(
      find.textContaining('Switch it off to return to the previous analysis'),
      findsOneWidget,
    );
    expect(tester.widget<SwitchListTile>(switchFinder).value, isTrue);
  });

  testWidgets('an already signed-in account gets it from the refresh', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var asked = 0;
    await pumpScreen(
      tester,
      refresh: () async {
        asked++;
        await const FoodPhotoSettings().rememberAllowed(true);
      },
    );

    expect(asked, 1);
    expect(switchFinder, findsOneWidget);
  });

  testWidgets('switching off and saving is remembered', (tester) async {
    SharedPreferences.setMockInitialValues({FoodPhotoSettings.allowedKey: true});
    await pumpScreen(tester);

    await tester.tap(switchFinder);
    await tester.pump();
    expect(tester.widget<SwitchListTile>(switchFinder).value, isFalse);
    await tester.ensureVisible(find.byIcon(AppIcons.save));
    await tester.tap(find.byIcon(AppIcons.save));
    await tester.pumpAndSettle();

    expect(await const FoodPhotoSettings().enabled(), isFalse);
    expect(await const FoodPhotoSettings().active(), isFalse);

    await pumpScreen(tester);
    expect(tester.widget<SwitchListTile>(switchFinder).value, isFalse);
  });

  testWidgets('saving never stores a switch for other accounts', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pumpScreen(tester);
    await tester.ensureVisible(find.byIcon(AppIcons.save));
    await tester.tap(find.byIcon(AppIcons.save));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(FoodPhotoSettings.enabledKey), isFalse);
  });

  for (final (locale, title, hint) in [
    (
      const Locale('de'),
      'Neue Essensfoto-Analyse (Test)',
      'zur bisherigen Analyse zurückzukehren',
    ),
    (
      const Locale('es'),
      'Nuevo análisis de fotos de comida (prueba)',
      'volver al análisis anterior',
    ),
  ]) {
    testWidgets('texts in ${locale.languageCode}', (tester) async {
      SharedPreferences.setMockInitialValues({
        FoodPhotoSettings.allowedKey: true,
      });
      await pumpScreen(tester, locale: locale);

      expect(find.text(title), findsOneWidget);
      expect(find.textContaining(hint), findsOneWidget);
    });
  }

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets(
      'narrow screen with large text does not overflow in ${locale.languageCode}',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          FoodPhotoSettings.allowedKey: true,
        });
        await pumpScreen(
          tester,
          locale: locale,
          size: const Size(320, 640),
          textScale: 2,
        );
        await tester.scrollUntilVisible(
          switchFinder,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        expect(switchFinder, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
