import '../models/food_entry.dart';

/// The meal someone logging at [time] most likely means. Late breakfasts and
/// late dinners are common, so the edges lean that way; the afternoon gap and
/// the night are snacks.
MealType mealForTime(DateTime time) {
  final minutes = time.hour * 60 + time.minute;
  if (minutes < 4 * 60) return MealType.snack;
  if (minutes < 11 * 60) return MealType.breakfast;
  if (minutes < 15 * 60) return MealType.lunch;
  if (minutes < 17 * 60) return MealType.snack;
  if (minutes < 22 * 60) return MealType.dinner;
  return MealType.snack;
}

/// Which meal to start on when adding food to a day that is over: the first
/// main meal with nothing in it, or a snack when the day looks complete.
MealType firstEmptyMeal(Iterable<FoodEntry> entries) {
  final filled = entries.map((e) => e.meal).toSet();
  for (final meal in const [
    MealType.breakfast,
    MealType.lunch,
    MealType.dinner,
  ]) {
    if (!filled.contains(meal)) return meal;
  }
  return MealType.snack;
}

/// Whether the time for [meal] has come at [now], so that offering to log it
/// makes sense. A meal stays open for the rest of the day.
bool mealHasCome(MealType meal, DateTime now) =>
    now.hour >=
    switch (meal) {
      MealType.breakfast => 4,
      MealType.lunch => 11,
      MealType.snack => 14,
      MealType.dinner => 17,
    };

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// The timestamp for a food logged into [meal] on [day]. Today (or null)
/// means right now; an earlier day gets the meal's usual hour, because the
/// moment of typing says nothing about when it was eaten.
DateTime logTimeFor(DateTime? day, MealType meal, {DateTime? now}) {
  final n = now ?? DateTime.now();
  if (day == null || isSameDay(day, n)) return n;
  final hour = switch (meal) {
    MealType.breakfast => 8,
    MealType.lunch => 13,
    MealType.snack => 16,
    MealType.dinner => 19,
  };
  return DateTime(day.year, day.month, day.day, hour);
}
