import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/components/habits/streak_chip.dart';
import 'package:platepal_tracker/components/habits/water_card.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/models/user_profile.dart';
import 'package:platepal_tracker/screens/calendar_screen.dart';
import 'package:platepal_tracker/screens/settings/habits_settings_screen.dart';
import 'package:platepal_tracker/screens/settings/health_settings_screen.dart';
import 'package:platepal_tracker/screens/water_screen.dart';
import 'package:platepal_tracker/services/habits/goal_celebration.dart';
import 'package:platepal_tracker/services/habits/habit_settings.dart';
import 'package:platepal_tracker/services/habits/streak.dart';
import 'package:platepal_tracker/services/habits/water_service.dart';
import 'package:platepal_tracker/services/health_service.dart';
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:platepal_tracker/services/storage/dish_service.dart';
import 'package:platepal_tracker/services/storage/user_profile_service.dart';
import 'package:platepal_tracker/utils/water_units.dart';
import 'package:platepal_tracker/widgets/brand/tilli.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeHealth implements Health {
  bool grant = true;
  final requested = <List<HealthDataType>>[];

  @override
  bool isDataTypeAvailable(HealthDataType dataType) => true;

  @override
  Future<HealthConnectSdkStatus?> getHealthConnectSdkStatus() async =>
      HealthConnectSdkStatus.sdkAvailable;

  @override
  Future<bool> requestAuthorization(
    List<HealthDataType> types, {
    List<HealthDataAccess>? permissions,
  }) async {
    requested.add(types);
    return grant;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _app(Widget home, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void _tallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _saveProfile({double calories = 2000, double protein = 100}) {
  final now = DateTime.now();
  return UserProfileService().saveUserProfile(
    UserProfile(
      id: 'default',
      name: 'Test',
      email: 'test@example.com',
      age: 30,
      gender: 'other',
      height: 170,
      weight: 70,
      activityLevel: 'moderately_active',
      goals: FitnessGoals(
        goal: 'maintain_weight',
        targetWeight: 70,
        targetCalories: calories,
        targetProtein: protein,
        targetCarbs: 200,
        targetFat: 60,
        targetFiber: 25,
      ),
      createdAt: now,
      updatedAt: now,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
  });

  group('WaterCard', () {
    Future<List<int>> pumpCard(
      WidgetTester tester, {
      required int total,
      WaterUnit unit = WaterUnit.ml,
    }) async {
      final added = <int>[];
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: WaterCard(
              totalMl: total,
              goalMl: 2000,
              unit: unit,
              onAdd: added.add,
              onCustom: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return added;
    }

    testWidgets('empty day shows Tilli and adds a glass or a bottle', (
      tester,
    ) async {
      final added = await pumpCard(tester, total: 0);
      expect(find.text('0 ml of 2,000 ml'), findsOneWidget);
      expect(find.text('First glass of the day?'), findsOneWidget);
      expect(tester.widget<Tilli>(find.byType(Tilli)).pose, TilliPose.water);
      await tester.tap(find.text('Glass · 250 ml'));
      await tester.tap(find.text('Bottle · 500 ml'));
      expect(added, [250, 500]);
    });

    testWidgets('below the goal there is no Tilli and no comment', (
      tester,
    ) async {
      await pumpCard(tester, total: 750);
      expect(find.text('750 ml of 2,000 ml'), findsOneWidget);
      expect(find.byType(Tilli), findsNothing);
    });

    testWidgets('goal reached shows Tilli again', (tester) async {
      await pumpCard(tester, total: 2250);
      expect(find.text('Water goal reached.'), findsOneWidget);
      expect(find.byType(Tilli), findsOneWidget);
    });

    testWidgets('imperial profiles see fl oz', (tester) async {
      await pumpCard(tester, total: 500, unit: WaterUnit.flOz);
      expect(find.text('17 fl oz of 68 fl oz'), findsOneWidget);
      expect(find.text('Glass · 8.5 fl oz'), findsOneWidget);
    });
  });

  group('StreakChip', () {
    testWidgets('shows days, a neutral fresh start, or nothing', (
      tester,
    ) async {
      Future<void> pump(StreakSummary s) => tester.pumpWidget(
        _app(Scaffold(body: StreakChip(summary: s, onTap: () {}))),
      );
      await pump(StreakSummary.empty);
      expect(find.byType(Text), findsNothing);

      await pump(
        const StreakSummary(
          days: 12,
          loggedToday: true,
          loggedThisMonth: 14,
          hasHistory: true,
        ),
      );
      expect(find.text('12 days in a row'), findsOneWidget);

      await pump(
        const StreakSummary(
          days: 0,
          loggedToday: false,
          loggedThisMonth: 3,
          hasHistory: true,
        ),
      );
      expect(find.text('Fresh start, any time.'), findsOneWidget);
      expect(find.textContaining('0'), findsNothing);
    });

    testWidgets('German copy is neutral', (tester) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: StreakChip(
              summary: const StreakSummary(
                days: 0,
                loggedToday: false,
                loggedThisMonth: 3,
                hasHistory: true,
              ),
              onTap: () {},
            ),
          ),
          locale: const Locale('de'),
        ),
      );
      expect(find.text('Neuer Start, jederzeit.'), findsOneWidget);
    });
  });

  group('calendar', () {
    testWidgets('quick add logs water, undo removes it, streak appears', (
      tester,
    ) async {
      _tallView(tester);
      await tester.pumpWidget(_app(const CalendarScreen()));
      await tester.pumpAndSettle();

      expect(find.text('0 ml of 2,000 ml'), findsOneWidget);
      expect(find.byType(StreakChip), findsNothing);

      await tester.tap(find.text('Glass · 250 ml'));
      await tester.pumpAndSettle();
      expect(find.text('250 ml of 2,000 ml'), findsOneWidget);
      expect(find.text('250 ml logged.'), findsOneWidget);
      expect(find.text('1 day in a row'), findsOneWidget);
      expect(await WaterService().totalForDate(DateTime.now()), 250);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('0 ml of 2,000 ml'), findsOneWidget);
      expect(await WaterService().totalForDate(DateTime.now()), 0);
    });

    testWidgets('water card and streak can be turned off', (tester) async {
      _tallView(tester);
      await const HabitSettings(
        showWaterCard: false,
        streaksEnabled: false,
      ).save();
      await WaterService().addEntry(250);
      await tester.pumpWidget(_app(const CalendarScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(WaterCard), findsNothing);
      expect(find.byType(StreakChip), findsNothing);
    });

    testWidgets('reached targets are celebrated once a day', (tester) async {
      _tallView(tester);
      await _saveProfile();
      await DishService().insertDishLogSnapshot(
        dishId: 'quick',
        dishName: 'Lunch',
        loggedAt: DateTime.now(),
        mealType: 'lunch',
        servingSize: 1,
        calories: 1950,
        protein: 95,
        carbs: 200,
        fat: 60,
      );
      await tester.pumpWidget(_app(const CalendarScreen()));
      await tester.pumpAndSettle();
      expect(find.text("Today's targets reached."), findsOneWidget);
      expect(
        tester.widgetList<Tilli>(find.byType(Tilli)).map((t) => t.pose),
        contains(TilliPose.goal),
      );

      // Not again the same day.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(const CalendarScreen()));
      await tester.pumpAndSettle();
      expect(find.text("Today's targets reached."), findsNothing);
    });

    testWidgets('no celebration far over target or with celebrations off', (
      tester,
    ) async {
      _tallView(tester);
      await _saveProfile();
      await DishService().insertDishLogSnapshot(
        dishId: 'quick',
        dishName: 'Lunch',
        loggedAt: DateTime.now(),
        mealType: 'lunch',
        servingSize: 1,
        calories: 2600,
        protein: 120,
        carbs: 200,
        fat: 60,
      );
      await tester.pumpWidget(_app(const CalendarScreen()));
      await tester.pumpAndSettle();
      expect(find.text("Today's targets reached."), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(GoalCelebration.lastCelebratedKey), isNull);
    });

    testWidgets('the streak sheet marks the selected day as a rest day', (
      tester,
    ) async {
      _tallView(tester);
      await WaterService().addEntry(250);
      await tester.pumpWidget(_app(const CalendarScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(StreakChip));
      await tester.pumpAndSettle();
      expect(find.text('Logging streak'), findsOneWidget);
      expect(find.text('1 day logged this month'), findsOneWidget);
      await tester.tap(find.byType(Switch).last);
      await tester.pumpAndSettle();

      final db = await DatabaseService.instance.database;
      expect(await db.query('rest_days'), hasLength(1));
    });
  });

  group('WaterScreen', () {
    testWidgets('lists, edits and deletes entries with undo', (tester) async {
      _tallView(tester);
      final water = WaterService();
      final day = DateTime.now();
      await water.addEntry(
        250,
        at: DateTime(day.year, day.month, day.day, 8, 15),
      );
      await tester.pumpWidget(_app(WaterScreen(date: day)));
      await tester.pumpAndSettle();
      expect(find.text('250 ml'), findsOneWidget);
      expect(find.text('Goal: 2,000 ml'), findsOneWidget);
      expect(find.text('LAST 7 DAYS'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '400');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('400 ml'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing logged on this day.'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('400 ml'), findsOneWidget);
    });

    testWidgets('rejects an invalid custom amount', (tester) async {
      _tallView(tester);
      await tester.pumpWidget(_app(WaterScreen(date: DateTime.now())));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Other amount'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '9000');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter an amount between 1 and 5000 ml.'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), '330');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(await WaterService().totalForDate(DateTime.now()), 330);
    });

    testWidgets('goal dialog offers the profile suggestion', (tester) async {
      _tallView(tester);
      await _saveProfile();
      await tester.pumpWidget(_app(WaterScreen(date: DateTime.now())));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Change goal'));
      await tester.pumpAndSettle();
      expect(
        find.text('Suggestion from your profile: 2,300 ml'),
        findsOneWidget,
      );
      expect(find.textContaining('not medical advice'), findsOneWidget);
      await tester.tap(find.text('Use'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect((await HabitSettings.load()).waterGoalMl, 2300);
      expect(find.text('Goal: 2,300 ml'), findsOneWidget);
    });
  });

  testWidgets('habits settings persist the toggles', (tester) async {
    _tallView(tester);
    await tester.pumpWidget(_app(const HabitsSettingsScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show logging streak'));
    await tester.tap(find.text('Celebrate reached targets'));
    await tester.pumpAndSettle();
    var s = await HabitSettings.load();
    expect(s.streaksEnabled, isFalse);
    expect(s.celebrationsEnabled, isFalse);

    await tester.tap(find.text('Show logging streak'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    s = await HabitSettings.load();
    expect(s.streaksEnabled, isTrue);
    expect(s.graceDaysPerWeek, 2);
  });

  group('health settings water switch', () {
    Future<_FakeHealth> pumpConnected(WidgetTester tester) async {
      _tallView(tester);
      SharedPreferences.setMockInitialValues({'health_connected': true});
      final fake = _FakeHealth();
      await tester.pumpWidget(
        _app(
          HealthSettingsScreen(healthService: HealthService.withHealth(fake)),
        ),
      );
      await tester.pumpAndSettle();
      return fake;
    }

    testWidgets('turning it on asks for the hydration permission', (
      tester,
    ) async {
      final fake = await pumpConnected(tester);
      expect(find.text('Write water'), findsOneWidget);
      await tester.tap(find.text('Write water'));
      await tester.pumpAndSettle();
      expect(fake.requested.last, [HealthDataType.WATER]);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(HealthService.writeWaterPrefKey), isTrue);
    });

    testWidgets('a denied permission leaves it off', (tester) async {
      final fake = await pumpConnected(tester);
      fake.grant = false;
      await tester.tap(find.text('Write water'));
      await tester.pumpAndSettle();
      expect(
        find.text('Permission not granted. Water stays in the app.'),
        findsOneWidget,
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(HealthService.writeWaterPrefKey), isNull);
    });
  });
}
