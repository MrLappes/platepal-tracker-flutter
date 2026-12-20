import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/services/habits/goal_celebration.dart';
import 'package:platepal_tracker/services/habits/habit_settings.dart';
import 'package:platepal_tracker/utils/water_units.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('targetsReached', () {
    bool reached(double kcal, {double protein = 0, double? proteinTarget}) =>
        GoalCelebration.targetsReached(
          calories: kcal,
          calorieTarget: 2000,
          protein: protein,
          proteinTarget: proteinTarget,
        );

    test('counts within 10 % on either side', () {
      expect(reached(1800), isTrue);
      expect(reached(2000), isTrue);
      expect(reached(2200), isTrue);
    });

    test('far below or far above is not celebrated', () {
      expect(reached(1799), isFalse);
      expect(reached(2201), isFalse);
      expect(reached(0), isFalse);
    });

    test('protein counts from 90 % and has no upper bound', () {
      expect(reached(2000, protein: 89, proteinTarget: 100), isFalse);
      expect(reached(2000, protein: 90, proteinTarget: 100), isTrue);
      expect(reached(2000, protein: 180, proteinTarget: 100), isTrue);
    });

    test('a missing or low calorie target is never celebrated', () {
      expect(
        GoalCelebration.targetsReached(calories: 0, calorieTarget: 0),
        isFalse,
      );
      expect(
        GoalCelebration.targetsReached(calories: 1000, calorieTarget: 1000),
        isFalse,
      );
      expect(
        GoalCelebration.targetsReached(
          calories: double.nan,
          calorieTarget: 2000,
        ),
        isFalse,
      );
    });
  });

  test('claimToday is true once per day', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final day = DateTime(2026, 12, 16, 9);
    expect(await GoalCelebration.claimToday(day, prefs), isTrue);
    expect(
      await GoalCelebration.claimToday(
        day.add(const Duration(hours: 5)),
        prefs,
      ),
      isFalse,
    );
    expect(
      await GoalCelebration.claimToday(DateTime(2026, 12, 17), prefs),
      isTrue,
    );
  });

  group('HabitSettings', () {
    test(
      'defaults: streaks and celebrations on, one grace day, 2000 ml',
      () async {
        SharedPreferences.setMockInitialValues({});
        final s = await HabitSettings.load();
        expect(s.streaksEnabled, isTrue);
        expect(s.celebrationsEnabled, isTrue);
        expect(s.graceDaysPerWeek, 1);
        expect(s.waterGoalMl, 2000);
        expect(s.showWaterCard, isTrue);
      },
    );

    test('round-trips and clamps stored values', () async {
      SharedPreferences.setMockInitialValues({});
      await const HabitSettings(
        waterGoalMl: 99999,
        streaksEnabled: false,
        graceDaysPerWeek: 2,
        celebrationsEnabled: false,
        showWaterCard: false,
      ).save();
      final s = await HabitSettings.load();
      expect(s.waterGoalMl, HabitSettings.maxWaterGoalMl);
      expect(s.streaksEnabled, isFalse);
      expect(s.graceDaysPerWeek, 2);
      expect(s.celebrationsEnabled, isFalse);
      expect(s.showWaterCard, isFalse);
    });

    test('suggested goal is about 33 ml/kg within 1500-3500 ml', () {
      expect(HabitSettings.suggestedWaterGoalMl(70), 2300);
      expect(HabitSettings.suggestedWaterGoalMl(30), 1500);
      expect(HabitSettings.suggestedWaterGoalMl(150), 3500);
      expect(HabitSettings.suggestedWaterGoalMl(null), isNull);
      expect(HabitSettings.suggestedWaterGoalMl(0), isNull);
    });
  });

  group('WaterUnit', () {
    test('formats ml and fl oz', () {
      expect(WaterUnit.ml.format(250, locale: 'en'), '250 ml');
      expect(WaterUnit.ml.format(2000, locale: 'en'), '2,000 ml');
      expect(WaterUnit.ml.format(2000, locale: 'de'), '2.000 ml');
      expect(WaterUnit.flOz.format(250, locale: 'en'), '8.5 fl oz');
      expect(WaterUnit.flOz.format(2000, locale: 'en'), '68 fl oz');
    });

    test('converts typed values to ml', () {
      expect(WaterUnit.ml.toMl(330), 330);
      expect(WaterUnit.flOz.toMl(8), 237);
      expect(WaterUnit.ml.toMl(0), isNull);
      expect(WaterUnit.ml.toMl(double.nan), isNull);
      expect(WaterUnit.fromPreferredUnit('imperial'), WaterUnit.flOz);
      expect(WaterUnit.fromPreferredUnit('metric'), WaterUnit.ml);
    });
  });
}
