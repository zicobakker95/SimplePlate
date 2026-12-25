import '../models/fast.dart';
import '../models/food_entry.dart';
import '../models/meal_reminders.dart';
import 'meal_time.dart';

/// One reminder for one meal of one day.
class PlannedReminder {
  const PlannedReminder(this.meal, this.at);

  final MealType meal;

  /// On the clock of wherever the phone is.
  final DateTime at;

  static const _firstId = 2000;
  static const _idsPerDay = 4;
  static const _lastId = _firstId + mealReminderDays * _idsPerDay - 1;

  /// The same meal of the same day always has the same one, and no two in a
  /// plan share it.
  int get id {
    final day = DateTime.utc(at.year, at.month, at.day);
    final number = day.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    return _firstId + number % mealReminderDays * _idsPerDay + meal.index;
  }

  /// Whether a notification with this [id] is one of these.
  static bool owns(int id) => id >= _firstId && id <= _lastId;

  /// What the notification carries along: what to open when it is tapped, and
  /// the time [zone] it was planned in, to know when that has changed.
  String payload(String zone) =>
      'meal ${meal.name} ${at.toIso8601String()} $zone';

  static PlannedReminder? parse(String? payload) {
    final parts = (payload ?? '').split(' ');
    if (parts.length != 4 || parts.first != 'meal') return null;
    final meal = MealType.values.asNameMap()[parts[1]];
    final at = DateTime.tryParse(parts[2]);
    return meal == null || at == null ? null : PlannedReminder(meal, at);
  }
}

/// How many days ahead reminders are planned. Somebody who doesn't open the
/// app for this long isn't reminded any more, and with three meals a day it
/// stays well below the 64 that iOS keeps.
const mealReminderDays = 14;

/// The reminders to have waiting at [now]. A meal of today that is in the
/// diary already ([logged]) doesn't need one, and nobody is asked about
/// breakfast before the goal of their [fast].
List<PlannedReminder> planMealReminders(
  MealReminders reminders, {
  required DateTime now,
  required Iterable<FoodEntry> logged,
  Fast? fast,
}) {
  final done = {
    for (final e in logged)
      if (isSameDay(e.loggedAt, now)) e.meal,
  };
  return [
        for (var day = 0; day < mealReminderDays; day++)
          for (final meal in reminders.on)
            if (day > 0 || !done.contains(meal))
              PlannedReminder(
                meal,
                DateTime(
                  now.year,
                  now.month,
                  now.day + day,
                  reminders[meal].hour,
                  reminders[meal].minute,
                ),
              ),
      ]
      .where((r) => r.at.isAfter(now) && !(fast?.goalAt.isAfter(r.at) ?? false))
      .toList();
}
