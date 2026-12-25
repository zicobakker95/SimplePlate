import 'food_entry.dart';

/// When to be reminded of one meal, and whether.
typedef MealReminder = ({bool enabled, int hour, int minute});

/// Reminders for the meals that aren't in the diary yet. Off until somebody
/// turns one on.
class MealReminders {
  MealReminders([Map<MealType, MealReminder> chosen = const {}])
    : _of = {
        for (final MapEntry(:key, :value) in _usual.entries)
          key: chosen[key] ?? value,
      };

  /// The three meals there are reminders for. Nobody forgets a snack at a
  /// fixed time.
  static const meals = [MealType.breakfast, MealType.lunch, MealType.dinner];

  static const _usual = <MealType, MealReminder>{
    MealType.breakfast: (enabled: false, hour: 9, minute: 0),
    MealType.lunch: (enabled: false, hour: 13, minute: 0),
    MealType.dinner: (enabled: false, hour: 19, minute: 0),
  };

  final Map<MealType, MealReminder> _of;

  /// The reminder for [meal], which is one of [meals].
  MealReminder operator [](MealType meal) => _of[meal]!;

  /// The meals somebody wants to be reminded of.
  List<MealType> get on => [
    for (final meal in meals)
      if (this[meal].enabled) meal,
  ];

  MealReminders change(
    MealType meal, {
    bool? enabled,
    ({int hour, int minute})? time,
  }) => MealReminders({
    ..._of,
    meal: (
      enabled: enabled ?? this[meal].enabled,
      hour: time?.hour ?? this[meal].hour,
      minute: time?.minute ?? this[meal].minute,
    ),
  });

  /// The same times, with everything off.
  MealReminders get silent => MealReminders({
    for (final meal in meals)
      meal: (enabled: false, hour: this[meal].hour, minute: this[meal].minute),
  });

  Map<String, dynamic> toJson() => {
    for (final meal in meals)
      meal.name: {
        'enabled': this[meal].enabled,
        'hour': this[meal].hour,
        'minute': this[meal].minute,
      },
  };

  /// A meal that is missing or makes no sense gets its usual time, off.
  factory MealReminders.fromJson(Map<String, dynamic> json) {
    MealReminder? read(Object? j) => switch (j) {
      {
        'enabled': final bool enabled,
        'hour': final int h,
        'minute': final int m,
      }
          when h >= 0 && h < 24 && m >= 0 && m < 60 =>
        (enabled: enabled, hour: h, minute: m),
      _ => null,
    };
    return MealReminders({
      for (final meal in meals) meal: ?read(json[meal.name]),
    });
  }

  @override
  bool operator ==(Object other) =>
      other is MealReminders && meals.every((m) => this[m] == other[m]);

  @override
  int get hashCode => Object.hashAll([for (final m in meals) this[m]]);
}
