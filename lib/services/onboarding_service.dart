import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user_profile.dart';
import '../utils/nutrition_calculator.dart';
import 'storage/database_service.dart';
import 'storage/user_profile_service.dart';
import 'user_session_service.dart';

/// Profile basics collected during onboarding, in metric units.
class OnboardingBasics {
  const OnboardingBasics({
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    required this.goal,
    this.preferredUnit = 'metric',
  });

  final int age;

  /// `female`, `male` or `other` (midpoint of the formula).
  final String gender;
  final double heightCm;
  final double weightKg;
  final String activityLevel;
  final String goal;
  final String preferredUnit;

  /// Same ranges as the profile screen.
  static bool validAge(int? age) => age != null && age >= 13 && age <= 120;
  static bool validHeightCm(double? cm) => cm != null && cm >= 100 && cm <= 250;
  static bool validWeightKg(double? kg) => kg != null && kg >= 30 && kg <= 300;
}

/// The user's profile from [basics] with targets from the same calculation
/// as the profile screen (Mifflin-St Jeor, activity factor, goal offset).
///
/// With an [existing] profile (replayed onboarding) its id, name,
/// preferences, creation time and macro split are kept.
UserProfile buildOnboardingProfile(
  OnboardingBasics basics, {
  required String id,
  required DateTime now,
  UserProfile? existing,
}) {
  final bmr = mifflinStJeorBmr(
    weightKg: basics.weightKg,
    heightCm: basics.heightCm,
    age: basics.age,
    gender: basics.gender,
  );
  final tdee = totalDailyEnergyExpenditure(bmr, basics.activityLevel);
  final calories = calorieTargetForGoal(tdee, basics.goal);
  final macros = macroTargetsFor(calories, previous: existing?.goals);
  return UserProfile(
    id: existing?.id ?? id,
    name: existing?.name ?? '',
    email: existing?.email ?? 'user@platepal.app',
    age: basics.age,
    gender: basics.gender,
    height: basics.heightCm,
    weight: basics.weightKg,
    activityLevel: basics.activityLevel,
    goals: FitnessGoals(
      goal: basics.goal,
      targetWeight: basics.weightKg,
      targetCalories: calories,
      targetProtein: macros.protein,
      targetCarbs: macros.carbs,
      targetFat: macros.fat,
      targetFiber: macros.fiber,
    ),
    preferences: existing?.preferences ?? const DietaryPreferences(),
    preferredUnit: basics.preferredUnit,
    createdAt: existing?.createdAt ?? now,
    updatedAt: now,
  );
}

/// Decides whether the first-launch onboarding is shown.
///
/// It is shown once, on a fresh install: people who already have a profile
/// or diary entries (an update from an older version) skip it. A dish
/// imported from PlatePal before onboarding does not count as existing use.
class OnboardingService {
  OnboardingService({
    Future<SharedPreferences> Function()? prefs,
    Future<bool> Function()? hasExistingData,
  }) : _prefs = prefs ?? SharedPreferences.getInstance,
       _hasExistingData = hasExistingData ?? defaultHasExistingData;

  static const String completedKey = 'onboarding_completed_v1';

  final Future<SharedPreferences> Function() _prefs;
  final Future<bool> Function() _hasExistingData;

  /// A saved profile for the current user or any diary entry.
  static Future<bool> defaultHasExistingData() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = UserSessionService(prefs).getCurrentUserId();
    if (await UserProfileService().getUserProfile(userId) != null) return true;
    final db = await DatabaseService.instance.database;
    final logs = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM dish_logs'),
    );
    return (logs ?? 0) > 0;
  }

  Future<bool> shouldShow() async {
    final prefs = await _prefs();
    if (prefs.getBool(completedKey) ?? false) return false;
    final bool existing;
    try {
      existing = await _hasExistingData();
    } catch (_) {
      // Unsure: do not put an existing user through onboarding.
      return false;
    }
    if (existing) {
      await prefs.setBool(completedKey, true);
      return false;
    }
    return true;
  }

  Future<void> markCompleted() async {
    await (await _prefs()).setBool(completedKey, true);
  }
}
