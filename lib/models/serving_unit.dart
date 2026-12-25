/// Household serving units the user can log with, besides plain grams.
///
/// Volume/piece units convert to grams with a fixed approximation (foods vary,
/// but this is far friendlier than forcing everyone to think in grams).
/// [serving] is the exception: it uses the serving size the food itself
/// declares, so it is exact and only offered when there is one. The nutrition
/// math always runs on the resolved gram amount.
enum ServingUnit { grams, serving, tablespoon, teaspoon, cup, piece }

extension ServingUnitData on ServingUnit {
  /// Grams in one of this unit, for a food whose serving is
  /// [servingSizeGrams]. A serving of a food without a serving size counts as
  /// plain grams rather than as nothing.
  double gramsEach(double? servingSizeGrams) => switch (this) {
        ServingUnit.grams => 1,
        ServingUnit.serving =>
          hasServing(servingSizeGrams) ? servingSizeGrams! : 1,
        ServingUnit.tablespoon => 15, // ~1 US/metric tbsp
        ServingUnit.teaspoon => 5, // ~1 tsp
        ServingUnit.cup => 240, // ~1 cup
        ServingUnit.piece => 50, // rough "1 item"
      };

  /// Sensible starting quantity when the unit is selected.
  double get defaultQuantity => this == ServingUnit.grams ? 100 : 1;

  /// Whether the gram equivalent is only approximate (worth showing "≈ N g").
  bool get isApproximate =>
      this != ServingUnit.grams && this != ServingUnit.serving;

  static bool hasServing(double? servingSizeGrams) =>
      servingSizeGrams != null &&
      servingSizeGrams.isFinite &&
      servingSizeGrams > 0;

  /// The units a food can be logged in: [ServingUnit.serving] first when the
  /// food declares one, because that is how its label talks about it.
  static List<ServingUnit> forServingSize(double? servingSizeGrams) => [
        if (hasServing(servingSizeGrams)) ServingUnit.serving,
        ...ServingUnit.values.where((u) => u != ServingUnit.serving),
      ];

  /// The unit stored as [name], or null for a missing or unknown one.
  static ServingUnit? parse(Object? name) {
    for (final u in ServingUnit.values) {
      if (u.name == name) return u;
    }
    return null;
  }
}

/// An amount of food as the user thinks of it: "2 servings", "1.5 cups".
class FoodAmount {
  const FoodAmount(this.quantity, this.unit);

  /// What the amount screen starts on for a food that was never logged: one
  /// serving when the food declares one, otherwise 100 g.
  factory FoodAmount.initial(double? servingSizeGrams) =>
      ServingUnitData.hasServing(servingSizeGrams)
          ? const FoodAmount(1, ServingUnit.serving)
          : const FoodAmount(100, ServingUnit.grams);

  /// The most one entry can weigh. Ten kilos is more than anyone eats and
  /// catches the extra zeros of a typo.
  static const maxGrams = 10000.0;

  /// What was typed into an amount field, or null when it can't be logged:
  /// not a number, nothing at all, or more than [maxGrams].
  static FoodAmount? tryParse(
    String text,
    ServingUnit unit,
    double? servingSizeGrams,
  ) {
    final quantity = double.tryParse(text.trim().replaceAll(',', '.'));
    if (quantity == null || !quantity.isFinite || quantity <= 0) return null;
    final amount = FoodAmount(quantity, unit);
    return amount.gramsFor(servingSizeGrams) <= maxGrams ? amount : null;
  }

  final double quantity;
  final ServingUnit unit;

  double gramsFor(double? servingSizeGrams) =>
      quantity * unit.gramsEach(servingSizeGrams);

  /// The quantity as typed into a field: up to two decimals, none when they
  /// would only be zeros.
  String get text =>
      quantity.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
}
