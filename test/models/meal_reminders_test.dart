import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/meal_reminders.dart';

void main() {
  test('everything is off to begin with, with a usual time', () {
    final r = MealReminders();
    expect(r.on, isEmpty);
    expect(r[MealType.breakfast], (enabled: false, hour: 9, minute: 0));
    expect(r[MealType.lunch], (enabled: false, hour: 13, minute: 0));
    expect(r[MealType.dinner], (enabled: false, hour: 19, minute: 0));
  });

  test('one meal changes without the others', () {
    final r = MealReminders()
        .change(MealType.dinner, enabled: true)
        .change(MealType.lunch, time: (hour: 12, minute: 15));
    expect(r.on, [MealType.dinner]);
    expect(r[MealType.dinner], (enabled: true, hour: 19, minute: 0));
    expect(r[MealType.lunch], (enabled: false, hour: 12, minute: 15));
    expect(r[MealType.breakfast], MealReminders()[MealType.breakfast]);
  });

  test('silent keeps the times', () {
    final r = MealReminders().change(
      MealType.lunch,
      enabled: true,
      time: (hour: 12, minute: 15),
    );
    expect(r.silent.on, isEmpty);
    expect(r.silent[MealType.lunch], (enabled: false, hour: 12, minute: 15));
  });

  test('comes back the same from storage', () {
    final r = MealReminders()
        .change(MealType.breakfast, enabled: true, time: (hour: 0, minute: 0))
        .change(MealType.dinner, enabled: true, time: (hour: 23, minute: 59));
    final back = MealReminders.fromJson(
      jsonDecode(jsonEncode(r.toJson())) as Map<String, dynamic>,
    );
    expect(back, r);
    expect(back.hashCode, r.hashCode);
  });

  test('a meal that makes no sense gets its usual time, off', () {
    final r = MealReminders.fromJson({
      'breakfast': {'enabled': true, 'hour': 24, 'minute': 0},
      'lunch': {'enabled': 'yes', 'hour': 12, 'minute': 0},
      'dinner': {'enabled': true, 'hour': 18, 'minute': 30},
      'snack': {'enabled': true, 'hour': 16, 'minute': 0},
    });
    expect(
      r,
      MealReminders().change(
        MealType.dinner,
        enabled: true,
        time: (hour: 18, minute: 30),
      ),
    );
    expect(MealReminders.fromJson(const {}), MealReminders());
  });
}
