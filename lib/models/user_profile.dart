import 'dart:math' as math;

enum BiologicalSex { male, female }

enum ActivityLevel {
  sedentary,
  light,
  moderate,
  active,
  veryActive;

  String get label => const [
        'Sedentary (little or no exercise)',
        'Lightly active (1–3 days/week)',
        'Moderately active (3–5 days/week)',
        'Very active (6–7 days/week)',
        'Extra active (physical job + training)',
      ][index];

  double get multiplier =>
      const [1.2, 1.375, 1.55, 1.725, 1.9][index];
}

enum WeightGoal {
  lose,
  maintain,
  gain;

  String get label => const ['Lose weight', 'Maintain weight', 'Gain weight'][index];
  int get calorieAdjustment => const [-500, 0, 300][index];
}

class UserProfile {
  final int age;
  final BiologicalSex sex;
  final double heightCm;
  final double weightKg;
  final ActivityLevel activityLevel;
  final WeightGoal weightGoal;

  const UserProfile({
    required this.age,
    required this.sex,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    required this.weightGoal,
  });

  UserProfile copyWith({double? weightKg, WeightGoal? weightGoal}) =>
      UserProfile(
        age: age,
        sex: sex,
        heightCm: heightCm,
        weightKg: weightKg ?? this.weightKg,
        activityLevel: activityLevel,
        weightGoal: weightGoal ?? this.weightGoal,
      );

  // Mifflin-St Jeor
  double get bmr => sex == BiologicalSex.male
      ? 10 * weightKg + 6.25 * heightCm - 5 * age + 5
      : 10 * weightKg + 6.25 * heightCm - 5 * age - 161;

  double get tdee => bmr * activityLevel.multiplier;

  bool get isMinor => age < 18;
  bool get isUnderweight => bmi < 18.5;

  /// True when somebody who wants to lose weight gets their maintenance
  /// calories instead. Eating less is nothing an app should tell a growing
  /// child, or someone who already weighs too little, to do.
  bool get deficitWithheld =>
      weightGoal == WeightGoal.lose && (isMinor || isUnderweight);

  int get suggestedCalories =>
      caloriesFor(tdee, weightGoal.calorieAdjustment.toDouble());

  /// What to eat to use [maintenance] calories a day and end up [change] above
  /// or below it, without going under what is safe for this person.
  int caloriesFor(double maintenance, double change) {
    final double kcal;
    if (change >= 0) {
      kcal = maintenance + change;
    } else if (isMinor || isUnderweight) {
      kcal = maintenance;
    } else {
      // The usual lower limits for losing weight without a doctor. For a
      // small person the limit can lie above what they should use, and "lose
      // weight" must not suggest eating more than that. This goes by the
      // formula: a measurement never takes anybody below the limit.
      final floor = sex == BiologicalSex.male ? 1500.0 : 1200.0;
      kcal = math.max(maintenance + change, math.min(floor, tdee));
    }
    return kcal.clamp(1200, 6000).round();
  }

  // 30% protein, 40% carbs, 30% fat
  int get suggestedProtein => (suggestedCalories * 0.30 / 4).round();
  int get suggestedCarbs => (suggestedCalories * 0.40 / 4).round();
  int get suggestedFat => (suggestedCalories * 0.30 / 9).round();

  double get bmi => weightKg / ((heightCm / 100) * (heightCm / 100));

  String get bmiCategory {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25.0) return 'Normal weight';
    if (bmi < 30.0) return 'Overweight';
    return 'Obese';
  }

  Map<String, dynamic> toJson() => {
        'age': age,
        'sex': sex.index,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'activityLevel': activityLevel.index,
        'weightGoal': weightGoal.index,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        age: (j['age'] as num).toInt(),
        sex: _at(BiologicalSex.values, j['sex'], BiologicalSex.male),
        heightCm: (j['heightCm'] as num).toDouble(),
        weightKg: (j['weightKg'] as num).toDouble(),
        activityLevel: _at(
            ActivityLevel.values, j['activityLevel'], ActivityLevel.moderate),
        weightGoal:
            _at(WeightGoal.values, j['weightGoal'], WeightGoal.maintain),
      );

  /// An enum stored by index. An index this version doesn't know (a backup
  /// from a newer one) becomes [fallback].
  static T _at<T>(List<T> values, Object? index, T fallback) =>
      index is num && index >= 0 && index < values.length
          ? values[index.toInt()]
          : fallback;
}
