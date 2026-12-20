import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/nutrition_calculator.dart';
import 'streak_service.dart';

/// When the day's own targets count as reached, for the quiet once-a-day
/// celebration.
///
/// Calories count when they are within [calorieTolerance] of the target on
/// either side: being a bit over is as fine as a bit under, and staying far
/// below a target is never celebrated. Protein, when it has a target, counts
/// from 90 % up. Targets below the low-calorie warning threshold are never
/// celebrated. Weight is never part of this.
class GoalCelebration {
  const GoalCelebration._();

  static const double calorieTolerance = 0.10;
  static const double proteinMinShare = 0.90;
  static const lastCelebratedKey = 'habits_celebration_last_day';

  static bool targetsReached({
    required double calories,
    required double calorieTarget,
    double protein = 0,
    double? proteinTarget,
  }) {
    if (!calorieTarget.isFinite || calorieTarget <= 0) return false;
    if (isLowCalorieTarget(calorieTarget)) return false;
    if (!calories.isFinite) return false;
    final low = calorieTarget * (1 - calorieTolerance);
    final high = calorieTarget * (1 + calorieTolerance);
    if (calories < low || calories > high) return false;
    if (proteinTarget != null && proteinTarget > 0) {
      if (!protein.isFinite || protein < proteinTarget * proteinMinShare) {
        return false;
      }
    }
    return true;
  }

  /// True at most once per local day: the first call that returns true
  /// records [today].
  static Future<bool> claimToday(
    DateTime today, [
    SharedPreferences? prefs,
  ]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    final key = StreakService.dayKey(today);
    if (p.getString(lastCelebratedKey) == key) return false;
    await p.setString(lastCelebratedKey, key);
    return true;
  }
}
