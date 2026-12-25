import 'nutrient_facts.dart';

/// A food product from the Open Food Facts database or custom user entry.
/// All macro values are per 100 g / 100 ml.
class FoodItem {
  final String id; // barcode or generated UUID
  final String name;
  final String brand;
  final double caloriesPer100;
  final double proteinPer100;
  final double carbsPer100;
  final double fatPer100;
  final String? imageUrl;
  final bool isFavourite;
  final bool isCustom;

  /// Grams in one serving, when the food declares one — Open Food Facts calls
  /// this `serving_quantity`, and custom foods can set it by hand. Null when
  /// unknown, which is the common case: most foods only carry per-100g values,
  /// and a serving count invented from nothing would be worse than none.
  final double? servingSizeGrams;

  /// Whether the source stated all four of calories, protein, carbs and fat.
  /// Open Food Facts products are crowd-sourced and often carry only an
  /// energy value; a zero macro then means "unknown", not "none". Search
  /// ranks complete products first so the entry you log is the one whose
  /// macro bars will actually move. Custom foods are always complete.
  final bool hasCompleteNutrition;

  /// Fibre, sugar, saturated fat and salt. Null when nobody has looked yet:
  /// the food was saved before the app knew about them. A label that states
  /// none of them gives facts that are empty.
  final NutrientFacts? facts;

  /// The barcode one of the user's own foods was typed in for, so the next
  /// scan of it finds that food. Other foods have theirs as [id].
  final String? barcode;

  const FoodItem({
    required this.id,
    required this.name,
    this.brand = '',
    required this.caloriesPer100,
    required this.proteinPer100,
    required this.carbsPer100,
    required this.fatPer100,
    this.imageUrl,
    this.isFavourite = false,
    this.isCustom = false,
    this.servingSizeGrams,
    this.hasCompleteNutrition = true,
    this.facts,
    this.barcode,
  });

  /// True when this food can express an amount in servings.
  /// Guards against a zero or negative serving size dividing by zero.
  bool get hasServingSize =>
      servingSizeGrams != null && servingSizeGrams! > 0;

  /// How many servings [grams] works out to, or null when the food has no
  /// declared serving size.
  double? servingsFor(double grams) =>
      hasServingSize ? grams / servingSizeGrams! : null;

  /// Calories for a specific serving size in grams.
  double caloriesFor(double grams) => caloriesPer100 * grams / 100;
  double proteinFor(double grams) => proteinPer100 * grams / 100;
  double carbsFor(double grams) => carbsPer100 * grams / 100;
  double fatFor(double grams) => fatPer100 * grams / 100;

  /// Whether the source said how many calories this food has. Zero with
  /// nothing else to go by means "unknown": a barcode somebody scanned into
  /// Open Food Facts without copying the label. Water, with all four values
  /// stated as zero, is known.
  bool get hasKnownCalories => caloriesPer100 > 0 || hasCompleteNutrition;

  /// Whether this is still the product [other] was, going by its calories.
  /// Makers change what is in a packet and keep the barcode.
  bool sameProductAs(FoodItem other) =>
      id == other.id && (caloriesPer100 - other.caloriesPer100).abs() < 1;

  FoodItem copyWith({String? name, bool? isFavourite, NutrientFacts? facts}) =>
      FoodItem(
        id: id,
        name: name ?? this.name,
        brand: brand,
        caloriesPer100: caloriesPer100,
        proteinPer100: proteinPer100,
        carbsPer100: carbsPer100,
        fatPer100: fatPer100,
        imageUrl: imageUrl,
        isFavourite: isFavourite ?? this.isFavourite,
        isCustom: isCustom,
        servingSizeGrams: servingSizeGrams,
        hasCompleteNutrition: hasCompleteNutrition,
        facts: facts ?? this.facts,
        barcode: barcode,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'brand': brand,
        'caloriesPer100': caloriesPer100,
        'proteinPer100': proteinPer100,
        'carbsPer100': carbsPer100,
        'fatPer100': fatPer100,
        'imageUrl': imageUrl,
        'isFavourite': isFavourite,
        'isCustom': isCustom,
        'servingSizeGrams': servingSizeGrams,
        'hasCompleteNutrition': hasCompleteNutrition,
        'facts': ?facts?.toJson(),
        'barcode': ?barcode,
      };

  factory FoodItem.fromJson(Map<String, dynamic> j) => FoodItem(
        id: j['id'] as String,
        name: j['name'] as String,
        brand: (j['brand'] as String?) ?? '',
        caloriesPer100: (j['caloriesPer100'] as num).toDouble(),
        proteinPer100: (j['proteinPer100'] as num).toDouble(),
        carbsPer100: (j['carbsPer100'] as num).toDouble(),
        fatPer100: (j['fatPer100'] as num).toDouble(),
        imageUrl: j['imageUrl'] as String?,
        isFavourite: (j['isFavourite'] as bool?) ?? false,
        isCustom: (j['isCustom'] as bool?) ?? false,
        // Absent in everything saved before servings existed, which is what
        // null already means.
        servingSizeGrams: (j['servingSizeGrams'] as num?)?.toDouble(),
        hasCompleteNutrition: (j['hasCompleteNutrition'] as bool?) ?? true,
        facts: NutrientFacts.fromJson(j['facts']),
        barcode: j['barcode'] as String?,
      );

  @override
  bool operator ==(Object other) => other is FoodItem && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
