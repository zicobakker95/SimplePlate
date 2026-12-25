import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/utils/meal_time.dart';

FoodEntry _entry(MealType meal) => FoodEntry(
  id: meal.name,
  foodItemId: 'x',
  foodName: 'X',
  servingGrams: 100,
  caloriesPer100: 100,
  proteinPer100: 1,
  carbsPer100: 1,
  fatPer100: 1,
  meal: meal,
  loggedAt: DateTime(2026, 12, 24, 12),
);

void main() {
  test('the clock picks the meal', () {
    MealType at(int h, [int m = 0]) =>
        mealForTime(DateTime(2026, 12, 25, h, m));
    expect(at(0, 30), MealType.snack);
    expect(at(3, 59), MealType.snack);
    expect(at(4), MealType.breakfast);
    expect(at(10, 59), MealType.breakfast);
    expect(at(11), MealType.lunch);
    expect(at(14, 59), MealType.lunch);
    expect(at(15), MealType.snack);
    expect(at(17), MealType.dinner);
    expect(at(21, 59), MealType.dinner);
    expect(at(22), MealType.snack);
  });

  test('a past day starts on its first empty meal', () {
    expect(firstEmptyMeal(const []), MealType.breakfast);
    expect(
      firstEmptyMeal([_entry(MealType.breakfast), _entry(MealType.dinner)]),
      MealType.lunch,
    );
    expect(
      firstEmptyMeal([
        _entry(MealType.breakfast),
        _entry(MealType.lunch),
        _entry(MealType.dinner),
      ]),
      MealType.snack,
    );
  });

  test('dinner is not offered at breakfast time, breakfast stays all day', () {
    final morning = DateTime(2026, 12, 25, 8);
    final evening = DateTime(2026, 12, 25, 21);
    expect(MealType.values.where((m) => mealHasCome(m, morning)), [
      MealType.breakfast,
    ]);
    expect(
      MealType.values.where((m) => mealHasCome(m, evening)),
      unorderedEquals(MealType.values),
    );
  });

  test('today is logged at this minute, an earlier day at the usual hour', () {
    final now = DateTime(2026, 12, 25, 9, 41);
    expect(logTimeFor(null, MealType.dinner, now: now), now);
    expect(logTimeFor(DateTime(2026, 12, 25), MealType.dinner, now: now), now);
    expect(
      logTimeFor(DateTime(2026, 12, 24), MealType.dinner, now: now),
      DateTime(2026, 12, 24, 19),
    );
    expect(
      logTimeFor(DateTime(2026, 12, 24, 23, 59), MealType.breakfast, now: now),
      DateTime(2026, 12, 24, 8),
    );
  });
}
