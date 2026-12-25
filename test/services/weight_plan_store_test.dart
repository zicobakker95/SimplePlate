// The target weight in the store: what starting, changing and removing one
// does to the goals and the profile, and what the diary has to say about it.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/models/activity_entry.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/models/nutrition_goals.dart';
import 'package:simple_plate/models/user_profile.dart';
import 'package:simple_plate/models/weight_plan.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';

// A man of 40 who uses 1780 * 1.55 = 2759 kcal a day by the formula.
const _profile = UserProfile(
  age: 40,
  sex: BiologicalSex.male,
  heightCm: 180,
  weightKg: 85,
  activityLevel: ActivityLevel.moderate,
  weightGoal: WeightGoal.maintain,
);

final _now = DateTime(2026, 6, 15, 12);

WeightPlan _plan({double target = 80, double start = 85}) => WeightPlan(
  targetKg: target,
  startKg: start,
  startedAt: _now.subtract(const Duration(days: 28)),
  weeklyKg: 0.5,
);

/// 100 kcal in every gram, so that grams say how much was eaten.
const _food = FoodItem(
  id: 'f',
  name: 'Everything',
  brand: '',
  caloriesPer100: 100,
  proteinPer100: 0,
  carbsPer100: 0,
  fatPer100: 0,
);

Future<FoodStore> _store() async => FoodStore(await StorageService.init());

/// Four weeks of [kcal] a day and a weigh-in every other day that goes down
/// [weeklyLoss] kilos a week.
Future<void> _fourWeeks(
  FoodStore store, {
  required double kcal,
  required double weeklyLoss,
}) async {
  for (var d = 27; d >= 0; d--) {
    final at = _now.subtract(Duration(days: d));
    if (d > 0) {
      await store.logFood(
        _food,
        kcal,
        MealType.lunch,
        at: at,
        promptReview: false,
      );
    }
    if (d.isOdd) {
      await store.logWeight(85 - (27 - d) * weeklyLoss / 7, at: at);
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('starting a plan sets the goals and the direction, and stays', () async {
    final store = await _store();
    await store.saveUserProfile(_profile);
    await store.saveGoals(
      const NutritionGoals(
        dailyCalories: 2000,
        proteinGrams: 150,
        carbsGrams: 200,
        fatGrams: 67,
      ),
    );
    var told = 0;
    store.addListener(() => told++);

    await store.setWeightPlan(_plan(), calories: 1800);

    expect(told, 1);
    expect(store.goals.dailyCalories, 1800);
    expect(store.goals.proteinGrams, 135);
    expect(store.goals.carbsGrams, 180);
    expect(store.userProfile!.weightGoal, WeightGoal.lose);

    final again = await _store();
    expect(again.weightPlan!.targetKg, 80);
    expect(again.weightPlan!.startKg, 85);
    expect(again.goals.dailyCalories, 1800);
    expect(again.userProfile!.weightGoal, WeightGoal.lose);
  });

  test('without calories the goals stay as they are', () async {
    final store = await _store();
    await store.saveUserProfile(_profile);
    final before = store.goals.toJson();
    await store.setWeightPlan(_plan());
    expect(store.goals.toJson(), before);
  });

  test('removing a plan leaves the daily goal', () async {
    final store = await _store();
    await store.setWeightPlan(_plan(), calories: 1800);
    await store.removeWeightPlan();
    expect(store.weightPlan, isNull);
    expect(store.goals.dailyCalories, 1800);
    expect((await _store()).weightPlan, isNull);
  });

  test('a plan that cannot be read is no plan', () async {
    for (final broken in ['nonsense', '{}', '{"targetKg": 1e9}', '[]']) {
      SharedPreferences.setMockInitialValues({'sp.weightPlan.v1': broken});
      expect((await _store()).weightPlan, isNull, reason: broken);
    }
  });

  test('the profile of now has the last weight in it', () async {
    final store = await _store();
    expect(store.profileNow, isNull);
    await store.saveUserProfile(_profile);
    expect(store.profileNow!.weightKg, 85);
    await store.logWeight(83.5);
    expect(store.profileNow!.weightKg, 83.5);
    expect(store.userProfile!.weightKg, 85);
  });

  test('a weight that was filled in counts as a weigh-in', () async {
    final store = await _store();
    await store.logWeight(90, at: _now.subtract(const Duration(days: 9)));
    await store.saveAnswers(_profile);
    expect(store.latestWeight!.kg, 85);
    expect(store.profileNow!.weightKg, 85);
    expect(store.weightLog.length, 2);

    // The same weight again, or what the field made of it, is none.
    await store.saveAnswers(_profile);
    await store.saveAnswers(_profile.copyWith(weightKg: 85.04));
    expect(store.weightLog.length, 2);
    await store.saveAnswers(_profile.copyWith(weightKg: 84.9));
    expect(store.weightLog.length, 3);
    expect(store.profileNow!.weightKg, 84.9);
  });

  test('the first answers are the first weigh-in', () async {
    final store = await _store();
    await store.saveAnswers(_profile);
    expect(store.latestWeight!.kg, 85);
  });

  test('the target is reached with a weigh-in', () async {
    final store = await _store();
    await store.saveUserProfile(_profile);
    expect(store.targetReached, isFalse);
    await store.setWeightPlan(_plan());
    expect(store.targetReached, isFalse);
    await store.logWeight(80.1);
    expect(store.targetReached, isFalse);
    await store.logWeight(79.9);
    expect(store.targetReached, isTrue);
    await store.setWeightPlan(store.weightPlan!.staying(_now));
    expect(store.targetReached, isFalse);
  });

  group('the adaptive goal', () {
    test('has nothing to say without a profile or a plan', () async {
      final store = await _store();
      expect(store.energyCheckAt(_now), isNull);
      expect(store.goalAdviceAt(_now), isNull);
      await store.saveUserProfile(_profile);
      expect(store.energyCheckAt(_now)!.isReady, isFalse);
      expect(store.goalAdviceAt(_now), isNull);
    });

    test('follows from the diary and the scale', () async {
      final store = await _store();
      await store.saveUserProfile(_profile);
      await store.setWeightPlan(_plan(), calories: 2050);
      // 2000 kcal and half a kilo a week off: 2000 + 0.5 * 7700 / 7 = 2550.
      await _fourWeeks(store, kcal: 2000, weeklyLoss: 0.5);

      final advice = store.goalAdviceAt(_now)!;
      expect(advice.check.kgPerWeek, closeTo(-0.5, 0.01));
      // Between the measurement and the formula (2738 at the last weight).
      expect(advice.check.maintenance, inInclusiveRange(2545, 2650));
      expect(advice.differs, isFalse);
      expect(advice.isDue, isFalse);
    });

    test('asks for another goal when the weight stays where it is', () async {
      final store = await _store();
      await store.saveUserProfile(_profile);
      await store.setWeightPlan(_plan(), calories: 2200);
      await _fourWeeks(store, kcal: 2200, weeklyLoss: 0);

      final advice = store.goalAdviceAt(_now)!;
      expect(advice.isDue, isTrue);
      final kcal = advice.calories!.kcal;
      expect(kcal, inInclusiveRange(1650, 1900));

      // Once answered, it is quiet for a week.
      await store.setWeightPlan(store.weightPlan!.checked(_now));
      expect(store.goalAdviceAt(_now)!.isDue, isFalse);
      expect(store.goalAdviceAt(_now)!.differs, isTrue);
      await store.setWeightPlan(
        store.weightPlan!.checked(_now),
        calories: kcal,
      );
      expect(store.goalAdviceAt(_now)!.differs, isFalse);
    });

    test('takes logged exercise out of what was eaten', () async {
      final store = await _store();
      await store.saveUserProfile(_profile);
      await store.setWeightPlan(_plan(), calories: 2200);
      await _fourWeeks(store, kcal: 2200, weeklyLoss: 0);
      final before = store.energyCheckAt(_now)!.maintenance!;
      for (var d = 27; d > 0; d--) {
        await store.logActivity(
          ActivityEntry(
            id: 'a$d',
            name: 'Walk',
            caloriesBurned: 200,
            durationMinutes: 40,
            loggedAt: _now.subtract(Duration(days: d)),
          ),
        );
      }
      expect(store.energyCheckAt(_now)!.maintenance, lessThan(before - 100));
    });

    test('says nothing about a diary with only lunches in it', () async {
      final store = await _store();
      await store.saveUserProfile(_profile);
      await store.setWeightPlan(_plan(), calories: 2200);
      await _fourWeeks(store, kcal: 800, weeklyLoss: 0);
      final advice = store.goalAdviceAt(_now)!;
      expect(advice.check.isReady, isFalse);
      expect(advice.check.mealDays, 0);
      expect(advice.calories, isNull);
      expect(advice.isDue, isFalse);
    });

    test('looks at the last six weeks only', () async {
      final store = await _store();
      await store.saveUserProfile(_profile);
      await _fourWeeks(store, kcal: 2200, weeklyLoss: 0);
      expect(
        store.energyCheckAt(_now.add(const Duration(days: 43)))!.mealDays,
        0,
      );
    });
  });
}
