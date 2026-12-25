import 'food_entry.dart';

/// What a food label states next to calories, protein, carbs and fat.
enum Nutrient { fiber, sugar, saturatedFat, salt }

/// The amounts of [Nutrient] in 100 g of a food, in grams.
///
/// Labels and Open Food Facts often leave some of them out. Those are null,
/// which means "unknown" and never "none".
class NutrientFacts {
  const NutrientFacts({this.fiber, this.sugar, this.saturatedFat, this.salt});

  final double? fiber;
  final double? sugar;
  final double? saturatedFat;
  final double? salt;

  double? operator [](Nutrient n) => switch (n) {
    Nutrient.fiber => fiber,
    Nutrient.sugar => sugar,
    Nutrient.saturatedFat => saturatedFat,
    Nutrient.salt => salt,
  };

  bool get isEmpty => Nutrient.values.every((n) => this[n] == null);

  /// These, with what is unknown taken from [other].
  NutrientFacts filledFrom(NutrientFacts other) => NutrientFacts(
    fiber: fiber ?? other.fiber,
    sugar: sugar ?? other.sugar,
    saturatedFat: saturatedFat ?? other.saturatedFat,
    salt: salt ?? other.salt,
  );

  /// Whether [other] knows something that these don't.
  bool lacksAnyOf(NutrientFacts other) =>
      Nutrient.values.any((n) => this[n] == null && other[n] != null);

  /// How much more than its whole a part may be. Labels round both.
  static const _rounding = 0.5;

  /// Whether [part] grams can be in [whole] grams: sugar in carbs, saturated
  /// fat in fat.
  static bool fits(double part, double whole) => part <= whole + _rounding;

  Map<String, dynamic> toJson() => {
    for (final n in Nutrient.values) n.name: ?this[n],
  };

  /// Null when [json] is no facts at all, as in everything that was saved
  /// before the app knew about them.
  static NutrientFacts? fromJson(Object? json) {
    if (json is! Map) return null;
    double? grams(Nutrient n) => switch (json[n.name]) {
      final num v when v >= 0 && v <= 100 => v.toDouble(),
      _ => null,
    };
    return NutrientFacts(
      fiber: grams(Nutrient.fiber),
      sugar: grams(Nutrient.sugar),
      saturatedFat: grams(Nutrient.saturatedFat),
      salt: grams(Nutrient.salt),
    );
  }

  /// The facts of a dish made from [parts]. One that is unknown for any of
  /// them is unknown for the dish: the sum would only be a part of it.
  static NutrientFacts ofMix(
    Iterable<({NutrientFacts? facts, double grams})> parts,
  ) {
    final all = [
      for (final part in parts)
        if (part.grams > 0) part,
    ];
    final total = all.fold(0.0, (s, part) => s + part.grams);
    double? mixed(Nutrient n) {
      if (total <= 0) return null;
      var sum = 0.0;
      for (final part in all) {
        final per100 = part.facts?[n];
        if (per100 == null) return null;
        sum += per100 * part.grams;
      }
      return sum / total;
    }

    return NutrientFacts(
      fiber: mixed(Nutrient.fiber),
      sugar: mixed(Nutrient.sugar),
      saturatedFat: mixed(Nutrient.saturatedFat),
      salt: mixed(Nutrient.salt),
    );
  }
}

/// How much of one [Nutrient] a day held, as far as its foods say.
class NutrientTotal {
  const NutrientTotal({
    required this.grams,
    required this.known,
    required this.foods,
  });

  factory NutrientTotal.of(Iterable<FoodEntry> entries, Nutrient n) {
    var grams = 0.0;
    var known = 0, foods = 0;
    for (final e in entries) {
      foods++;
      if (e.gramsOf(n) case final v?) {
        known++;
        grams += v;
      }
    }
    return NutrientTotal(grams: grams, known: known, foods: foods);
  }

  /// The sum over the foods that state it: at least this much was eaten.
  final double grams;

  /// How many of the [foods] state it.
  final int known;
  final int foods;

  bool get isUnknown => known == 0;
}

/// The amount per day that food labels and health authorities go by for an
/// average adult.
///
/// Sugar, saturated fat and salt are the reference intakes on food labels in
/// the European Union (Regulation 1169/2011, annex XIII); fibre is what the
/// European Food Safety Authority calls adequate.
extension NutrientReference on Nutrient {
  double get dailyReference => switch (this) {
    Nutrient.fiber => 25,
    Nutrient.sugar => 90,
    Nutrient.saturatedFat => 20,
    Nutrient.salt => 6,
  };

  /// Whether [dailyReference] is something to reach. The others are to stay
  /// under.
  bool get isMinimum => this == Nutrient.fiber;
}
