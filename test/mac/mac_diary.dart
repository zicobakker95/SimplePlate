import 'dart:convert';
import 'dart:math';

/// Foods per 100 g: kcal, protein, carbs, fat, fibre, sugar, saturated fat,
/// salt.
const _foods = <String, List<double>>{
  'Greek yoghurt': [97, 9, 4, 5, 0, 4, 3.3, 0.1],
  'Blueberries': [57, 0.7, 14, 0.3, 2.4, 10, 0, 0],
  'Oat porridge': [71, 2.5, 12, 1.5, 1.7, 0.3, 0.2, 0.01],
  'Banana': [89, 1.1, 23, 0.3, 2.6, 12, 0.1, 0],
  'Wholegrain bread': [247, 13, 41, 3.4, 7, 6, 0.7, 1.1],
  'Boiled egg': [155, 13, 1.1, 11, 0, 1.1, 3.3, 0.3],
  'Grilled chicken breast': [165, 31, 0, 3.6, 0, 0, 1, 0.2],
  'Brown rice': [123, 2.7, 26, 1, 1.8, 0.4, 0.2, 0.01],
  'Lentil soup': [66, 4.5, 10, 1.2, 3, 1.8, 0.2, 0.6],
  'Pasta al pomodoro': [131, 4.6, 24, 2.1, 1.9, 3.2, 0.4, 0.5],
  'Salmon fillet': [208, 20, 0, 13, 0, 0, 3.1, 0.15],
  'Roasted vegetables': [75, 2, 9, 3.4, 3.1, 5, 0.5, 0.2],
  'Vegetable curry': [98, 2.8, 11, 4.9, 3, 4.2, 2.1, 0.7],
  'Almonds': [579, 21, 22, 50, 12.5, 4.4, 3.8, 0],
  'Apple': [52, 0.3, 14, 0.2, 2.4, 10, 0, 0],
  'Dark chocolate': [546, 4.9, 61, 31, 7, 48, 18.5, 0.06],
};

/// What a day can look like: the grams of each food, per meal.
const _days = [
  {
    'breakfast': {'Greek yoghurt': 170.0, 'Blueberries': 80.0},
    'lunch': {'Grilled chicken breast': 180.0, 'Brown rice': 220.0},
    'dinner': {'Salmon fillet': 190.0, 'Roasted vegetables': 380.0},
    'snack': {'Almonds': 35.0, 'Banana': 120.0},
  },
  {
    'breakfast': {'Oat porridge': 320.0, 'Banana': 120.0},
    'lunch': {'Lentil soup': 420.0, 'Wholegrain bread': 90.0},
    'dinner': {'Pasta al pomodoro': 460.0},
    'snack': {'Apple': 160.0, 'Dark chocolate': 25.0},
  },
  {
    'breakfast': {'Wholegrain bread': 80.0, 'Boiled egg': 110.0},
    'lunch': {'Vegetable curry': 420.0, 'Brown rice': 180.0},
    'dinner': {'Grilled chicken breast': 200.0, 'Roasted vegetables': 320.0},
    'snack': {'Greek yoghurt': 150.0, 'Almonds': 25.0},
  },
];

/// Everything saved by somebody who has been keeping a diary for [days] days
/// and is halfway through today.
Map<String, Object> diaryPrefs({int days = 110}) {
  final now = DateTime.now();
  final random = Random(7);
  final entries = <String>[];

  void log(DateTime at, String food, double grams, String meal) {
    final f = _foods[food]!;
    entries.add(
      jsonEncode({
        'id': 'e${entries.length}',
        'foodItemId': food.toLowerCase().replaceAll(' ', '-'),
        'foodName': food,
        'servingGrams': grams.roundToDouble(),
        'caloriesPer100': f[0],
        'proteinPer100': f[1],
        'carbsPer100': f[2],
        'fatPer100': f[3],
        'meal': meal,
        'loggedAt': at.toIso8601String(),
        'facts': {
          'fiber': f[4],
          'sugar': f[5],
          'saturatedFat': f[6],
          'salt': f[7],
        },
      }),
    );
  }

  for (var back = days; back >= 0; back--) {
    // A day is forgotten now and then, but never one of the last twelve.
    if (back > 12 && random.nextInt(9) == 0) continue;
    final day = DateTime(now.year, now.month, now.day - back);
    final weekend = day.weekday > DateTime.friday ? 1.12 : 1.0;
    for (final MapEntry(key: meal, value: foods)
        in _days[back % _days.length].entries) {
      if (back == 0 && (meal == 'dinner' || meal == 'snack')) continue;
      final hour = switch (meal) {
        'breakfast' => 8,
        'lunch' => 12,
        'snack' => 16,
        _ => 19,
      };
      for (final MapEntry(key: food, value: grams) in foods.entries) {
        log(
          DateTime(day.year, day.month, day.day, hour, 15),
          food,
          grams * weekend * (0.9 + random.nextDouble() * 0.32),
          meal,
        );
      }
    }
  }

  Map<String, Object?> food(String name, {double? serving, bool own = false}) {
    final f = _foods[name]!;
    return {
      'id': name.toLowerCase().replaceAll(' ', '-'),
      'name': name,
      'brand': '',
      'caloriesPer100': f[0],
      'proteinPer100': f[1],
      'carbsPer100': f[2],
      'fatPer100': f[3],
      'servingSizeGrams': serving,
      'isCustom': own,
    };
  }

  final today = now.toIso8601String().substring(0, 10);
  return {
    'sp.onboarding.v1': true,
    'sp.streak.v1': 24,
    'sp.lastLogged.v1': today,
    'sp.water.enabled.v1': true,
    'sp.water.goal.v1': 8,
    'sp.water.date.v1': today,
    'sp.water.glasses.v1': 4,
    'sp.goals.v1': jsonEncode({
      'dailyCalories': 2050,
      'proteinGrams': 130,
      'carbsGrams': 230,
      'fatGrams': 68,
    }),
    'sp.entries.v1': entries,
    'sp.weightLog.v1': [
      for (var i = 0; i < 26; i++)
        jsonEncode({
          'id': 'w$i',
          'kg': 81.4 - i * 0.13 + (random.nextDouble() - 0.5) * 0.7,
          'loggedAt': DateTime(
            now.year,
            now.month,
            now.day - (25 - i) * 3,
            7,
            30,
          ).toIso8601String(),
        }),
    ],
    'sp.userProfile.v1': jsonEncode({
      'age': 34,
      'sex': 0,
      'heightCm': 178,
      'weightKg': 78.3,
      'activityLevel': 2,
      'weightGoal': 0,
    }),
    'sp.weightPlan.v1': jsonEncode({
      'targetKg': 75,
      'startKg': 81.6,
      'startedAt': now.subtract(const Duration(days: 60)).toIso8601String(),
      'weeklyKg': 0.4,
    }),
    'sp.activities.v1': [
      jsonEncode({
        'id': 'a1',
        'name': 'Cycling',
        'caloriesBurned': 260,
        'durationMinutes': 35,
        'loggedAt': DateTime(now.year, now.month, now.day, 7).toIso8601String(),
      }),
    ],
    'sp.recents.v1': [
      for (final name in [
        'Greek yoghurt',
        'Banana',
        'Grilled chicken breast',
        'Brown rice',
        'Almonds',
        'Lentil soup',
      ])
        jsonEncode(food(name, serving: name == 'Banana' ? 120 : null)),
    ],
    'sp.favourites.v1': [
      jsonEncode(food('Banana', serving: 120)),
      jsonEncode(food('Almonds')),
    ],
    'sp.customFoods.v1': [
      jsonEncode({
        ...food('Oat porridge', own: true),
        'id': 'custom-granola',
        'name': 'Homemade granola',
        'caloriesPer100': 452,
      }),
    ],
    'sp.recipes.v1': [
      jsonEncode({
        'id': 'r1',
        'name': 'Lentil curry',
        'description': 'Weeknight staple',
        'servings': 4,
        'ingredients': [
          {'item': food('Lentil soup'), 'grams': 900},
          {'item': food('Roasted vegetables'), 'grams': 500},
        ],
      }),
    ],
  };
}
