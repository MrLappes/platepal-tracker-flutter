import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/models/user_profile.dart';
import 'package:platepal_tracker/services/health_service.dart';
import 'package:platepal_tracker/services/onboarding_service.dart';
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:platepal_tracker/services/storage/dish_service.dart';
import 'package:platepal_tracker/services/storage/user_profile_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _OfflineHealth implements HealthService {
  @override
  bool get isConnected => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _basics = OnboardingBasics(
  age: 30,
  gender: 'female',
  heightCm: 170,
  weightKg: 65,
  activityLevel: 'moderately_active',
  goal: 'maintain_weight',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
  });

  group('shouldShow', () {
    test('a fresh install sees onboarding until it is completed', () async {
      final service = OnboardingService();
      expect(await service.shouldShow(), isTrue);
      expect(await service.shouldShow(), isTrue);
      await service.markCompleted();
      expect(await service.shouldShow(), isFalse);
    });

    test('an existing profile skips it for good', () async {
      await UserProfileService().saveUserProfile(
        buildOnboardingProfile(_basics, id: 'default', now: DateTime(2026)),
      );
      expect(await OnboardingService().shouldShow(), isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(OnboardingService.completedKey), isTrue);
    });

    test('diary entries without a profile skip it', () async {
      await DishService(healthService: _OfflineHealth()).logQuickAdd(
        name: 'Apple',
        loggedAt: DateTime(2026, 12, 1, 10),
        mealType: 'snack',
        calories: 80,
      );
      expect(await OnboardingService().shouldShow(), isFalse);
    });

    test('a dish imported before onboarding does not skip it', () async {
      final db = await DatabaseService.instance.database;
      await db.insert('dishes', {
        'id': 'imported',
        'name': 'From PlatePal',
        'created_at': '2026-12-01T10:00:00.000',
        'updated_at': '2026-12-01T10:00:00.000',
      });
      expect(await OnboardingService().shouldShow(), isTrue);
    });

    test('an unreadable database does not force onboarding', () async {
      final service = OnboardingService(
        hasExistingData: () async => throw StateError('db'),
      );
      expect(await service.shouldShow(), isFalse);
    });
  });

  group('buildOnboardingProfile', () {
    test('uses the same calculation as the profile screen', () {
      final profile = buildOnboardingProfile(
        _basics,
        id: 'default',
        now: DateTime(2026, 12, 20),
      );
      // BMR 10*65 + 6.25*170 - 5*30 - 161 = 1401.5; x1.55 = 2172.3
      expect(profile.goals.targetCalories, closeTo(2172.3, 0.1));
      expect(profile.goals.targetProtein, closeTo(2172.3 * 0.4 / 4, 0.1));
      expect(profile.goals.targetWeight, 65);
      expect(profile.id, 'default');
      expect(profile.preferredUnit, 'metric');
    });

    test('goal offsets match the calculator', () {
      double kcal(String goal) =>
          buildOnboardingProfile(
            OnboardingBasics(
              age: 30,
              gender: 'other',
              heightCm: 170,
              weightKg: 65,
              activityLevel: 'sedentary',
              goal: goal,
            ),
            id: 'default',
            now: DateTime(2026),
          ).goals.targetCalories;
      final maintain = kcal('maintain_weight');
      expect(kcal('lose_weight'), closeTo(maintain - 500, 0.01));
      expect(kcal('gain_weight'), closeTo(maintain + 300, 0.01));
      expect(kcal('build_muscle'), closeTo(maintain + 200, 0.01));
    });

    test('a replay keeps id, name, preferences and macro split', () {
      final existing = UserProfile(
        id: 'u1',
        name: 'Ada',
        email: 'ada@example.com',
        age: 40,
        gender: 'female',
        height: 165,
        weight: 70,
        activityLevel: 'sedentary',
        goals: const FitnessGoals(
          goal: 'maintain_weight',
          targetWeight: 70,
          targetCalories: 2000,
          targetProtein: 100, // 20 %
          targetCarbs: 250, // 50 %
          targetFat: 66.67, // 30 %
          targetFiber: 28,
        ),
        preferences: const DietaryPreferences(allergies: ['nuts']),
        createdAt: DateTime(2025),
        updatedAt: DateTime(2025),
      );
      final profile = buildOnboardingProfile(
        _basics,
        id: 'default',
        now: DateTime(2026),
        existing: existing,
      );
      expect(profile.id, 'u1');
      expect(profile.name, 'Ada');
      expect(profile.preferences?.allergies, ['nuts']);
      expect(profile.createdAt, DateTime(2025));
      final kcal = profile.goals.targetCalories;
      expect(profile.goals.targetProtein * 4 / kcal, closeTo(0.2, 0.01));
    });

    test('validators use the profile screen ranges', () {
      expect(OnboardingBasics.validAge(12), isFalse);
      expect(OnboardingBasics.validAge(13), isTrue);
      expect(OnboardingBasics.validHeightCm(99), isFalse);
      expect(OnboardingBasics.validHeightCm(250), isTrue);
      expect(OnboardingBasics.validWeightKg(29), isFalse);
      expect(OnboardingBasics.validWeightKg(300), isTrue);
    });
  });
}
