import 'package:shared_preferences/shared_preferences.dart';

/// Settings for water, the logging streak and the goal celebration, kept in
/// SharedPreferences (local only).
class HabitSettings {
  const HabitSettings({
    this.waterGoalMl = defaultWaterGoalMl,
    this.showWaterCard = true,
    this.streaksEnabled = true,
    this.graceDaysPerWeek = defaultGraceDaysPerWeek,
    this.celebrationsEnabled = true,
  });

  /// A common general guide for adults; food covers part of the daily water
  /// as well. Not medical advice: the user sets their own goal.
  static const int defaultWaterGoalMl = 2000;
  static const int minWaterGoalMl = 500;
  static const int maxWaterGoalMl = 6000;

  static const int defaultGraceDaysPerWeek = 1;
  static const int maxGraceDaysPerWeek = 3;

  static const waterGoalKey = 'habits_water_goal_ml';
  static const showWaterCardKey = 'habits_show_water_card';
  static const streaksEnabledKey = 'habits_streaks_enabled';
  static const graceDaysKey = 'habits_streak_grace_days';
  static const celebrationsEnabledKey = 'habits_celebrations_enabled';

  final int waterGoalMl;
  final bool showWaterCard;
  final bool streaksEnabled;
  final int graceDaysPerWeek;
  final bool celebrationsEnabled;

  static int clampWaterGoal(int ml) => ml.clamp(minWaterGoalMl, maxWaterGoalMl);

  /// A suggestion from body weight: about 33 ml per kg, rounded to 50 ml and
  /// kept within 1500–3500 ml. Null without a usable weight.
  static int? suggestedWaterGoalMl(double? weightKg) {
    if (weightKg == null || !weightKg.isFinite || weightKg <= 0) return null;
    final raw = weightKg * 33;
    final rounded = (raw / 50).round() * 50;
    return rounded.clamp(1500, 3500);
  }

  static Future<HabitSettings> load([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    return HabitSettings(
      waterGoalMl: clampWaterGoal(p.getInt(waterGoalKey) ?? defaultWaterGoalMl),
      showWaterCard: p.getBool(showWaterCardKey) ?? true,
      streaksEnabled: p.getBool(streaksEnabledKey) ?? true,
      graceDaysPerWeek: (p.getInt(graceDaysKey) ?? defaultGraceDaysPerWeek)
          .clamp(0, maxGraceDaysPerWeek),
      celebrationsEnabled: p.getBool(celebrationsEnabledKey) ?? true,
    );
  }

  Future<void> save([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    await p.setInt(waterGoalKey, clampWaterGoal(waterGoalMl));
    await p.setBool(showWaterCardKey, showWaterCard);
    await p.setBool(streaksEnabledKey, streaksEnabled);
    await p.setInt(
      graceDaysKey,
      graceDaysPerWeek.clamp(0, maxGraceDaysPerWeek),
    );
    await p.setBool(celebrationsEnabledKey, celebrationsEnabled);
  }

  HabitSettings copyWith({
    int? waterGoalMl,
    bool? showWaterCard,
    bool? streaksEnabled,
    int? graceDaysPerWeek,
    bool? celebrationsEnabled,
  }) {
    return HabitSettings(
      waterGoalMl: waterGoalMl ?? this.waterGoalMl,
      showWaterCard: showWaterCard ?? this.showWaterCard,
      streaksEnabled: streaksEnabled ?? this.streaksEnabled,
      graceDaysPerWeek: graceDaysPerWeek ?? this.graceDaysPerWeek,
      celebrationsEnabled: celebrationsEnabled ?? this.celebrationsEnabled,
    );
  }
}
