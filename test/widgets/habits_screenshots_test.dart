import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/components/habits/streak_chip.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/models/user_profile.dart';
import 'package:platepal_tracker/screens/calendar_screen.dart';
import 'package:platepal_tracker/screens/settings/habits_settings_screen.dart';
import 'package:platepal_tracker/screens/settings/health_settings_screen.dart';
import 'package:platepal_tracker/screens/water_screen.dart';
import 'package:platepal_tracker/services/habits/streak_service.dart';
import 'package:platepal_tracker/services/habits/water_service.dart';
import 'package:platepal_tracker/services/health_service.dart';
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:platepal_tracker/services/storage/dish_service.dart';
import 'package:platepal_tracker/services/storage/user_profile_service.dart';
import 'package:platepal_tracker/themes/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Renders the water, streak and celebration screens to PNG for review.
/// Runs only when SCREENSHOT_DIR is set; nothing is compared or committed.
final String? _outDir = Platform.environment['SCREENSHOT_DIR'];

class _FakeHealth implements Health {
  @override
  bool isDataTypeAvailable(HealthDataType dataType) => true;

  @override
  Future<HealthConnectSdkStatus?> getHealthConnectSdkStatus() async =>
      HealthConnectSdkStatus.sdkAvailable;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _loadFonts() async {
  final String flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '';
  final File icons = File('assets/fonts/PlatePalTrackerIcons.ttf');
  await (FontLoader('PlatePalTrackerIcons')..addFont(
    Future<ByteData>.value(ByteData.sublistView(icons.readAsBytesSync())),
  )).load();
  for (final String name in <String>[
    'Roboto-Regular',
    'Roboto-Bold',
    'Roboto-Black',
  ]) {
    final File f = File(
      '$flutterRoot/bin/cache/artifacts/material_fonts/$name.ttf',
    );
    if (f.existsSync()) {
      await (FontLoader('Roboto')..addFont(
        Future<ByteData>.value(ByteData.sublistView(f.readAsBytesSync())),
      )).load();
    }
  }
}

final GlobalKey _boundary = GlobalKey();

Widget _app(Widget home, {Locale locale = const Locale('de')}) {
  final AppTheme theme = AppThemes.dark;
  TextStyle? roboto(TextStyle? s) => s?.copyWith(fontFamily: 'Roboto');
  final ButtonStyle buttonText = ButtonStyle(
    textStyle: WidgetStatePropertyAll<TextStyle>(
      const TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w700),
    ),
  );
  final ThemeData base = theme.materialTheme;
  return RepaintBoundary(
    key: _boundary,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        textTheme: base.textTheme.apply(fontFamily: 'Roboto'),
        appBarTheme: base.appBarTheme.copyWith(
          titleTextStyle: roboto(base.appBarTheme.titleTextStyle),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: (base.elevatedButtonTheme.style ?? const ButtonStyle()).merge(
            buttonText,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: (base.outlinedButtonTheme.style ?? const ButtonStyle()).merge(
            buttonText,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: (base.textButtonTheme.style ?? const ButtonStyle()).merge(
            buttonText,
          ),
        ),
        segmentedButtonTheme: SegmentedButtonThemeData(
          style: (base.segmentedButtonTheme.style ?? const ButtonStyle()).merge(
            buttonText,
          ),
        ),
      ),
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    final RenderRepaintBoundary boundary =
        _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage();
    final ByteData? bytes = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    image.dispose();
    Directory(_outDir!).createSync(recursive: true);
    File('$_outDir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<void> _settle(WidgetTester tester) async {
  // SVG decoding and sqflite need real async turns.
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }
}

Future<void> _seed() async {
  final now = DateTime.now();
  await UserProfileService().saveUserProfile(
    UserProfile(
      id: 'default',
      name: 'Test',
      email: 'test@example.com',
      age: 30,
      gender: 'other',
      height: 170,
      weight: 70,
      activityLevel: 'moderately_active',
      goals: const FitnessGoals(
        goal: 'maintain_weight',
        targetWeight: 70,
        targetCalories: 2000,
        targetProtein: 100,
        targetCarbs: 220,
        targetFat: 65,
        targetFiber: 30,
      ),
      createdAt: now,
      updatedAt: now,
    ),
  );
  final water = WaterService();
  final today = DateTime(now.year, now.month, now.day);
  for (var i = 1; i <= 9; i++) {
    final day = DateTime(today.year, today.month, today.day - i);
    if (i == 4) continue; // one day off, bridged by the grace day
    await water.addEntry(
      250 * (2 + i % 5),
      at: day.add(const Duration(hours: 10)),
    );
  }
  await water.addEntry(250, at: today.add(const Duration(hours: 8)));
  await water.addEntry(
    500,
    at: today.add(const Duration(hours: 11, minutes: 30)),
  );
  await StreakService().setRestDay(
    DateTime(today.year, today.month, today.day - 4),
    true,
  );
}

Future<void> _logMeals() => DishService().insertDishLogSnapshot(
  dishId: 'quick',
  dishName: 'Linsencurry',
  loggedAt: DateTime.now(),
  mealType: 'lunch',
  servingSize: 1,
  calories: 1980,
  protein: 104,
  carbs: 210,
  fat: 64,
  fiber: 31,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  final bool skip = _outDir?.isNotEmpty != true;

  setUpAll(_loadFonts);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
  });

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('calendar with water card and streak', (tester) async {
    phone(tester);
    await tester.runAsync(_seed);
    await tester.pumpWidget(_app(const CalendarScreen()));
    await _settle(tester);
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -260),
    );
    await _settle(tester);
    await _shot(tester, '01_calendar_water_card');
  }, skip: skip);

  testWidgets('streak sheet', (tester) async {
    phone(tester);
    await tester.runAsync(_seed);
    await tester.pumpWidget(_app(const CalendarScreen()));
    await _settle(tester);
    await tester.tap(find.byType(StreakChip));
    await _settle(tester);
    await _shot(tester, '02_streak_sheet');
  }, skip: skip);

  testWidgets('celebration', (tester) async {
    phone(tester);
    await tester.runAsync(() async {
      await _seed();
      await _logMeals();
    });
    await tester.pumpWidget(_app(const CalendarScreen()));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await _shot(tester, '03_celebration');
  }, skip: skip);

  testWidgets('water detail', (tester) async {
    phone(tester);
    await tester.runAsync(_seed);
    await tester.pumpWidget(_app(WaterScreen(date: DateTime.now())));
    await _settle(tester);
    await _shot(tester, '04_water_detail');
  }, skip: skip);

  testWidgets('water detail empty, English, imperial', (tester) async {
    phone(tester);
    await tester.runAsync(() async {
      await _seed();
      final db = await DatabaseService.instance.database;
      await db.update('user_profiles', {'preferred_unit': 'imperial'});
      final now = DateTime.now();
      await db.delete(
        'water_logs',
        where: 'logged_at >= ?',
        whereArgs: [DateTime(now.year, now.month, now.day).toIso8601String()],
      );
    });
    await tester.pumpWidget(
      _app(WaterScreen(date: DateTime.now()), locale: const Locale('en')),
    );
    await _settle(tester);
    await _shot(tester, '05_water_detail_empty_en_floz');
  }, skip: skip);

  testWidgets('habits settings', (tester) async {
    phone(tester);
    await tester.runAsync(_seed);
    await tester.pumpWidget(_app(const HabitsSettingsScreen()));
    await _settle(tester);
    await _shot(tester, '06_habits_settings');
  }, skip: skip);

  testWidgets('health settings water switch', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({'health_connected': true});
    await tester.pumpWidget(
      _app(
        HealthSettingsScreen(
          healthService: HealthService.withHealth(_FakeHealth()),
        ),
      ),
    );
    await _settle(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await _settle(tester);
    await _shot(tester, '07_health_write_water');
  }, skip: skip);
}
