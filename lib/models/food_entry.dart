import 'nutrient_facts.dart';
import 'serving_unit.dart';

/// Which meal of the day this entry belongs to.
enum MealType { breakfast, lunch, dinner, snack }

extension MealTypeX on MealType {
  String get label {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snack:
        return 'Snack';
    }
  }

  String get emoji {
    switch (this) {
      case MealType.breakfast:
        return '🌅';
      case MealType.lunch:
        return '☀️';
      case MealType.dinner:
        return '🌙';
      case MealType.snack:
        return '🍎';
    }
  }
}

/// A single logged food entry tied to a day and meal.
class FoodEntry {
  final String id;
  final String foodItemId;
  final String foodName;
  final String foodBrand;
  final double servingGrams;
  final double caloriesPer100;
  final double proteinPer100;
  final double carbsPer100;
  final double fatPer100;
  final MealType meal;
  final DateTime loggedAt;

  /// Grams per serving, snapshotted from the food at log time — for the same
  /// reason caloriesPer100 is snapshotted. The food can be edited or deleted
  /// afterwards, and a past entry must keep meaning what it meant on the day.
  /// Null for entries logged before servings existed, and for foods that
  /// declare no serving size.
  final double? servingSizeGrams;

  /// The unit the amount was typed in, so the next log of the same food can
  /// start on "2 servings" instead of "90 g". Entries from before this was
  /// recorded, and gram amounts, are [ServingUnit.grams].
  final ServingUnit unit;

  /// Fibre, sugar, saturated fat and salt of the food, per 100 g like the
  /// values above. Null as in [FoodItem.facts].
  final NutrientFacts? facts;

  const FoodEntry({
    required this.id,
    required this.foodItemId,
    required this.foodName,
    this.foodBrand = '',
    required this.servingGrams,
    required this.caloriesPer100,
    required this.proteinPer100,
    required this.carbsPer100,
    required this.fatPer100,
    required this.meal,
    required this.loggedAt,
    this.servingSizeGrams,
    this.unit = ServingUnit.grams,
    this.facts,
  });

  /// The logged amount in the unit it was typed in.
  FoodAmount get amount => FoodAmount(
        servingGrams / unit.gramsEach(servingSizeGrams),
        unit,
      );

  FoodEntry copyWith({
    String? id,
    double? servingGrams,
    ServingUnit? unit,
    MealType? meal,
    DateTime? loggedAt,
    NutrientFacts? facts,
  }) =>
      FoodEntry(
        id: id ?? this.id,
        foodItemId: foodItemId,
        foodName: foodName,
        foodBrand: foodBrand,
        servingGrams: servingGrams ?? this.servingGrams,
        caloriesPer100: caloriesPer100,
        proteinPer100: proteinPer100,
        carbsPer100: carbsPer100,
        fatPer100: fatPer100,
        meal: meal ?? this.meal,
        loggedAt: loggedAt ?? this.loggedAt,
        servingSizeGrams: servingSizeGrams,
        unit: unit ?? this.unit,
        facts: facts ?? this.facts,
      );

  bool get hasServingSize =>
      servingSizeGrams != null && servingSizeGrams! > 0;

  /// How many servings this entry is, or null when unknown.
  double? get servings =>
      hasServingSize ? servingGrams / servingSizeGrams! : null;

  double get calories => caloriesPer100 * servingGrams / 100;
  double get protein => proteinPer100 * servingGrams / 100;
  double get carbs => carbsPer100 * servingGrams / 100;
  double get fat => fatPer100 * servingGrams / 100;

  /// How much of [n] this amount holds, or null when the food doesn't say.
  double? gramsOf(Nutrient n) => switch (facts?[n]) {
        final per100? => per100 * servingGrams / 100,
        null => null,
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        'foodItemId': foodItemId,
        'foodName': foodName,
        'foodBrand': foodBrand,
        'servingGrams': servingGrams,
        'caloriesPer100': caloriesPer100,
        'proteinPer100': proteinPer100,
        'carbsPer100': carbsPer100,
        'fatPer100': fatPer100,
        'meal': meal.name,
        'loggedAt': loggedAt.toIso8601String(),
        'servingSizeGrams': servingSizeGrams,
        'unit': unit.name,
        'facts': ?facts?.toJson(),
      };

  factory FoodEntry.fromJson(Map<String, dynamic> j) => FoodEntry(
        id: j['id'] as String,
        foodItemId: j['foodItemId'] as String,
        foodName: j['foodName'] as String,
        foodBrand: (j['foodBrand'] as String?) ?? '',
        servingGrams: (j['servingGrams'] as num).toDouble(),
        caloriesPer100: (j['caloriesPer100'] as num).toDouble(),
        proteinPer100: (j['proteinPer100'] as num).toDouble(),
        carbsPer100: (j['carbsPer100'] as num).toDouble(),
        fatPer100: (j['fatPer100'] as num).toDouble(),
        meal: MealType.values.firstWhere((m) => m.name == j['meal'],
            orElse: () => MealType.snack),
        loggedAt: DateTime.parse(j['loggedAt'] as String),
        servingSizeGrams: (j['servingSizeGrams'] as num?)?.toDouble(),
        unit: ServingUnitData.parse(j['unit']) ?? ServingUnit.grams,
        facts: NutrientFacts.fromJson(j['facts']),
      );
}
