import 'dart:math' as math;

import '../models/user_profile.dart';
import '../models/weight_entry.dart';
import '../models/weight_plan.dart';

/// Calories in a kilogram of body weight, the usual rule of thumb.
const kcalPerKg = 7700.0;

/// The lowest weight that still counts as healthy at [heightCm] (BMI 18.5).
double lowestHealthyKg(double heightCm) => 18.5 * math.pow(heightCm / 100, 2);

/// What to eat a day for a plan.
class PlanCalories {
  const PlanCalories(this.kcal, this.kgPerWeek, {required this.limited});

  final int kcal;

  /// What eating [kcal] does to the weight: less than the plan asked for
  /// when [limited].
  final double kgPerWeek;

  /// Whether eating little enough for the plan would be too little.
  final bool limited;
}

/// The calories for changing [kgPerWeek], for somebody who uses
/// [maintenance] a day. [profile] sets the lower limit.
PlanCalories planCalories(
  UserProfile profile, {
  required double maintenance,
  required double kgPerWeek,
}) {
  final change = kgPerWeek * kcalPerKg / 7;
  final kcal = (profile.caloriesFor(maintenance, change) / 10).round() * 10;
  // Rounding alone moves it by 5.
  final limited = change < 0 && kcal > maintenance + change + 5;
  return PlanCalories(
    kcal,
    limited ? math.min(0, (kcal - maintenance) * 7 / kcalPerKg) : kgPerWeek,
    limited: limited,
  );
}

/// The day somebody going [kgPerWeek] gets from [fromKg] to [toKg]. Null when
/// they don't: standing still, going the other way, or more than three years
/// away, which is no date to give anybody.
DateTime? dayOfArrival({
  required double fromKg,
  required double toKg,
  required double kgPerWeek,
  required DateTime from,
}) {
  if (kgPerWeek == 0) return null;
  final days = (toKg - fromKg) / kgPerWeek * 7;
  if (!days.isFinite || days < 0 || days > 3 * 365) return null;
  return DateTime(from.year, from.month, from.day + days.ceil());
}

/// What the diary and the scale say together about how much somebody uses.
class EnergyCheck {
  const EnergyCheck({
    required this.mealDays,
    required this.weighDays,
    this.maintenance,
    this.kgPerWeek,
  });

  static const windowDays = 28;
  static const neededMealDays = 10;
  static const neededWeighDays = 4;
  static const neededSpanDays = 14;

  /// Days with a full diary and days with a weight, in the last four weeks.
  final int mealDays, weighDays;

  /// Calories somebody uses a day, without the exercise they log. Null while
  /// there is too little to go on.
  final double? maintenance;

  /// Which way the weight really goes. Null together with [maintenance].
  final double? kgPerWeek;

  bool get isReady => maintenance != null;
}

/// Works out what somebody really uses a day from the last four weeks: what
/// they ate, minus what went into (or came out of) their body weight.
///
/// [eaten] and [burned] hold the calories per day, keyed by midnight.
/// [formula] is what the calculator says they use. A few weigh-ins say little,
/// because a body holds more water one day than the next, so the result stays
/// near the formula at first and moves to the measured number as more comes in.
EnergyCheck energyCheck({
  required List<WeightEntry> weightLog,
  required Map<DateTime, double> eaten,
  required Map<DateTime, double> burned,
  required double formula,
  required DateTime now,
}) {
  final today = DateTime(now.year, now.month, now.day);
  // Whole days since the start of the window. Rounded, because a day on which
  // the clock changes has 23 or 25 hours.
  final first = DateTime(now.year, now.month, now.day - EnergyCheck.windowDays);
  int dayOf(DateTime t) =>
      (DateTime(t.year, t.month, t.day).difference(first).inHours / 24).round();

  // One weight a day: the average of what was logged.
  final perDay = <int, List<double>>{};
  for (final w in weightLog) {
    final day = dayOf(w.loggedAt);
    if (day >= 0 && !w.loggedAt.isAfter(now)) (perDay[day] ??= []).add(w.kg);
  }
  final weights = {
    for (final MapEntry(key: day, value: kgs) in perDay.entries)
      day: kgs.reduce((a, b) => a + b) / kgs.length,
  };

  // Today isn't over, and a day with only a breakfast in it says nothing
  // about how much somebody eats.
  final logged = {
    for (final MapEntry(key: day, value: kcal) in eaten.entries)
      if (kcal > 0 && !day.isBefore(first) && day.isBefore(today)) day: kcal,
  };
  final sorted = logged.values.toList()..sort();
  final usual = sorted.isEmpty ? 0.0 : sorted[sorted.length ~/ 2];
  final full = [
    for (final MapEntry(key: day, value: kcal) in logged.entries)
      if (kcal >= usual / 2) (day: dayOf(day), kcal: kcal - (burned[day] ?? 0)),
  ];

  EnergyCheck result([double? maintenance, double? kgPerWeek]) => EnergyCheck(
    mealDays: full.length,
    weighDays: weights.length,
    maintenance: maintenance,
    kgPerWeek: kgPerWeek,
  );

  if (weights.length < EnergyCheck.neededWeighDays) return result();
  final from = weights.keys.reduce(math.min);
  final to = weights.keys.reduce(math.max);
  final span = to - from;
  final meals = full.where((d) => d.day >= from && d.day < to).toList();
  if (span < EnergyCheck.neededSpanDays ||
      meals.length < EnergyCheck.neededMealDays) {
    return result();
  }

  // The straight line through the weights.
  final meanDay = weights.keys.reduce((a, b) => a + b) / weights.length;
  final meanKg = weights.values.reduce((a, b) => a + b) / weights.length;
  var spread = 0.0, along = 0.0;
  for (final MapEntry(key: day, value: kg) in weights.entries) {
    spread += math.pow(day - meanDay, 2);
    along += (day - meanDay) * (kg - meanKg);
  }
  final kgPerDay = along / spread;

  final ate = meals.map((d) => d.kcal).reduce((a, b) => a + b) / meals.length;
  final measured = (ate - kgPerDay * kcalPerKg).clamp(
    formula * 0.6,
    formula * 1.6,
  );

  // How far off each of the two may be: the formula by some 250 kcal, and the
  // line by what 0.6 kg of coming and going water does to it. Days without a
  // diary count against the measurement as well.
  const formulaError = 250.0, scaleError = 0.6 * kcalPerKg;
  final lineError = scaleError / math.sqrt(spread);
  final trust =
      formulaError *
      formulaError /
      (formulaError * formulaError + lineError * lineError) *
      (meals.length / span).clamp(0.0, 1.0);

  return result(formula + (measured - formula) * trust, kgPerDay * 7);
}

/// What an [EnergyCheck] means for the daily goal of somebody with a plan.
class GoalAdvice {
  GoalAdvice({
    required WeightPlan plan,
    required UserProfile profile,
    required this.check,
    required int goal,
    required DateTime now,
  }) : calories = check.isReady
           ? planCalories(
               profile,
               maintenance: check.maintenance!,
               kgPerWeek: plan.kgPerWeek,
             )
           : null,
       nextCheck = _weekAfter(plan.checkedAt ?? plan.startedAt) {
    final kcal = calories?.kcal;
    differs = kcal != null && (kcal - goal).abs() >= _worthIt;
    isDue = differs && !now.isBefore(nextCheck);
  }

  /// A smaller difference than this is lost in the weighing of the food.
  static const _worthIt = 50;

  final EnergyCheck check;

  /// What to eat now to stay on the plan. Null while [check] isn't ready.
  final PlanCalories? calories;

  /// The day of the next look at it: a week after the last one.
  final DateTime nextCheck;

  /// Whether the daily goal is far enough from [calories] to change it.
  late final bool differs;

  /// Whether it is time to say so.
  late final bool isDue;

  static DateTime _weekAfter(DateTime t) =>
      DateTime(t.year, t.month, t.day + 7);
}
