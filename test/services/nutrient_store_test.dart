// Where the fibre, sugar, saturated fat and salt of a food come from, and how
// foods that were saved before the app knew about them learn theirs.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/models/nutrient_facts.dart';
import 'package:simple_plate/models/recipe.dart';
import 'package:simple_plate/services/database.dart' show AppDatabase;
import 'package:simple_plate/services/export_service.dart';
import 'package:simple_plate/services/food_cache.dart';
import 'package:simple_plate/services/food_search_service.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/openfoodfacts_service.dart';
import 'package:simple_plate/services/storage_service.dart';

const _code = '8710000000000';

NutrientFacts _parsed(Map<String, dynamic> more) =>
    OpenFoodFactsService.parseProduct(_code, {
      'product_name': 'Thing',
      'nutriments': {
        'energy-kcal_100g': 250,
        'proteins_100g': 8,
        'carbohydrates_100g': 45,
        'fat_100g': 3,
        ...more,
      },
    }).facts!;

FoodItem _bread({String id = _code, double kcal = 250, NutrientFacts? facts}) =>
    FoodItem(
      id: id,
      name: 'Bread',
      caloriesPer100: kcal,
      proteinPer100: 8,
      carbsPer100: 45,
      fatPer100: 3,
      facts: facts,
    );

/// Answers with the facts of [foods] and remembers what it was asked for.
class _Source extends FoodSearchService {
  _Source(this.foods);
  final Map<String, FoodItem> foods;
  final asked = <String>[];

  @override
  Future<FoodItem?> lookupBarcode(String barcode) async {
    asked.add(barcode);
    return foods[barcode] ?? (throw OpenFoodFactsException('offline'));
  }
}

void main() {
  group('Open Food Facts', () {
    test('states all four', () {
      final facts = _parsed({
        'fiber_100g': 7,
        'sugars_100g': '2.5',
        'saturated-fat_100g': 0.6,
        'salt_100g': 1.1,
      });
      expect(facts.fiber, 7);
      expect(facts.sugar, 2.5);
      expect(facts.saturatedFat, 0.6);
      expect(facts.salt, 1.1);
    });

    test('states none: looked up, nothing known', () {
      expect(_parsed({}).isEmpty, isTrue);
    });

    test('sodium counts as salt when there is no salt', () {
      expect(_parsed({'sodium_100g': 0.4}).salt, closeTo(1, 0.001));
    });

    test('more sugar than carbs is a mistake in the database', () {
      final facts = _parsed({
        'sugars_100g': 60,
        'saturated-fat_100g': 9,
        'salt_100g': -1,
        'fiber_100g': 7,
      });
      expect(facts.sugar, isNull);
      expect(facts.saturatedFat, isNull);
      expect(facts.salt, isNull);
      expect(facts.fiber, 7);
    });
  });

  group('looking up a food that was saved without them', () {
    late AppDatabase db;
    late FoodCache cache;
    setUp(() {
      db = AppDatabase.withExecutor(NativeDatabase.memory());
      cache = FoodCache(db);
    });
    tearDown(() => db.close());

    FoodSearchService service(Future<http.Response> Function() answer) =>
        FoodSearchService(
          api: OpenFoodFactsService(
            client: MockClient((_) => answer()),
            timeout: const Duration(milliseconds: 300),
          ),
          cache: cache,
        );
    Future<http.Response> live() async => http.Response(
      '{"status":1,"product":{"product_name":"Bread","nutriments":'
      '{"energy-kcal_100g":250,"proteins_100g":8,"carbohydrates_100g":45,'
      '"fat_100g":3,"fiber_100g":7}}}',
      200,
    );

    test('a product kept without them is asked for again', () async {
      await cache.putBarcode(_code, _bread());
      final item = await service(live).lookupBarcode(_code);
      expect(item!.facts!.fiber, 7);
      // And kept, so the next time needs no connection.
      final again = await service(
        () async => throw http.ClientException('offline'),
      ).lookupBarcode(_code);
      expect(again!.facts!.fiber, 7);
    });

    test('offline, the kept product still answers', () async {
      await cache.putBarcode(_code, _bread());
      final item = await service(
        () async => throw http.ClientException('offline'),
      ).lookupBarcode(_code);
      expect(item!.name, 'Bread');
      expect(item.facts, isNull);
    });

    test('so it does when the database no longer has it', () async {
      await cache.putBarcode(_code, _bread());
      for (final body in [
        '{"status":0}',
        '{"status":1,"product":{"product_name":"Bread","nutriments":{}}}',
      ]) {
        final item = await service(
          () async => http.Response(body, 200),
        ).lookupBarcode(_code);
        expect(item!.name, 'Bread');
        expect(item.hasKnownCalories, isTrue);
      }
    });

    test('only for a barcode, and only when they are missing', () async {
      var asked = 0;
      final svc = service(() {
        asked++;
        return live();
      });
      expect(await svc.factsFor(_bread(id: 'custom-1')), isNull);
      expect(await svc.factsFor(_bread(id: 'recipe-1')), isNull);
      expect(await svc.factsFor(_bread(facts: const NutrientFacts())), isNull);
      expect(asked, 0);
      expect((await svc.factsFor(_bread()))!.fiber, 7);
    });

    test('not when the product has other calories by now', () async {
      expect(await service(live).factsFor(_bread(kcal: 310)), isNull);
    });

    test('no answer is no facts', () async {
      final svc = service(() async => http.Response('', 503));
      expect(await svc.factsFor(_bread()), isNull);
    });
  });

  group('the store', () {
    late FoodStore store;
    const facts = NutrientFacts(fiber: 7, salt: 1);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      store = FoodStore(await StorageService.init());
    });

    /// What a fresh start of the app finds.
    Future<FoodStore> reopened() async =>
        FoodStore(await StorageService.init());

    Future<FoodEntry> log(FoodItem item, [double grams = 100]) =>
        store.logFood(item, grams, MealType.lunch, promptReview: false);

    test('an entry remembers what the food said', () async {
      await log(_bread(facts: facts), 50);
      final entry = (await reopened()).todayEntries.single;
      expect(entry.gramsOf(Nutrient.fiber), 3.5);
      expect(entry.gramsOf(Nutrient.sugar), isNull);
    });

    test('the diary, the recents, the favourites and the recipes learn '
        'them', () async {
      await log(_bread());
      await store.toggleFavourite(_bread());
      await store.saveRecipe(
        Recipe(
          id: 'r',
          name: 'Toast',
          servings: 1,
          ingredients: [RecipeIngredient(item: _bread(), grams: 60)],
        ),
      );
      final source = _Source({_code: _bread(facts: facts)});
      final item = await store.lookUpFacts(_bread(), source);
      expect(item.facts!.fiber, 7);

      final after = await reopened();
      expect(after.todayEntries.single.facts!.fiber, 7);
      expect(after.recents.single.facts!.fiber, 7);
      expect(after.favourites.single.facts!.fiber, 7);
      expect(after.favourites.single.isFavourite, isTrue);
      expect(after.recipes.single.facts!.fiber, 7);
    });

    test('an entry with other calories was another product', () async {
      await log(_bread(kcal: 310));
      await store.learnFacts(_bread(), facts);
      expect(store.todayEntries.single.facts, isNull);
    });

    test('what is known already stays', () async {
      await log(_bread(facts: const NutrientFacts(fiber: 3)));
      await store.learnFacts(_bread(), facts);
      expect(store.todayEntries.single.facts!.fiber, 3);
    });

    test('a recipe asks for its ingredients', () async {
      final recipe = Recipe(
        id: 'r',
        name: 'Toast',
        servings: 1,
        ingredients: [
          RecipeIngredient(item: _bread(), grams: 60),
          RecipeIngredient(item: _bread(id: '8720000000000'), grams: 60),
        ],
      );
      await store.saveRecipe(recipe);
      await log(recipe.toFoodItem(), 120);
      expect(store.todayEntries.single.facts, isNull);

      final source = _Source({
        _code: _bread(facts: facts),
        '8720000000000': _bread(
          id: '8720000000000',
          facts: const NutrientFacts(fiber: 3, salt: 1),
        ),
      });
      final item = await store.lookUpFacts(recipe.toFoodItem(), source);
      expect(source.asked, [_code, '8720000000000']);
      expect(item.facts!.fiber, closeTo(5, 0.001));
      expect(
        store.todayEntries.single.gramsOf(Nutrient.fiber),
        closeTo(6, 0.001),
      );
      // Nothing left to ask.
      await store.lookUpFacts(item, source);
      expect(source.asked, hasLength(2));
    });

    test('nothing changes while there is no connection', () async {
      await log(_bread());
      final item = await store.lookUpFacts(_bread(), _Source({}));
      expect(item.facts, isNull);
      expect(store.todayEntries.single.facts, isNull);
    });

    group('an own food', () {
      const crisps = FoodItem(
        id: 'custom-1',
        name: 'Rye crisps',
        caloriesPer100: 380,
        proteinPer100: 9,
        carbsPer100: 65,
        fatPer100: 1.5,
        isCustom: true,
        barcode: '0123456789012',
      );
      FoodItem changed({double kcal = 380, NutrientFacts? facts}) => FoodItem(
        id: crisps.id,
        name: 'Rye crackers',
        caloriesPer100: kcal,
        proteinPer100: 9,
        carbsPer100: 65,
        fatPer100: 1.5,
        isCustom: true,
        barcode: crisps.barcode,
        facts: facts,
      );

      setUp(() async {
        await store.addCustomFood(crisps);
        await log(crisps);
        await store.toggleFavourite(crisps);
        await store.saveRecipe(
          const Recipe(
            id: 'r',
            name: 'Snack',
            servings: 1,
            ingredients: [RecipeIngredient(item: crisps, grams: 30)],
          ),
        );
      });

      test('is changed wherever it is offered, not in the diary', () async {
        await store.updateCustomFood(
          changed(kcal: 400, facts: const NutrientFacts(fiber: 14)),
        );
        final after = await reopened();
        expect(after.customFoods.single.name, 'Rye crackers');
        expect(after.recents.single.caloriesPer100, 400);
        expect(after.favourites.single.caloriesPer100, 400);
        expect(after.favourites.single.isFavourite, isTrue);
        expect(after.recipes.single.totalCalories, 120);
        expect(after.recipes.single.facts!.fiber, closeTo(14, 0.001));
        final entry = after.todayEntries.single;
        expect(entry.foodName, 'Rye crisps');
        expect(entry.calories, 380);
        expect(entry.facts, isNull);
      });

      test('gives the diary the fibre it didn\'t know', () async {
        await store.updateCustomFood(
          changed(facts: const NutrientFacts(fiber: 14)),
        );
        final entry = (await reopened()).todayEntries.single;
        expect(entry.foodName, 'Rye crisps');
        expect(entry.gramsOf(Nutrient.fiber), 14);
      });

      test('the same when it was saved with the fields left empty', () async {
        // As a food typed in today is, with only some of them filled in.
        await store.updateCustomFood(
          changed(facts: const NutrientFacts(sugar: 2)),
        );
        await log(store.customFoods.single);
        await store.updateCustomFood(
          changed(facts: const NutrientFacts(sugar: 3, salt: 1.2)),
        );
        for (final entry in (await reopened()).todayEntries) {
          expect(entry.gramsOf(Nutrient.salt), closeTo(1.2, 0.001));
          // Known already, and what was eaten then.
          expect(entry.gramsOf(Nutrient.sugar), closeTo(2, 0.001));
        }
        expect(store.todayEntries, hasLength(2));
      });

      test('is found by its barcode, with or without the zero', () {
        expect(store.customFoodFor('0123456789012'), crisps);
        expect(store.customFoodFor(' 123456789012'), crisps);
        expect(store.customFoodFor('123456789013'), isNull);
        expect(store.customFoodFor(''), isNull);
      });

      test('disappears from the lists and stays in the diary', () async {
        await store.deleteCustomFood(crisps.id);
        final after = await reopened();
        expect(after.customFoods, isEmpty);
        expect(after.recents, isEmpty);
        expect(after.favourites, isEmpty);
        expect(after.customFoodFor('0123456789012'), isNull);
        expect(after.todayEntries.single.calories, 380);
        expect(after.recipes.single.totalCalories, 114);
      });
    });

    test('the table for a spreadsheet leaves the unknown empty', () async {
      await log(_bread(facts: const NutrientFacts(fiber: 7, salt: 0.35)), 200);
      final [head, row] = ExportService.foodRows(store.todayEntries);
      final cells = Map.fromIterables(head, row);
      expect(cells['fiber_g'], '14.0');
      expect(cells['salt_g'], '0.70');
      expect(cells['sugar_g'], '');
      expect(cells['fat_g'], '6.0');
    });
  });
}
