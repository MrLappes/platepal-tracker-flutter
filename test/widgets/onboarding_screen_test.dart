import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/main.dart';
import 'package:platepal_tracker/models/user_profile.dart';
import 'package:platepal_tracker/providers/locale_provider.dart';
import 'package:platepal_tracker/providers/theme_provider.dart';
import 'package:platepal_tracker/screens/main_navigation_screen.dart';
import 'package:platepal_tracker/screens/onboarding/onboarding_screen.dart';
import 'package:platepal_tracker/services/data/platepal_dish_import.dart';
import 'package:platepal_tracker/services/onboarding_service.dart';
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:platepal_tracker/themes/app_theme.dart';
import 'package:platepal_tracker/widgets/brand/tilli.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/screenshots.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  final shot = GlobalKey();

  setUpAll(loadScreenshotFonts);

  late SharedPreferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
  });

  Future<
    ({
      List<UserProfile> saved,
      List<bool> finished,
      ThemeProvider theme,
      LocaleProvider locale,
    })
  >
  pump(
    WidgetTester tester, {
    bool replay = false,
    UserProfile? initialProfile,
    Future<bool> Function()? connectHealth,
    bool dark = true,
    double textScale = 1,
    Size size = const Size(400, 860),
  }) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = size * 2;
    addTearDown(tester.view.reset);
    final saved = <UserProfile>[];
    final finished = <bool>[];
    final theme = ThemeProvider(prefs: prefs);
    final locale = LocaleProvider(prefs: prefs);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: theme),
          ChangeNotifierProvider.value(value: locale),
        ],
        child: RepaintBoundary(
          key: shot,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: screenshotTheme(
              (dark ? AppThemes.dark : AppThemes.light).materialTheme,
            ),
            locale: const Locale('en'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder:
                (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(textScale),
                    disableAnimations: true,
                  ),
                  child: child!,
                ),
            home: OnboardingScreen(
              replay: replay,
              initialProfile: initialProfile,
              showHealthStep: true,
              connectHealth: connectHealth ?? () async => true,
              saveProfile: (p) async => saved.add(p),
              onFinished:
                  ({required bool logFirstMeal}) => finished.add(logFirstMeal),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (saved: saved, finished: finished, theme: theme, locale: locale);
  }

  Future<void> tapButton(WidgetTester tester, String label) async {
    final finder = find.ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> snap(WidgetTester tester, String name) =>
      takeScreenshot(tester, 'onboarding_$name', finder: find.byKey(shot));

  testWidgets('walks through every step and saves the targets', (tester) async {
    final result = await pump(tester);

    expect(find.text("Hi, I'm Tilli."), findsOneWidget);
    expect(find.text('Your diary stays on this device.'), findsOneWidget);
    expect(find.bySemanticsLabel('Step 1 of 8'), findsOneWidget);
    expect(find.byType(Tilli), findsOneWidget);
    await snap(tester, '1_welcome');
    await tapButton(tester, "LET'S START");

    expect(find.text('Language and look'), findsOneWidget);
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(result.theme.themePreference, ThemePreference.light);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deutsch'));
    await tester.pumpAndSettle();
    expect(result.locale.selectedLocale, const Locale('de'));
    await tester.tap(find.text('System default'));
    await tester.pumpAndSettle();
    await snap(tester, '2_language_theme');
    await tapButton(tester, 'NEXT');

    expect(find.text('About you'), findsOneWidget);
    // Age is required to continue.
    await tapButton(tester, 'NEXT');
    expect(find.text('Age must be between 13 and 120'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '30');
    await tester.tap(find.text('Female'));
    await tester.pumpAndSettle();
    await snap(tester, '3_about_you');
    await tapButton(tester, 'NEXT');

    expect(find.text('Height and weight'), findsOneWidget);
    // Weight entry has no mascot.
    expect(find.byType(Tilli), findsNothing);
    await tester.enterText(
      find.byKey(const ValueKey('onboarding-height')),
      '170',
    );
    await tester.enterText(
      find.byKey(const ValueKey('onboarding-weight')),
      '65',
    );
    await tester.pumpAndSettle();
    await snap(tester, '4_height_weight');
    await tapButton(tester, 'NEXT');

    expect(result.saved.single.goals.targetCalories, closeTo(2172.3, 0.1));
    expect(result.saved.single.gender, 'female');

    expect(find.text('Health Connect (optional)'), findsOneWidget);
    expect(find.byType(Tilli), findsNothing);
    expect(find.textContaining('reads the energy you burn'), findsOneWidget);
    expect(find.textContaining('writes the nutrition'), findsOneWidget);
    await snap(tester, '5_health_connect');
    await tapButton(tester, 'CONNECT HEALTH CONNECT');
    expect(find.text('Health Connect is connected.'), findsOneWidget);
    await tapButton(tester, 'NEXT');

    expect(find.text('AI help, if you want it'), findsOneWidget);
    expect(find.byType(Tilli), findsNothing);
    expect(find.text('Your own API key'), findsOneWidget);
    expect(find.text('Optional free PlatePal account'), findsOneWidget);
    expect(find.textContaining('asks for your consent'), findsOneWidget);
    // Only explains: no consent switch or checkbox here.
    expect(find.byType(Switch), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
    await snap(tester, '6_ai');
    await tapButton(tester, 'NEXT');

    expect(find.text('Cooking with others?'), findsOneWidget);
    await snap(tester, '7_platepal');
    await tapButton(tester, 'NEXT');

    expect(find.text('Your targets are set.'), findsOneWidget);
    expect(find.text('2,172 kcal'), findsOneWidget);
    expect(find.byType(Tilli), findsOneWidget);
    await snap(tester, '8_finish');
    await tapButton(tester, 'LOG YOUR FIRST MEAL');
    expect(result.finished, [true]);
  });

  testWidgets('skipping the basics saves nothing and says so', (tester) async {
    final result = await pump(tester, dark: false);
    await tapButton(tester, "LET'S START");
    await tapButton(tester, 'NEXT');
    await tapButton(tester, 'Skip for now');
    expect(find.text('Health Connect (optional)'), findsOneWidget);
    await tapButton(tester, 'Skip for now');
    await tapButton(tester, 'NEXT');
    await tapButton(tester, 'NEXT');
    expect(find.text("You're all set."), findsOneWidget);
    expect(result.saved, isEmpty);
    await snap(tester, '8_finish_skipped_light');
    await tapButton(tester, 'Go to the app');
    expect(result.finished, [false]);
  });

  testWidgets('a low target shows the warning without the mascot', (
    tester,
  ) async {
    await pump(tester);
    await tapButton(tester, "LET'S START");
    await tapButton(tester, 'NEXT');
    await tester.enterText(find.byType(TextFormField), '80');
    await tester.tap(find.text('Female'));
    await tester.tap(find.text('Mostly sitting'));
    await tester.ensureVisible(find.text('Lower body weight'));
    await tester.tap(find.text('Lower body weight'));
    await tester.pumpAndSettle();
    await tapButton(tester, 'NEXT');
    await tester.enterText(
      find.byKey(const ValueKey('onboarding-height')),
      '150',
    );
    await tester.enterText(
      find.byKey(const ValueKey('onboarding-weight')),
      '40',
    );
    await tapButton(tester, 'NEXT');
    await tapButton(tester, 'Skip for now');
    await tapButton(tester, 'NEXT');
    await tapButton(tester, 'NEXT');
    expect(find.text('Your targets are set.'), findsOneWidget);
    expect(find.byType(Tilli), findsNothing);
    expect(find.text('Very low calorie target'), findsOneWidget);
  });

  testWidgets('a refused health connection can be skipped', (tester) async {
    await pump(tester, connectHealth: () async => false);
    await tapButton(tester, "LET'S START");
    await tapButton(tester, 'NEXT');
    await tapButton(tester, 'Skip for now');
    await tapButton(tester, 'CONNECT HEALTH CONNECT');
    expect(
      find.text('Not connected. You can try again later in the menu.'),
      findsOneWidget,
    );
    await tapButton(tester, 'Skip for now');
    expect(find.text('AI help, if you want it'), findsOneWidget);
  });

  testWidgets('back goes to the previous step', (tester) async {
    await pump(tester);
    await tapButton(tester, "LET'S START");
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text("Hi, I'm Tilli."), findsOneWidget);
  });

  testWidgets('works with 200 % text', (tester) async {
    await pump(tester, textScale: 2, size: const Size(360, 720));
    expect(tester.takeException(), isNull);
    await snap(tester, '1_welcome_large_text');
    await tapButton(tester, "LET'S START");
    await tapButton(tester, 'NEXT');
    expect(tester.takeException(), isNull);
    await snap(tester, '3_about_you_large_text');
  });

  testWidgets('a replay is prefilled and only offers Done', (tester) async {
    final existing = UserProfile(
      id: 'u1',
      name: 'Ada',
      email: 'ada@example.com',
      age: 41,
      gender: 'male',
      height: 180,
      weight: 80,
      activityLevel: 'very_active',
      goals: const FitnessGoals(
        goal: 'build_muscle',
        targetWeight: 80,
        targetCalories: 3000,
        targetProtein: 150,
        targetCarbs: 375,
        targetFat: 100,
        targetFiber: 40,
      ),
      createdAt: DateTime(2025),
      updatedAt: DateTime(2025),
    );
    final result = await pump(tester, replay: true, initialProfile: existing);
    expect(find.byTooltip('Close'), findsOneWidget);
    await tapButton(tester, "LET'S START");
    await tapButton(tester, 'NEXT');
    expect(find.text('41'), findsOneWidget);
    await tapButton(tester, 'NEXT');
    expect(find.text('180'), findsOneWidget);
    await tapButton(tester, 'NEXT');
    expect(result.saved.single.id, 'u1');
    expect(result.saved.single.name, 'Ada');
    await tapButton(tester, 'Skip for now');
    await tapButton(tester, 'NEXT');
    await tapButton(tester, 'NEXT');
    expect(find.text('LOG YOUR FIRST MEAL'), findsNothing);
    await tapButton(tester, 'DONE');
    expect(result.finished, [false]);
  });

  group('first launch routing', () {
    Future<void> pumpRouter(WidgetTester tester, String location) async {
      final theme = ThemeProvider(prefs: prefs);
      final locale = LocaleProvider(prefs: prefs);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: theme),
            ChangeNotifierProvider.value(value: locale),
          ],
          child: MaterialApp.router(
            locale: const Locale('en'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: createAppRouter(
              initialLocation: location,
              onboarding: OnboardingService(hasExistingData: () async => false),
              showHealthStep: false,
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a cold-start link wins over the platform default route', (
      tester,
    ) async {
      // Android reduces the link to its query when it is the default route.
      tester.platformDispatcher.defaultRouteNameTestValue = '/?d=@@@';
      addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
      await pumpRouter(
        tester,
        platePalInitialLocation('platepaltracker://import-dish?d=@@@')!,
      );

      expect(
        find.textContaining('This PlatePal link is invalid'),
        findsOneWidget,
      );
    });

    testWidgets('a PlatePal import link opens over onboarding', (tester) async {
      await pumpRouter(tester, 'platepaltracker://import-dish?d=@@@');

      // The import (here an invalid link) is on top ...
      expect(
        find.textContaining('This PlatePal link is invalid'),
        findsOneWidget,
      );
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // ... and onboarding is still waiting underneath.
      expect(find.text("Hi, I'm Tilli."), findsOneWidget);
      expect(find.byType(MainNavigationScreen), findsNothing);
    });

    testWidgets('a fresh install starts with onboarding', (tester) async {
      await pumpRouter(tester, '/');
      expect(find.byType(OnboardingScreen), findsOneWidget);
      final router = GoRouter.of(tester.element(find.byType(OnboardingScreen)));
      expect(router.state.uri.path, '/');
    });
  });
}
