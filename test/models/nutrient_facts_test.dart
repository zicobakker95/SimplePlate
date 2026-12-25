// Fibre, sugar, saturated fat and salt: what a food says, what it doesn't, and
// what is left of that in a recipe, a diary entry and a day.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/models/nutrient_facts.dart';
import 'package:simple_plate/models/recipe.dart';

FoodItem _food(String id, NutrientFacts? facts) => FoodItem(
  id: id,
  name: id,
  caloriesPer100: 100,
  proteinPer100: 1,
  carbsPer100: 20,
  fatPer100: 1,
  facts: facts,
);

FoodEntry _entry(double grams, NutrientFacts? facts) => FoodEntry(
  id: 'e$grams',
  foodItemId: 'f',
  foodName: 'f',
  foodBrand: '',
  caloriesPer100: 100,
  proteinPer100: 1,
  carbsPer100: 20,
  fatPer100: 1,
  servingGrams: grams,
  meal: MealType.lunch,
  loggedAt: DateTime(2026, 12, 25, 12),
  facts: facts,
);

void main() {
  const bread = NutrientFacts(fiber: 7, sugar: 2, saturatedFat: 0.5, salt: 1);

  group('json', () {
    test('keeps what is known and nothing else', () {
      expect(const NutrientFacts(sugar: 4.5).toJson(), {'sugar': 4.5});
      final back = NutrientFacts.fromJson(
        jsonDecode(jsonEncode(bread.toJson())),
      )!;
      for (final n in Nutrient.values) {
        expect(back[n], bread[n]);
      }
    });

    test('a food from before this keeps saying that nobody looked', () {
      final old = _food('f', null).toJson();
      expect(old.containsKey('facts'), isFalse);
      expect(FoodItem.fromJson(old).facts, isNull);
      expect(FoodEntry.fromJson(_entry(50, null).toJson()).facts, isNull);
    });

    test('a label that states none of them is remembered as such', () {
      final item = _food('f', const NutrientFacts());
      final back = FoodItem.fromJson(
        jsonDecode(jsonEncode(item.toJson())) as Map<String, dynamic>,
      );
      expect(back.facts, isNotNull);
      expect(back.facts!.isEmpty, isTrue);
    });

    test('nonsense is unknown, not an error', () {
      final facts = NutrientFacts.fromJson({
        'fiber': -1,
        'sugar': 'lots',
        'saturatedFat': 400,
        'salt': 1,
      })!;
      expect(facts.fiber, isNull);
      expect(facts.sugar, isNull);
      expect(facts.saturatedFat, isNull);
      expect(facts.salt, 1);
      expect(NutrientFacts.fromJson('x'), isNull);
    });

    test('an own food keeps its barcode', () {
      const own = FoodItem(
        id: 'custom-1',
        name: 'Rye crisps',
        caloriesPer100: 380,
        proteinPer100: 9,
        carbsPer100: 65,
        fatPer100: 1.5,
        isCustom: true,
        barcode: '8710000000000',
      );
      expect(FoodItem.fromJson(own.toJson()).barcode, '8710000000000');
      expect(own.copyWith(isFavourite: true).barcode, '8710000000000');
    });
  });

  group('a recipe', () {
    Recipe recipe(List<RecipeIngredient> ingredients) =>
        Recipe(id: 'r', name: 'Toast', servings: 2, ingredients: ingredients);

    test('mixes its ingredients by weight', () {
      final facts = recipe([
        RecipeIngredient(item: _food('bread', bread), grams: 150),
        RecipeIngredient(
          item: _food(
            'butter',
            const NutrientFacts(fiber: 0, saturatedFat: 50, salt: 1),
          ),
          grams: 50,
        ),
      ]).toFoodItem().facts!;
      expect(facts.fiber, closeTo(5.25, 0.001));
      expect(facts.saturatedFat, closeTo(12.875, 0.001));
      expect(facts.salt, closeTo(1, 0.001));
      // Butter doesn't state its sugar, so the toast can't either.
      expect(facts.sugar, isNull);
    });

    test('knows nothing while an ingredient was never looked up', () {
      final facts = recipe([
        RecipeIngredient(item: _food('bread', bread), grams: 150),
        RecipeIngredient(item: _food('jam', null), grams: 20),
      ]).facts;
      expect(facts, isNull);
    });
  });

  group('a day', () {
    test('adds up what is known and counts the rest', () {
      final day = [
        _entry(200, bread),
        _entry(50, const NutrientFacts(salt: 2)),
        _entry(80, null),
      ];
      final salt = NutrientTotal.of(day, Nutrient.salt);
      expect(salt.grams, closeTo(3, 0.001));
      expect((salt.known, salt.foods), (2, 3));
      final fiber = NutrientTotal.of(day, Nutrient.fiber);
      expect(fiber.grams, closeTo(14, 0.001));
      expect((fiber.known, fiber.foods), (1, 3));
    });

    test('is unknown when no food says it, not zero', () {
      final day = [_entry(80, null), _entry(10, const NutrientFacts())];
      expect(NutrientTotal.of(day, Nutrient.sugar).isUnknown, isTrue);
      expect(NutrientTotal.of(const [], Nutrient.sugar).isUnknown, isTrue);
    });
  });

  test('a part may be a rounding more than its whole', () {
    expect(NutrientFacts.fits(5.4, 5), isTrue);
    expect(NutrientFacts.fits(6, 5), isFalse);
  });
}
