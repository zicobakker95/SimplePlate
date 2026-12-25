import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/models/nutrition_goals.dart';

void main() {
  group('NutritionGoals', () {
    test('defaults are sensible', () {
      const goals = NutritionGoals.defaults();

      expect(goals.dailyCalories, 2000);
      expect(goals.proteinGrams, 150);
      expect(goals.carbsGrams, 200);
      expect(goals.fatGrams, 65);
    });

    test('toJson/fromJson round trip preserves all fields', () {
      const goals = NutritionGoals(
        dailyCalories: 2400,
        proteinGrams: 180,
        carbsGrams: 250,
        fatGrams: 70,
      );

      final decoded = NutritionGoals.fromJson(goals.toJson());

      expect(decoded.dailyCalories, goals.dailyCalories);
      expect(decoded.proteinGrams, goals.proteinGrams);
      expect(decoded.carbsGrams, goals.carbsGrams);
      expect(decoded.fatGrams, goals.fatGrams);
    });

    test('copyWith only overrides provided fields', () {
      const goals = NutritionGoals.defaults();

      final updated = goals.copyWith(dailyCalories: 1800);

      expect(updated.dailyCalories, 1800);
      expect(updated.proteinGrams, goals.proteinGrams);
      expect(updated.carbsGrams, goals.carbsGrams);
      expect(updated.fatGrams, goals.fatGrams);
    });

    test('scaledTo keeps the split between the macros', () {
      final less = const NutritionGoals.defaults().scaledTo(1800);
      expect(less.dailyCalories, 1800);
      expect(
        [less.proteinGrams, less.carbsGrams, less.fatGrams],
        [135, 180, 59], // 90% of 150, 200 and 65
      );
      const none = NutritionGoals(
        dailyCalories: 0,
        proteinGrams: 80,
        carbsGrams: 90,
        fatGrams: 20,
      );
      expect(none.scaledTo(1500).proteinGrams, 80);
    });
  });
}
