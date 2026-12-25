// The report over 30 days, 3 months or a year: which days count, the bars, the
// averages and the usual foods.
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/nutrient_facts.dart';
import 'package:simple_plate/models/report.dart';

/// [kcal] of [food] on a day, as 100 g.
FoodEntry _log(
  DateTime day,
  double kcal, {
  String food = 'rice',
  String? id,
  MealType meal = MealType.lunch,
  int hour = 12,
  NutrientFacts? facts,
}) => FoodEntry(
  id: '$day-$hour-$food-$kcal',
  foodItemId: id ?? food,
  foodName: food,
  servingGrams: 100,
  caloriesPer100: kcal,
  proteinPer100: 10,
  carbsPer100: 20,
  fatPer100: 5,
  meal: meal,
  loggedAt: DateTime(day.year, day.month, day.day, hour),
  facts: facts,
);

void main() {
  final now = DateTime(2026, 12, 25, 9, 30);
  DateTime ago(int days) => DateTime(now.year, now.month, now.day - days);
  Report month(List<FoodEntry> entries) =>
      Report.of(entries, period: ReportPeriod.month, now: now);

  group('which days count', () {
    test('30 days end yesterday, and today is left out', () {
      final report = month([
        _log(ago(0), 100),
        _log(ago(1), 2000, hour: 23),
        _log(ago(30), 1000, hour: 0),
        _log(ago(31), 9000),
      ]);
      expect(report.from, ago(30));
      expect(report.to, ago(1));
      expect(report.days, 2);
      expect(report.calories, 1500);
      expect(report.hasEnough, isFalse);
    });

    test('days without food pull nothing down', () {
      final report = month([
        for (final d in [2, 5, 9]) ...[
          _log(ago(d), 800),
          _log(ago(d), 1000, meal: MealType.dinner, hour: 19),
        ],
        // Only a glass of water.
        _log(ago(3), 0, food: 'water'),
      ]);
      expect(report.days, 3);
      expect(report.hasEnough, isTrue);
      expect(report.calories, 1800);
      expect(report.protein, 20);
      expect(report.carbs, 40);
      expect(report.fat, 10);
    });

    test('an empty diary gives an empty report', () {
      for (final period in ReportPeriod.values) {
        final report = Report.of(const [], period: period, now: now);
        expect(report.days, 0);
        expect(report.calories, 0);
        expect(report.previousCalories, isNull);
        expect(report.foods, isEmpty);
        expect(report.nutrients.values.every((t) => t.isUnknown), isTrue);
        expect(report.bars.every((b) => b.calories == null), isTrue);
      }
    });
  });

  group('the bars', () {
    test('30 days have a bar each', () {
      final report = month([_log(ago(1), 1900), _log(ago(30), 1700)]);
      expect(report.bars, hasLength(30));
      expect(report.bars.first.calories, 1700);
      expect(report.bars.last.calories, 1900);
      expect(report.bars[10].calories, isNull);
    });

    test('3 months are 13 weeks that end yesterday', () {
      final report = Report.of(
        [_log(ago(1), 2000), _log(ago(7), 1000), _log(ago(8), 400)],
        period: ReportPeriod.quarter,
        now: now,
      );
      expect(report.bars, hasLength(13));
      expect(report.from, ago(91));
      expect(report.bars.last.from, ago(7));
      expect(report.bars.last.to, ago(1));
      expect(report.bars.last.calories, 1500);
      expect(report.bars[11].calories, 400);
    });

    test('a year is twelve calendar months, the last until yesterday', () {
      final report = Report.of(
        [
          _log(DateTime(2026), 1000),
          _log(DateTime(2026, 1, 31), 2000),
          _log(DateTime(2026, 2, 28), 1800),
          _log(DateTime(2025, 12, 31), 5000),
        ],
        period: ReportPeriod.year,
        now: now,
      );
      expect(report.from, DateTime(2026));
      expect(report.bars, hasLength(12));
      expect(report.bars.first.calories, 1500);
      expect(report.bars[1].to, DateTime(2026, 2, 28));
      expect(report.bars[1].calories, 1800);
      expect(report.bars.last.to, ago(1));
      expect(report.days, 3);
    });

    test('on the first of a month the year ends with the month before', () {
      final report = Report.of(
        const [],
        period: ReportPeriod.year,
        now: DateTime(2027),
      );
      expect(report.from, DateTime(2026));
      expect(report.to, DateTime(2026, 12, 31));
      expect(report.bars, hasLength(12));
      expect(report.bars.last.from, DateTime(2026, 12));
    });

    test('no day is lost or counted twice around a clock change', () {
      // Every day of the year, whatever the time zone of the machine does.
      for (final today in [DateTime(2026, 4, 10), DateTime(2026, 11, 12)]) {
        final entries = [
          for (var d = 1; d <= 400; d++)
            for (final hour in [0, 23])
              _log(
                DateTime(today.year, today.month, today.day - d),
                500,
                hour: hour,
              ),
        ];
        for (final period in ReportPeriod.values) {
          final report = Report.of(entries, period: period, now: today);
          expect(report.bars.every((b) => b.calories == 1000), isTrue);
          for (var i = 1; i < report.bars.length; i++) {
            final before = report.bars[i - 1].to;
            expect(
              report.bars[i].from,
              DateTime(before.year, before.month, before.day + 1),
            );
          }
          expect(report.bars.first.from, report.from);
          expect(report.bars.last.to, report.to);
        }
        expect(
          Report.of(entries, period: ReportPeriod.month, now: today).days,
          30,
        );
        expect(
          Report.of(entries, period: ReportPeriod.quarter, now: today).days,
          91,
        );
      }
    });
  });

  group('the period before', () {
    test('is as long, and ends where this one begins', () {
      final report = month([
        for (final d in [1, 2, 3]) _log(ago(d), 1800),
        for (final d in [31, 45, 60]) _log(ago(d), 2100),
        _log(ago(61), 9000),
      ]);
      expect(report.previousCalories, 2100);
    });

    test('says nothing with fewer than three days', () {
      final report = month([
        for (final d in [1, 2, 3]) _log(ago(d), 1800),
        for (final d in [31, 45]) _log(ago(d), 2100),
      ]);
      expect(report.previousCalories, isNull);
    });
  });

  test('meals add up to the average day', () {
    final report = month([
      _log(ago(1), 400, meal: MealType.breakfast),
      _log(ago(1), 800),
      _log(ago(2), 600),
      _log(ago(2), 200, meal: MealType.snack),
    ]);
    expect(report.meals[MealType.breakfast], 200);
    expect(report.meals[MealType.lunch], 700);
    expect(report.meals[MealType.dinner], 0);
    expect(report.meals[MealType.snack], 100);
    expect(report.meals.values.reduce((a, b) => a + b), report.calories);
  });

  test('a weekday is the average of its own days', () {
    // 24, 17 and 23 December 2026: two Thursdays and a Wednesday.
    final report = month([
      _log(DateTime(2026, 12, 24), 2400),
      _log(DateTime(2026, 12, 17), 2000),
      _log(DateTime(2026, 12, 23), 1500),
    ]);
    expect(report.weekdays[DateTime.thursday], 2200);
    expect(report.weekdays[DateTime.wednesday], 1500);
    expect(report.weekdays[DateTime.sunday], isNull);
  });

  test('days around the goal follow the colours of the history', () {
    final report = month([
      _log(ago(1), 1699),
      _log(ago(2), 1700),
      _log(ago(3), 2000),
      _log(ago(4), 2200),
      _log(ago(5), 2201),
    ]);
    expect(report.daysOnGoal(2000), 3);
  });

  group('the usual foods', () {
    test('are the most logged, then the most calories, five at most', () {
      final report = month([
        for (final d in [1, 2, 3]) _log(ago(d), 50, food: 'apple'),
        for (final d in [1, 2]) _log(ago(d), 100, food: 'bread'),
        for (final d in [1, 2]) _log(ago(d), 300, food: 'pasta'),
        for (final f in ['egg', 'rice', 'soup']) _log(ago(4), 90, food: f),
      ]);
      expect(report.foods, hasLength(5));
      expect(report.foods.take(3).map((f) => f.name), [
        'apple',
        'pasta',
        'bread',
      ]);
      expect(report.foods.first.times, 3);
    });

    test('leave out loose calories', () {
      final report = month([
        for (final d in [1, 2, 3])
          _log(ago(d), 500, food: 'Quick add', id: 'quick-$d'),
        _log(ago(1), 90),
      ]);
      expect(report.foods.single.name, 'rice');
      expect(report.calories, closeTo(530, 0.001));
    });

    test('carry the newest name of a food', () {
      final report = month([
        _log(ago(1), 90, food: 'Brown rice', id: 'custom-1'),
        _log(ago(5), 90, id: 'custom-1'),
      ]);
      expect(report.foods.single.name, 'Brown rice');
    });
  });

  test('nutrients are per day and say how many foods state them', () {
    final report = month([
      _log(ago(1), 500, facts: const NutrientFacts(fiber: 12, salt: 1)),
      _log(ago(2), 500, facts: const NutrientFacts(fiber: 18)),
      _log(ago(2), 500, hour: 18),
    ]);
    final fiber = report.nutrients[Nutrient.fiber]!;
    expect(fiber.grams, 15);
    expect(fiber.known, 2);
    expect(fiber.foods, 3);
    expect(report.nutrients[Nutrient.salt]!.grams, 1);
    expect(report.nutrients[Nutrient.sugar]!.isUnknown, isTrue);
  });

  test('days from before the app kept nutrients do not lower them', () {
    final report = month([
      for (var i = 11; i <= 30; i++) _log(ago(i), 2000),
      for (var i = 1; i <= 10; i++)
        _log(ago(i), 2000, facts: const NutrientFacts(fiber: 20)),
    ]);
    expect(report.days, 30);
    expect(report.nutrients[Nutrient.fiber]!.grams, 20);
    expect(report.nutrients[Nutrient.fiber]!.known, 10);
    expect(report.nutrients[Nutrient.fiber]!.foods, 30);
  });
}
