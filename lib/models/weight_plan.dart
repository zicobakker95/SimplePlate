import '../utils/weight_math.dart';
import 'user_profile.dart';

/// The weight somebody wants to reach, or to stay at.
class WeightPlan {
  const WeightPlan({
    required this.targetKg,
    required this.startKg,
    required this.startedAt,
    required this.weeklyKg,
    this.checkedAt,
  });

  final double targetKg;

  /// The weight when the plan was made.
  final double startKg;
  final DateTime startedAt;

  /// How much the weight should change in a week. Always positive.
  final double weeklyKg;

  /// When the daily goal was last compared with the real results and the
  /// user answered. Null before the first time.
  final DateTime? checkedAt;

  /// Closer to the target than this, a plan is about staying there: a body
  /// moves this much from one day to the next by itself.
  static const _sameKg = 0.5;

  static WeightGoal directionBetween(double fromKg, double toKg) =>
      (toKg - fromKg).abs() < _sameKg
      ? WeightGoal.maintain
      : toKg < fromKg
      ? WeightGoal.lose
      : WeightGoal.gain;

  WeightGoal get direction => directionBetween(startKg, targetKg);

  /// [weeklyKg] with its direction: negative for losing.
  double get kgPerWeek => switch (direction) {
    WeightGoal.lose => -weeklyKg,
    WeightGoal.maintain => 0,
    WeightGoal.gain => weeklyKg,
  };

  /// The paces to choose from for someone of [kg], slowest first and round in
  /// their own [unit]. Losing goes at most 1% of the body weight a week, and
  /// gaining at most half a kilo, because more than that is mostly fat.
  static List<double> paces(WeightGoal direction, double kg, WeightUnit unit) {
    final steps = unit == WeightUnit.kg
        ? const [0.25, 0.5, 0.75]
        : [
            for (final lb in const [0.5, 1.0, 1.5]) unit.toKg(lb),
          ];
    final most = direction == WeightGoal.gain ? 0.5 : kg / 100;
    return [
      for (final step in steps)
        if (step == steps.first || step <= most) step,
    ];
  }

  /// Whether [kg] is at the target or past it.
  bool isReachedAt(double kg) => switch (direction) {
    WeightGoal.lose => kg <= targetKg,
    WeightGoal.maintain => false,
    WeightGoal.gain => kg >= targetKg,
  };

  /// How far [kg] is along the way, from 0 to 1.
  double progressAt(double kg) => direction == WeightGoal.maintain
      ? 1
      : ((kg - startKg) / (targetKg - startKg)).clamp(0.0, 1.0);

  WeightPlan checked(DateTime at) => WeightPlan(
    targetKg: targetKg,
    startKg: startKg,
    startedAt: startedAt,
    weeklyKg: weeklyKg,
    checkedAt: at,
  );

  /// The plan that follows a reached target: staying there.
  WeightPlan staying(DateTime now) => WeightPlan(
    targetKg: targetKg,
    startKg: targetKg,
    startedAt: now,
    weeklyKg: weeklyKg,
  );

  Map<String, dynamic> toJson() => {
    'targetKg': targetKg,
    'startKg': startKg,
    'startedAt': startedAt.toIso8601String(),
    'weeklyKg': weeklyKg,
    'checkedAt': ?checkedAt?.toIso8601String(),
  };

  /// Throws on a plan nobody can have: a file is where it may come from.
  factory WeightPlan.fromJson(Map<String, dynamic> j) {
    double kg(String key, double min, double max) {
      final value = (j[key] as num).toDouble();
      if (value < min || value > max) throw FormatException('$key: $value');
      return value;
    }

    return WeightPlan(
      targetKg: kg('targetKg', 20, 500),
      startKg: kg('startKg', 20, 500),
      startedAt: DateTime.parse(j['startedAt'] as String),
      weeklyKg: kg('weeklyKg', 0.1, 1),
      checkedAt: DateTime.tryParse('${j['checkedAt']}'),
    );
  }
}
