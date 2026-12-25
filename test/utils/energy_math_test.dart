// Every number here is worked out by hand in the comment next to it.
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/user_profile.dart';
import 'package:simple_plate/models/weight_entry.dart';
import 'package:simple_plate/models/weight_plan.dart';
import 'package:simple_plate/utils/energy_math.dart';

/// Uses 10 × 80 + 6.25 × 180 − 5 × 30 + 5 = 1780, × 1.55 = 2759 a day.
const _man = UserProfile(
  age: 30,
  sex: BiologicalSex.male,
  heightCm: 180,
  weightKg: 80,
  activityLevel: ActivityLevel.moderate,
  weightGoal: WeightGoal.lose,
);

/// Uses 10 × 60 + 6.25 × 160 − 5 × 45 − 161 = 1214, × 1.2 = 1456.8 a day.
const _woman = UserProfile(
  age: 45,
  sex: BiologicalSex.female,
  heightCm: 160,
  weightKg: 60,
  activityLevel: ActivityLevel.sedentary,
  weightGoal: WeightGoal.lose,
);

final _now = DateTime(2026, 6, 29, 14);

DateTime _day(int ago, [DateTime? now]) {
  final d = now ?? _now;
  return DateTime(d.year, d.month, d.day - ago);
}

/// [kcal] on each of the last [days] days, not today.
Map<DateTime, double> _each(double kcal, {int days = 28, DateTime? now}) => {
  for (var ago = 1; ago <= days; ago++) _day(ago, now): kcal,
};

/// A day of [kcal] in three meals.
DayMeals _meals(double kcal) => {
  MealType.breakfast: kcal * 0.25,
  MealType.lunch: kcal * 0.35,
  MealType.dinner: kcal * 0.4,
};

/// The same, eaten in three meals a day.
Map<DateTime, DayMeals> _eating(double kcal, {int days = 28, DateTime? now}) =>
    _each(kcal, days: days, now: now).map((day, k) => MapEntry(day, _meals(k)));

/// [day] without one of its meals.
DayMeals _without(MealType meal, DayMeals day) => {...day}..remove(meal);

List<WeightEntry> _weighing(Map<int, double> kgAgo, {DateTime? now}) => [
  for (final MapEntry(key: ago, value: kg) in kgAgo.entries)
    WeightEntry(
      id: '$ago',
      kg: kg,
      loggedAt: _day(ago, now).add(const Duration(hours: 7)),
    ),
];

/// Every morning, half a kilo a week less.
List<WeightEntry> _losing({DateTime? now}) => _weighing({
  for (var ago = 0; ago <= 28; ago++) ago: 80 + ago * 0.5 / 7,
}, now: now);

EnergyCheck _check(
  List<WeightEntry> weightLog,
  Map<DateTime, DayMeals> eaten, {
  Map<DateTime, double> burned = const {},
  double formula = 2000,
  double resting = 1450,
  DateTime? now,
}) => energyCheck(
  weightLog: weightLog,
  eaten: eaten,
  burned: burned,
  formula: formula,
  resting: resting,
  now: now ?? _now,
);

void main() {
  group('planCalories', () {
    PlanCalories calories(UserProfile who, double kgPerWeek) =>
        planCalories(who, maintenance: who.tdee, kgPerWeek: kgPerWeek);

    test('takes 550 kcal a day off for half a kilo a week', () {
      final less = calories(_man, -0.5); // 2759 − 0.5 × 7700 / 7
      expect(less.kcal, 2210);
      expect(less.kgPerWeek, -0.5);
      expect(less.limited, isFalse);
      expect(calories(_man, 0.25).kcal, 3030); // 2759 + 275 = 3034
      expect(calories(_man, 0).kcal, 2760);
    });

    test('stops at the lower limit and says how fast it still goes', () {
      final least = calories(_woman, -0.5); // 1456.8 − 550 = 907
      expect(least.kcal, 1200);
      expect(least.limited, isTrue);
      // (1200 − 1456.8) × 7 / 7700
      expect(least.kgPerWeek, closeTo(-0.2335, 0.0001));
    });

    test('never takes anything off for a child or an underweight person', () {
      const child = UserProfile(
        age: 15,
        sex: BiologicalSex.male,
        heightCm: 170,
        weightKg: 75,
        activityLevel: ActivityLevel.light,
        weightGoal: WeightGoal.lose,
      );
      const thin = UserProfile(
        age: 30,
        sex: BiologicalSex.female,
        heightCm: 170,
        weightKg: 50,
        activityLevel: ActivityLevel.light,
        weightGoal: WeightGoal.lose,
      );
      for (final who in [child, thin]) {
        final calories = planCalories(
          who,
          maintenance: who.tdee,
          kgPerWeek: -0.5,
        );
        expect(calories.kcal, closeTo(who.tdee, 5));
        expect(calories.limited, isTrue);
        expect(
          dayOfArrival(
            fromKg: who.weightKg,
            toKg: who.weightKg - 5,
            kgPerWeek: calories.kgPerWeek,
            from: _now,
          ),
          isNull,
        );
      }
    });

    test('never tells a small person to eat more in order to lose weight', () {
      // 10 × 45 + 6.25 × 150 − 5 × 70 − 161 = 876.5, × 1.2 = 1052 a day.
      const small = UserProfile(
        age: 70,
        sex: BiologicalSex.female,
        heightCm: 150,
        weightKg: 45,
        activityLevel: ActivityLevel.sedentary,
        weightGoal: WeightGoal.lose,
      );
      final calories = planCalories(
        small,
        maintenance: small.tdee,
        kgPerWeek: -0.25,
      );
      expect(calories.kcal, 1200);
      expect(calories.limited, isTrue);
      expect(calories.kgPerWeek, 0);
    });
  });

  test('the lowest healthy weight is a BMI of 18.5', () {
    expect(lowestHealthyKg(180), closeTo(59.94, 0.001)); // 18.5 × 1.8²
  });

  test('the day of arrival', () {
    DateTime? day(double from, double to, double perWeek) => dayOfArrival(
      fromKg: from,
      toKg: to,
      kgPerWeek: perWeek,
      from: DateTime(2026, 12, 25, 22),
    );
    expect(day(80, 75, -0.5), DateTime(2027, 3, 5)); // 70 days
    expect(day(60, 61, 0.25), DateTime(2027, 1, 22)); // 28 days
    expect(day(80, 75, 0), isNull);
    expect(day(80, 75, 0.5), isNull);
    expect(day(80, 40, -0.25), isNull); // three years and a bit
  });

  group('energyCheck', () {
    test('measures what somebody uses from meals and weight', () {
      // Eating 1700 and losing half a kilo a week means using 1700 + 550.
      // 29 weigh-ins spread 2 × (1² + … + 14²) = 2030 around the middle, so
      // the line is off by 0.6 × 7700 / √2030 = 102.5 kcal and gets
      // 250² / (250² + 102.5²) = 85.6% of the say: 2000 + 0.856 × 250.
      final check = _check(_losing(), _eating(1700));
      expect(check.isReady, isTrue);
      expect(check.maintenance, closeTo(2214, 1));
      expect(check.kgPerWeek, closeTo(-0.5, 1e-6));
      expect(check.mealDays, 28);
      expect(check.weighDays, 29);
    });

    test('says the same when the clock has changed in between', () {
      for (final now in [DateTime(2026, 4, 9, 9), DateTime(2026, 11, 8, 9)]) {
        final check = _check(
          _losing(now: now),
          _eating(1700, now: now),
          now: now,
        );
        expect(check.maintenance, closeTo(2214, 1), reason: '$now');
        expect(check.mealDays, 28);
      }
    });

    test('believes a few weigh-ins only a little', () {
      // A kilo less than two weeks ago, mostly water. Around the mean day
      // the spread is 110.75: 250² / (250² + 439²) = 24.5% of the say.
      final check = _check(
        _weighing({14: 80, 9: 80, 4: 80, 0: 79}),
        _eating(2000),
      );
      final slope = check.kgPerWeek! / 7;
      expect(slope, closeTo(-6.75 / 110.75, 1e-6));
      expect(check.maintenance, closeTo(2000 + 0.2449 * 469.3, 1));
    });

    test('believes a diary with gaps less than a full one', () {
      final full = _check(_losing(), _eating(1700));
      final gaps = _check(_losing(), {
        for (final MapEntry(:key, :value) in _eating(1700).entries)
          if (key.day.isEven) key: value,
      });
      expect(gaps.mealDays, 14);
      expect(
        gaps.maintenance! - 2000,
        closeTo((full.maintenance! - 2000) / 2, 1),
      );
    });

    test('takes the exercise off that somebody logged', () {
      final check = _check(_losing(), _eating(2000), burned: _each(300));
      expect(check.maintenance, closeTo(2214, 1));
    });

    test('leaves out today and the days with half a diary', () {
      final eaten = _eating(1700)
        ..[_day(0)] = _meals(400)
        ..[_day(3)] = _meals(300)
        ..[_day(9)] = _meals(0);
      final check = _check(_losing(), eaten);
      expect(check.mealDays, 26);
      // 26 of 28 days: 0.856 × 26 / 28 of the 250 kcal.
      expect(check.maintenance, closeTo(2198.7, 1));
    });

    test('takes one weight a day, the average', () {
      final twice = [
        for (final w in _losing()) ...[
          WeightEntry(id: '${w.id}a', kg: w.kg - 0.4, loggedAt: w.loggedAt),
          WeightEntry(
            id: '${w.id}b',
            kg: w.kg + 0.4,
            loggedAt: w.loggedAt.add(const Duration(hours: 6)),
          ),
        ],
      ];
      final check = _check(twice, _eating(1700));
      expect(check.weighDays, 29);
      expect(check.maintenance, closeTo(2214, 1));
    });

    group('with meals missing from the diary', () {
      final flat = _weighing({for (var ago = 0; ago <= 28; ago++) ago: 80});

      test('says nothing about a day of one meal', () {
        for (final meal in MealType.values) {
          final check = _check(flat, {
            for (final day in _each(900).keys) day: {meal: 900},
          });
          expect(check.isReady, isFalse, reason: meal.name);
          expect(check.mealDays, 0, reason: meal.name);
          expect(check.mealsMissing, isFalse, reason: meal.name);
        }
      });

      test('but takes one meal that is enough for a day', () {
        final check = _check(flat, {
          for (final day in _each(2000).keys) day: {MealType.dinner: 2000},
        });
        expect(check.mealDays, 28);
        expect(check.maintenance, closeTo(2000, 1));
      });

      test('leaves the days out on which a meal was forgotten', () {
        // Eating 2000 and staying at 80 kg is using 2000. A forgotten dinner
        // (800) every third day would make that 1733 on paper.
        for (final meal in [
          MealType.breakfast,
          MealType.lunch,
          MealType.dinner,
        ]) {
          final check = _check(flat, {
            for (final (i, day) in _each(2000).keys.indexed)
              day: i % 3 == 0 ? _without(meal, _meals(2000)) : _meals(2000),
          });
          // Without breakfast there is still 1500, but that is less than
          // three quarters of 2000 only for lunch and dinner.
          final breakfast = meal == MealType.breakfast;
          expect(check.mealDays, breakfast ? 28 : 18, reason: meal.name);
          expect(
            check.maintenance,
            breakfast ? inInclusiveRange(1800, 1900) : closeTo(2000, 1),
            reason: meal.name,
          );
        }
      });

      test('knows that somebody never has breakfast', () {
        final check = _check(flat, {
          for (final day in _each(2000).keys)
            day: {MealType.lunch: 900, MealType.dinner: 1100},
        });
        expect(check.mealDays, 28);
        expect(check.maintenance, closeTo(2000, 1));
      });

      test('gives no number below what a body needs at rest', () {
        // Full days on paper, but nobody who rests at 1450 lives on 1400.
        final check = _check(flat, _eating(1400));
        expect(check.isReady, isFalse);
        expect(check.mealsMissing, isTrue);
        expect(check.kgPerWeek, isNull);
        expect(check.mealDays, 28);
        expect(_check(flat, _eating(1460)).isReady, isTrue);
        // Losing weight on it is something else.
        expect(_check(_losing(), _eating(1400)).isReady, isTrue);
      });

      test('nor one far above it', () {
        // 1.6 × 2000 is as far as it goes: 2000 + 0.856 × 1200.
        final check = _check(flat, _eating(6000));
        expect(check.maintenance, closeTo(3027, 1));
      });
    });

    test('waits for ten days of meals, four weights and two weeks', () {
      final weights = _losing();
      expect(_check(weights, _eating(1700, days: 9)).isReady, isFalse);
      expect(_check(weights, _eating(1700, days: 10)).isReady, isTrue);

      final eaten = _eating(1700);
      expect(_check(_weighing({14: 80, 7: 80, 0: 79}), eaten).isReady, isFalse);
      expect(
        _check(_weighing({13: 80, 9: 80, 5: 80, 0: 79}), eaten).isReady,
        isFalse,
      );
      expect(
        _check(_weighing({14: 80, 9: 80, 5: 80, 0: 79}), eaten).isReady,
        isTrue,
      );
    });

    test('only looks at the last six weeks', () {
      final old = {for (var ago = 43; ago < 80; ago++) ago: 95.0};
      expect(_check(_weighing(old), _eating(1700)).weighDays, 0);
      final check = _check([..._losing(), ..._weighing(old)], _eating(1700));
      expect(check.maintenance, closeTo(2214, 1));
    });

    test('has nothing to say on a new phone', () {
      final check = _check(const [], const {});
      expect(check.isReady, isFalse);
      expect([check.mealDays, check.weighDays], [0, 0]);
    });
  });

  group('GoalAdvice', () {
    GoalAdvice advice({
      required double? maintenance,
      required int goal,
      DateTime? now,
      DateTime? checkedAt,
    }) => GoalAdvice(
      plan: WeightPlan(
        targetKg: 74,
        startKg: 80,
        startedAt: DateTime(2026, 6, 1, 20),
        weeklyKg: 0.5,
        checkedAt: checkedAt,
      ),
      profile: _man,
      check: EnergyCheck(
        mealDays: 20,
        weighDays: 9,
        maintenance: maintenance,
        kgPerWeek: maintenance == null ? null : -0.3,
      ),
      goal: goal,
      now: now ?? DateTime(2026, 6, 8, 7),
    );

    test('is due a week after the start, from the morning on', () {
      final due = advice(maintenance: 2600, goal: 2210); // 2600 − 550
      expect(due.calories!.kcal, 2050);
      expect(due.nextCheck, DateTime(2026, 6, 8));
      expect(due.isDue, isTrue);
      final early = advice(
        maintenance: 2600,
        goal: 2210,
        now: DateTime(2026, 6, 7, 23),
      );
      expect(early.isDue, isFalse);
      expect(early.differs, isTrue);
    });

    test('is due a week after the last answer', () {
      final answered = advice(
        maintenance: 2600,
        goal: 2210,
        checkedAt: DateTime(2026, 6, 8, 7),
        now: DateTime(2026, 6, 14, 12),
      );
      expect(answered.isDue, isFalse);
      expect(answered.nextCheck, DateTime(2026, 6, 15));
    });

    test('leaves a goal that is close enough alone', () {
      expect(advice(maintenance: 2600, goal: 2149).isDue, isFalse);
      expect(advice(maintenance: 2600, goal: 2150).isDue, isTrue);
      expect(advice(maintenance: 2600, goal: 1951).isDue, isFalse);
      expect(advice(maintenance: 2600, goal: 1950).isDue, isTrue);
    });

    test('waits for enough data', () {
      final waiting = advice(maintenance: null, goal: 2210);
      expect(waiting.calories, isNull);
      expect(waiting.isDue, isFalse);
    });
  });
}
