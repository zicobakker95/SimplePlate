import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/models/user_profile.dart';
import 'package:simple_plate/models/weight_plan.dart';
import 'package:simple_plate/utils/weight_math.dart';

WeightPlan _plan(double from, double to) => WeightPlan(
  targetKg: to,
  startKg: from,
  startedAt: DateTime(2026, 12, 1, 9),
  weeklyKg: 0.5,
);

void main() {
  test('the direction follows from the two weights', () {
    expect(_plan(80, 74).direction, WeightGoal.lose);
    expect(_plan(80, 86).direction, WeightGoal.gain);
    // A few hundred grams is what a glass of water does.
    expect(_plan(80, 79.6).direction, WeightGoal.maintain);
    expect(_plan(80, 80).direction, WeightGoal.maintain);

    expect(_plan(80, 74).kgPerWeek, -0.5);
    expect(_plan(80, 86).kgPerWeek, 0.5);
    expect(_plan(80, 80).kgPerWeek, 0);
  });

  test('the target is reached at the weight or past it', () {
    expect(_plan(80, 74).isReachedAt(74.1), isFalse);
    expect(_plan(80, 74).isReachedAt(74), isTrue);
    expect(_plan(80, 74).isReachedAt(73.2), isTrue);
    expect(_plan(60, 65).isReachedAt(64.9), isFalse);
    expect(_plan(60, 65).isReachedAt(65.4), isTrue);
    // Staying somewhere has no end.
    expect(_plan(80, 80).isReachedAt(80), isFalse);
  });

  test('progress stays between the start and the target', () {
    expect(_plan(80, 74).progressAt(77), 0.5);
    expect(_plan(80, 74).progressAt(82), 0);
    expect(_plan(80, 74).progressAt(70), 1);
    expect(_plan(60, 65).progressAt(61), closeTo(0.2, 1e-9));
    expect(_plan(80, 80).progressAt(83), 1);
  });

  test('nobody loses more than 1% a week or gains more than half a kilo', () {
    List<double> kg(WeightGoal goal, double weight) =>
        WeightPlan.paces(goal, weight, WeightUnit.kg);
    expect(kg(WeightGoal.lose, 80), [0.25, 0.5, 0.75]);
    expect(kg(WeightGoal.lose, 60), [0.25, 0.5]);
    expect(kg(WeightGoal.lose, 45), [0.25]);
    expect(kg(WeightGoal.gain, 80), [0.25, 0.5]);
    // There is always one to choose.
    expect(kg(WeightGoal.lose, 22), [0.25]);
  });

  test('the paces are round in pounds for somebody who uses pounds', () {
    List<String> lb(WeightGoal goal) => [
      for (final pace in WeightPlan.paces(goal, 80, WeightUnit.lb))
        WeightUnit.lb.fromKg(pace).toStringAsFixed(2),
    ];
    expect(lb(WeightGoal.lose), ['0.50', '1.00', '1.50']);
    expect(lb(WeightGoal.gain), ['0.50', '1.00']);
  });

  test('staying starts a new plan at the target', () {
    final next = _plan(80, 74).staying(DateTime(2027, 3, 1));
    expect(next.direction, WeightGoal.maintain);
    expect(next.startKg, 74);
    expect(next.startedAt, DateTime(2027, 3, 1));
    expect(next.checkedAt, isNull);
  });

  group('stored', () {
    test('comes back the same', () {
      final plan = _plan(80, 74).checked(DateTime(2026, 12, 9, 8, 30));
      final read = WeightPlan.fromJson(plan.toJson());
      expect(read.toJson(), plan.toJson());
      expect(read.checkedAt, DateTime(2026, 12, 9, 8, 30));
      expect(WeightPlan.fromJson(_plan(80, 74).toJson()).checkedAt, isNull);
    });

    test('is refused with numbers nobody has', () {
      for (final (key, value) in [
        ('targetKg', 7.4),
        ('startKg', 8000),
        ('weeklyKg', 0),
        ('weeklyKg', -0.5),
        ('startedAt', 'yesterday'),
        ('targetKg', 'less'),
      ]) {
        final json = {..._plan(80, 74).toJson(), key: value};
        expect(
          () => WeightPlan.fromJson(json),
          throwsA(anything),
          reason: '$key: $value',
        );
      }
    });
  });
}
