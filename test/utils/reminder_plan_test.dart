import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/models/fast.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/meal_reminders.dart';
import 'package:simple_plate/utils/reminder_plan.dart';

FoodEntry _entry(MealType meal, DateTime at) => FoodEntry(
  id: '$meal $at',
  foodItemId: 'bread',
  foodName: 'Bread',
  servingGrams: 100,
  caloriesPer100: 240,
  proteinPer100: 11,
  carbsPer100: 40,
  fatPer100: 3,
  meal: meal,
  loggedAt: at,
);

void main() {
  final all = [
    for (final meal in MealReminders.meals) meal,
  ].fold(MealReminders(), (r, meal) => r.change(meal, enabled: true));
  final morning = DateTime(2026, 5, 12, 8, 30);

  List<PlannedReminder> plan(
    DateTime now, {
    MealReminders? reminders,
    List<FoodEntry> logged = const [],
  }) => planMealReminders(reminders ?? all, now: now, logged: logged);

  test('nothing on, nothing planned', () {
    expect(plan(morning, reminders: MealReminders()), isEmpty);
  });

  test('two weeks ahead, only the meals that are on', () {
    final reminders = MealReminders().change(
      MealType.lunch,
      enabled: true,
      time: (hour: 12, minute: 40),
    );
    final planned = plan(morning, reminders: reminders);
    expect(planned, hasLength(14));
    expect(planned.map((r) => r.meal).toSet(), {MealType.lunch});
    expect(planned.first.at, DateTime(2026, 5, 12, 12, 40));
    expect(planned.last.at, DateTime(2026, 5, 25, 12, 40));
  });

  test('a time that has passed today is left out', () {
    final planned = plan(DateTime(2026, 5, 12, 13));
    expect(planned.first.meal, MealType.dinner);
    expect(planned, hasLength(3 * 14 - 2));
    // The exact minute has passed as well: iOS refuses a time in the past.
    expect(
      planned.map((r) => r.at),
      isNot(contains(DateTime(2026, 5, 12, 13))),
    );
  });

  test('a meal in the diary of today has no reminder today', () {
    final planned = plan(
      morning,
      logged: [
        _entry(MealType.breakfast, morning),
        _entry(MealType.snack, morning),
        // Yesterday's lunch says nothing about today's.
        _entry(MealType.lunch, DateTime(2026, 5, 11, 12)),
      ],
    );
    final today = planned.where((r) => r.at.day == 12).map((r) => r.meal);
    expect(today, [MealType.lunch, MealType.dinner]);
    expect(planned.where((r) => r.at.day == 13), hasLength(3));
  });

  test('nobody is asked about a meal before the goal of their fast', () {
    // From eight in the evening until noon, or two when that is the goal.
    final start = DateTime(2026, 5, 11, 20);
    List<MealType> today(int goalHours, {DateTime? end}) => [
      for (final r in planMealReminders(
        all,
        now: morning,
        logged: const [],
        fast: Fast(start: start, end: end, goalHours: goalHours),
      ))
        if (r.at.day == 12) r.meal,
    ];
    expect(today(16), [MealType.lunch, MealType.dinner]);
    expect(today(18), [MealType.dinner]);
    // Thirteen hours is exactly nine o'clock.
    expect(today(13), MealReminders.meals);
  });

  test('every reminder has its own id, and the same one tomorrow', () {
    for (final now in [
      morning,
      DateTime(2026, 12, 25, 6),
      DateTime(2027, 2, 27, 23, 30),
      // Around both changes of the clock.
      DateTime(2027, 3, 22, 6),
      DateTime(2026, 10, 20, 6),
    ]) {
      final planned = plan(now);
      final ids = {for (final r in planned) r.id: r.at};
      expect(ids, hasLength(planned.length));
      expect(ids.keys, everyElement(predicate(PlannedReminder.owns)));
      // The one for the daily reminder is not one of these.
      expect(ids.keys, isNot(contains(1001)));
      for (final r in plan(DateTime(now.year, now.month, now.day + 1))) {
        if (ids[r.id] case final at? when r.at.isBefore(planned.last.at)) {
          expect(at, r.at);
        }
      }
    }
  });

  test('stays at the same time when the clock changes', () {
    for (final r in plan(DateTime(2027, 3, 22, 6))) {
      expect(r.at.hour, all[r.meal].hour);
    }
  });

  test('a tap says which meal of which day', () {
    final r = PlannedReminder(MealType.dinner, DateTime(2026, 5, 12, 19));
    final read = PlannedReminder.parse(r.payload('Europe/Amsterdam'))!;
    expect((read.meal, read.at), (r.meal, r.at));
    for (final other in [
      null,
      '',
      'daily',
      'meal brunch 2026-05-12T19:00:00.000 UTC',
      'meal dinner tonight UTC',
      'meal dinner 2026-05-12T19:00:00.000',
    ]) {
      expect(PlannedReminder.parse(other), isNull, reason: '$other');
    }
  });
}
