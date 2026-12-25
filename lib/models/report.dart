import 'food_entry.dart';
import 'nutrient_facts.dart';

/// How far back a [Report] looks. Every period ends yesterday: today isn't
/// over yet, and half a day would pull every average down.
enum ReportPeriod { month, quarter, year }

/// One bar in the chart of a [Report].
class ReportBar {
  const ReportBar({required this.from, required this.to, this.calories});

  /// The first and the last day of the bar.
  final DateTime from, to;

  /// The average of its days with food, or null when it has none.
  final double? calories;
}

/// A food in the list of what somebody eats most.
class ReportFood {
  const ReportFood({
    required this.name,
    required this.brand,
    required this.times,
    required this.calories,
  });

  final String name, brand;
  final int times;

  /// Of all those times together.
  final double calories;
}

/// What the diary says about a longer period: averages per day, how the
/// calories are spread over meals and weekdays, and the usual foods.
///
/// Only days with food in the diary count. A day somebody forgot to log is
/// not a day without food.
class Report {
  Report._({
    required this.period,
    required this.from,
    required this.to,
    required this.days,
    required this.bars,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.previousCalories,
    required this.meals,
    required this.weekdays,
    required this.foods,
    required this.nutrients,
    required List<double> dayCalories,
  }) : _dayCalories = dayCalories;

  factory Report.of(
    Iterable<FoodEntry> entries, {
    required ReportPeriod period,
    required DateTime now,
  }) {
    final from = _start(period, now);
    final to = DateTime(now.year, now.month, now.day - 1);
    final before = _startOfPrevious(period, from);

    final byDay = <DateTime, List<FoodEntry>>{};
    final earlier = <DateTime, double>{};
    for (final e in entries) {
      final t = e.loggedAt;
      final day = DateTime(t.year, t.month, t.day);
      if (day.isAfter(to) || day.isBefore(before)) continue;
      if (day.isBefore(from)) {
        earlier[day] = (earlier[day] ?? 0) + e.calories;
      } else {
        (byDay[day] ??= []).add(e);
      }
    }
    // Water and black coffee alone don't make a day with food.
    byDay.removeWhere((_, list) => _sum(list, (e) => e.calories) <= 0);
    earlier.removeWhere((_, calories) => calories <= 0);

    final calories = {
      for (final MapEntry(key: day, value: list) in byDay.entries)
        day: _sum(list, (e) => e.calories),
    };
    final all = [for (final list in byDay.values) ...list];
    double perDay(double Function(FoodEntry e) of) =>
        byDay.isEmpty ? 0 : _sum(all, of) / byDay.length;

    return Report._(
      period: period,
      from: from,
      to: to,
      days: byDay.length,
      dayCalories: calories.values.toList(),
      bars: [
        for (final (first, last) in _spans(period, from, to))
          ReportBar(
            from: first,
            to: last,
            calories: _average([
              for (final MapEntry(key: day, value: kcal) in calories.entries)
                if (!day.isBefore(first) && !day.isAfter(last)) kcal,
            ]),
          ),
      ],
      calories: perDay((e) => e.calories),
      protein: perDay((e) => e.protein),
      carbs: perDay((e) => e.carbs),
      fat: perDay((e) => e.fat),
      previousCalories: earlier.length < minDays
          ? null
          : _average(earlier.values),
      meals: {
        for (final meal in MealType.values)
          meal: perDay((e) => e.meal == meal ? e.calories : 0),
      },
      weekdays: {
        for (var day = DateTime.monday; day <= DateTime.sunday; day++)
          day: _average([
            for (final MapEntry(key: date, value: kcal) in calories.entries)
              if (date.weekday == day) kcal,
          ]),
      },
      foods: _foods(all),
      nutrients: {
        for (final n in Nutrient.values)
          n: _perDay(
            NutrientTotal.of(all, n),
            // Foods logged before the app kept these state none: a day of only
            // such foods is unknown, not a day without fibre.
            byDay.values
                .where((list) => list.any((e) => e.gramsOf(n) != null))
                .length,
          ),
      },
    );
  }

  /// From how many days on an average says something.
  static const minDays = 3;

  /// How many foods [foods] lists.
  static const _topFoods = 5;

  final ReportPeriod period;

  /// The first and the last day of the period.
  final DateTime from, to;

  /// How many of those days have food.
  final int days;

  /// The period in time order: days, weeks or months.
  final List<ReportBar> bars;

  /// The averages of a day with food.
  final double calories, protein, carbs, fat;

  /// The same average in the period before, or null when that has too few days.
  final double? previousCalories;

  /// The calories of each meal in an average day.
  final Map<MealType, double> meals;

  /// The average of each weekday, 1 being Monday. Null without such a day.
  final Map<int, double?> weekdays;

  /// What was logged most often, the most often first.
  final List<ReportFood> foods;

  /// What an average day held of each, as far as the foods say. Only over the
  /// days with a food that states it.
  final Map<Nutrient, NutrientTotal> nutrients;

  final List<double> _dayCalories;

  bool get hasEnough => days >= minDays;

  /// How many days were about [goal] calories, by the rule the days in the
  /// history are coloured by.
  int daysOnGoal(num goal) =>
      _dayCalories.where((kcal) => isOnGoal(kcal, goal)).length;

  /// Whether a day of [calories] fits [goal].
  static bool isOnGoal(double calories, num goal) =>
      calories >= goal * 0.85 && calories <= goal * 1.1;

  // Calendar days everywhere, not steps of 24 hours: those skip or repeat a
  // day around the clock change.

  static DateTime _start(ReportPeriod period, DateTime now) => switch (period) {
    ReportPeriod.month => DateTime(now.year, now.month, now.day - 30),
    ReportPeriod.quarter => DateTime(now.year, now.month, now.day - _weeks * 7),
    ReportPeriod.year => _yearBefore(now),
  };

  /// Three months in whole weeks.
  static const _weeks = 13;

  /// The first day of the month eleven months before that of yesterday, so
  /// that a year has twelve bars.
  static DateTime _yearBefore(DateTime now) {
    final to = DateTime(now.year, now.month, now.day - 1);
    return DateTime(to.year, to.month - 11);
  }

  static DateTime _startOfPrevious(ReportPeriod period, DateTime from) =>
      switch (period) {
        ReportPeriod.month => DateTime(from.year, from.month, from.day - 30),
        ReportPeriod.quarter => DateTime(
          from.year,
          from.month,
          from.day - _weeks * 7,
        ),
        ReportPeriod.year => DateTime(from.year - 1, from.month),
      };

  static List<(DateTime, DateTime)> _spans(
    ReportPeriod period,
    DateTime from,
    DateTime to,
  ) {
    DateTime day(int n) => DateTime(from.year, from.month, from.day + n);
    return switch (period) {
      ReportPeriod.month => [for (var i = 0; i < 30; i++) (day(i), day(i))],
      ReportPeriod.quarter => [
        for (var i = 0; i < _weeks; i++) (day(i * 7), day(i * 7 + 6)),
      ],
      ReportPeriod.year => [
        for (var i = 0; i < 12; i++)
          (
            DateTime(from.year, from.month + i),
            i == 11 ? to : DateTime(from.year, from.month + i + 1, 0),
          ),
      ],
    };
  }

  static List<ReportFood> _foods(List<FoodEntry> entries) {
    final byFood = <String, List<FoodEntry>>{};
    for (final e in entries) {
      // Loose calories are no food.
      if (e.foodItemId.startsWith('quick-')) continue;
      (byFood[e.foodItemId] ??= []).add(e);
    }
    final lists = byFood.values.toList()
      ..sort((a, b) {
        if (a.length != b.length) return b.length - a.length;
        return _sum(b, (e) => e.calories).compareTo(_sum(a, (e) => e.calories));
      });
    // A food can be renamed: the last time says what it is called now.
    FoodEntry newest(List<FoodEntry> list) =>
        list.reduce((a, b) => b.loggedAt.isAfter(a.loggedAt) ? b : a);
    return [
      for (final list in lists.take(_topFoods))
        ReportFood(
          name: newest(list).foodName,
          brand: newest(list).foodBrand,
          times: list.length,
          calories: _sum(list, (e) => e.calories),
        ),
    ];
  }

  static NutrientTotal _perDay(NutrientTotal total, int days) => NutrientTotal(
    grams: days == 0 ? 0 : total.grams / days,
    known: total.known,
    foods: total.foods,
  );

  static double _sum(
    Iterable<FoodEntry> entries,
    double Function(FoodEntry e) of,
  ) => entries.fold(0, (s, e) => s + of(e));

  static double? _average(Iterable<double> values) =>
      values.isEmpty ? null : values.fold(0.0, (s, v) => s + v) / values.length;
}
