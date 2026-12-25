/// User-defined daily nutrition targets.
class NutritionGoals {
  final int dailyCalories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;

  const NutritionGoals({
    required this.dailyCalories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
  });

  /// Sensible defaults (2000 kcal, 150g protein, 200g carbs, 65g fat).
  const NutritionGoals.defaults()
      : dailyCalories = 2000,
        proteinGrams = 150,
        carbsGrams = 200,
        fatGrams = 65;

  /// Whether these numbers can be a daily target: something to divide by, and
  /// not a typo with three zeros too many.
  bool get isPlausible =>
      dailyCalories > 0 &&
      dailyCalories <= 20000 &&
      [proteinGrams, carbsGrams, fatGrams].every((g) => g >= 0 && g <= 5000);

  NutritionGoals copyWith({
    int? dailyCalories,
    int? proteinGrams,
    int? carbsGrams,
    int? fatGrams,
  }) =>
      NutritionGoals(
        dailyCalories: dailyCalories ?? this.dailyCalories,
        proteinGrams: proteinGrams ?? this.proteinGrams,
        carbsGrams: carbsGrams ?? this.carbsGrams,
        fatGrams: fatGrams ?? this.fatGrams,
      );

  /// The same split between the macros at another number of calories.
  NutritionGoals scaledTo(int kcal) {
    final from = dailyCalories > 0 ? dailyCalories : kcal;
    int grams(int g) => (g * kcal / from).round();
    return NutritionGoals(
      dailyCalories: kcal,
      proteinGrams: grams(proteinGrams),
      carbsGrams: grams(carbsGrams),
      fatGrams: grams(fatGrams),
    );
  }

  Map<String, dynamic> toJson() => {
        'dailyCalories': dailyCalories,
        'proteinGrams': proteinGrams,
        'carbsGrams': carbsGrams,
        'fatGrams': fatGrams,
      };

  factory NutritionGoals.fromJson(Map<String, dynamic> j) => NutritionGoals(
        dailyCalories: (j['dailyCalories'] as num).toInt(),
        proteinGrams: (j['proteinGrams'] as num).toInt(),
        carbsGrams: (j['carbsGrams'] as num).toInt(),
        fatGrams: (j['fatGrams'] as num).toInt(),
      );
}
