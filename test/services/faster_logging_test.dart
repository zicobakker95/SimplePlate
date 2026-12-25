// What makes logging quicker: the usual foods per meal, the amount of last
// time, copying meals and days, and logging to a day that is over.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/models/recipe.dart';
import 'package:simple_plate/models/serving_unit.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';

FoodItem _food(
  String id, {
  double kcal = 100,
  double? serving,
  bool custom = false,
}) => FoodItem(
  id: id,
  name: id,
  caloriesPer100: kcal,
  proteinPer100: 1,
  carbsPer100: 1,
  fatPer100: 1,
  servingSizeGrams: serving,
  isCustom: custom,
);

Future<FoodStore> _store([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  return FoodStore(await StorageService.init());
}

DateTime _daysAgo(int days, [int hour = 12]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - days, hour);
}

String _key(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> log(
    FoodStore s,
    FoodItem item,
    MealType meal, {
    int daysAgo = 0,
    double grams = 100,
    ServingUnit unit = ServingUnit.grams,
  }) => s.logFood(
    item,
    grams,
    meal,
    at: daysAgo == 0 ? null : _daysAgo(daysAgo),
    unit: unit,
    promptReview: false,
  );

  group('usual foods', () {
    test('belong to a meal, the most frequent first', () async {
      final s = await _store();
      final oats = _food('oats');
      final toast = _food('toast');
      final soup = _food('soup');
      for (final d in [1, 2, 3]) {
        await log(s, oats, MealType.breakfast, daysAgo: d);
      }
      await log(s, toast, MealType.breakfast, daysAgo: 1);
      await log(s, soup, MealType.lunch, daysAgo: 1);

      expect(s.usualsFor(MealType.breakfast).map((f) => f.id), [
        'oats',
        'toast',
      ]);
      expect(s.usualsFor(MealType.lunch).map((f) => f.id), ['soup']);
      expect(s.usualsFor(MealType.dinner), isEmpty);
      expect(s.usualsFor(MealType.breakfast, limit: 1), hasLength(1));
    });

    test('a new habit overtakes an old one', () async {
      final s = await _store();
      for (final d in [50, 51, 52, 53]) {
        await log(s, _food('old'), MealType.breakfast, daysAgo: d);
      }
      await log(s, _food('new'), MealType.breakfast, daysAgo: 1);
      expect(s.usualsFor(MealType.breakfast).first.id, 'new');
    });

    test('what was last eaten months ago is gone', () async {
      final s = await _store();
      await log(s, _food('old'), MealType.breakfast, daysAgo: 90);
      expect(s.usualsFor(MealType.breakfast), isEmpty);
    });

    test('an edited custom food comes back with its new values', () async {
      final s = await _store();
      final soup = _food('custom-1', custom: true);
      await s.addCustomFood(soup);
      await log(s, soup, MealType.lunch, daysAgo: 1);
      final edited = _food('custom-1', kcal: 250, custom: true);
      await s.deleteCustomFood('custom-1');
      await s.addCustomFood(edited);
      expect(s.usualsFor(MealType.lunch).single.caloriesPer100, 250);
    });

    test('the same quick add twice is one food', () async {
      final s = await _store();
      FoodItem quick(int n) => FoodItem(
        id: 'quick-$n',
        name: 'Coffee',
        caloriesPer100: 60,
        proteinPer100: 0,
        carbsPer100: 0,
        fatPer100: 0,
      );
      await log(s, quick(1), MealType.snack, daysAgo: 2);
      await log(s, quick(2), MealType.snack, daysAgo: 1);
      expect(s.usualsFor(MealType.snack), hasLength(1));
      expect(s.recents, hasLength(2));
      expect(s.recentsExcept(const []), hasLength(1));
    });

    test('recents leave out what is already shown', () async {
      final s = await _store();
      await log(s, _food('a'), MealType.lunch);
      await log(s, _food('b'), MealType.dinner);
      expect(s.recentsExcept(s.usualsFor(MealType.lunch)).map((f) => f.id), [
        'b',
      ]);
    });
  });

  group('the amount of last time', () {
    test('a new food starts on one serving, or 100 g', () async {
      final s = await _store();
      final serving = s.amountFor(_food('bread', serving: 35));
      expect((serving.quantity, serving.unit), (1, ServingUnit.serving));
      final grams = s.amountFor(_food('rice'));
      expect((grams.quantity, grams.unit), (100, ServingUnit.grams));
    });

    test('keeps the unit it was typed in', () async {
      final s = await _store();
      final bread = _food('bread', serving: 35);
      await log(
        s,
        bread,
        MealType.breakfast,
        grams: 70,
        unit: ServingUnit.serving,
      );
      var a = s.amountFor(bread);
      expect((a.quantity, a.unit), (2, ServingUnit.serving));

      await log(s, bread, MealType.lunch, grams: 12.5);
      a = s.amountFor(bread);
      expect((a.quantity, a.unit), (12.5, ServingUnit.grams));
    });

    test('looks at when it was eaten, not when it was typed', () async {
      final s = await _store();
      await log(s, _food('rice'), MealType.dinner, grams: 150);
      await log(s, _food('rice'), MealType.dinner, grams: 999, daysAgo: 3);
      expect(s.amountFor(_food('rice')).quantity, 150);
    });

    test('a food that lost its serving size keeps the grams', () async {
      final s = await _store();
      await log(
        s,
        _food('bread', serving: 35),
        MealType.lunch,
        grams: 70,
        unit: ServingUnit.serving,
      );
      final a = s.amountFor(_food('bread'));
      expect((a.quantity, a.unit), (70, ServingUnit.grams));
    });

    test('a recipe remembers half servings', () async {
      final s = await _store();
      final recipe = Recipe(
        id: 'r',
        name: 'Soup',
        servings: 4,
        ingredients: [RecipeIngredient(item: _food('pea'), grams: 800)],
      );
      final e = await s.logRecipe(
        recipe,
        1.5,
        MealType.dinner,
        promptReview: false,
      );
      expect(e.servingGrams, 300);
      final a = s.amountFor(recipe.toFoodItem());
      expect((a.quantity, a.unit), (1.5, ServingUnit.serving));
    });
  });

  group('entries saved by the store version', () {
    test('open without a unit and keep their grams', () async {
      final now = DateTime.now();
      final s = await _store({
        'sp.entries.v1': [
          jsonEncode({
            'id': 'e1',
            'foodItemId': 'bread',
            'foodName': 'Bread',
            'foodBrand': '',
            'servingGrams': 87.5,
            'caloriesPer100': 240,
            'proteinPer100': 11,
            'carbsPer100': 40,
            'fatPer100': 3,
            'meal': 'lunch',
            'loggedAt': now.toIso8601String(),
          }),
        ],
      });
      final e = s.todayEntries.single;
      expect(e.unit, ServingUnit.grams);
      expect(e.amount.text, '87.5');
      expect(s.amountFor(_food('bread')).quantity, 87.5);
    });
  });

  group('copying', () {
    test('a meal goes to today with new ids, and can be undone', () async {
      final s = await _store();
      await log(s, _food('a', serving: 30), MealType.dinner, daysAgo: 1);
      await log(s, _food('b'), MealType.dinner, daysAgo: 1);
      final before = s.allEntries.length;

      final copies = await s.copyEntries(s.yesterdayEntries);
      expect(copies, hasLength(2));
      expect(s.todayEntries.map((e) => e.foodName), ['a', 'b']);
      expect(s.todayEntries.first.servingSizeGrams, 30);
      expect(s.allEntries.map((e) => e.id).toSet(), hasLength(before + 2));

      await s.deleteEntries({for (final c in copies) c.id});
      expect(s.todayEntries, isEmpty);
      expect(s.yesterdayEntries, hasLength(2));
    });

    test('keeps the hour, but never lies in the future', () async {
      final s = await _store();
      await log(s, _food('a'), MealType.dinner, daysAgo: 2);
      final source = s.allEntries.toList();

      final past = await s.copyEntries(source, to: _daysAgo(1, 0));
      expect(past.single.loggedAt, _daysAgo(1));

      final today = await s.copyEntries([
        source.single.copyWith(loggedAt: _daysAgo(2, 23)),
      ]);
      final now = DateTime.now();
      expect(today.single.loggedAt.isAfter(now), isFalse);
      expect(_key(today.single.loggedAt), _key(now));
    });

    test('nothing to copy changes nothing', () async {
      final s = await _store();
      expect(await s.copyEntries(const []), isEmpty);
      expect(await s.copyYesterdayEntries(), 0);
      expect(s.streak, 0);
    });
  });

  group('an entry can be corrected', () {
    test('amount, unit and meal, on the same day', () async {
      final s = await _store();
      await log(s, _food('bread', serving: 35), MealType.lunch, daysAgo: 1);
      final e = s.yesterdayEntries.single;
      await s.updateEntryServing(
        e.id,
        70,
        unit: ServingUnit.serving,
        meal: MealType.dinner,
      );
      final after = s.yesterdayEntries.single;
      expect(after.id, e.id);
      expect(after.meal, MealType.dinner);
      expect(after.amount.text, '2');
      expect(after.loggedAt, e.loggedAt);
      expect(after.calories, 70);
    });
  });

  group('the streak', () {
    test('filling in yesterday repairs it', () async {
      final s = await _store();
      await log(s, _food('a'), MealType.lunch, daysAgo: 2);
      await log(s, _food('a'), MealType.lunch);
      expect(s.streak, 1);
      await log(s, _food('a'), MealType.lunch, daysAgo: 1);
      expect(s.streak, 3);
    });

    test('an old entry never shortens a longer one', () async {
      final now = DateTime.now();
      final s = await _store({
        'sp.streak.v1': 40,
        'sp.lastLogged.v1': _key(DateTime(now.year, now.month, now.day - 1)),
      });
      expect(s.streak, 40);
      await log(s, _food('a'), MealType.lunch, daysAgo: 5);
      expect(s.streak, 40);
      await log(s, _food('a'), MealType.lunch);
      expect(s.streak, 41);
      await log(s, _food('a'), MealType.lunch);
      expect(s.streak, 41, reason: 'once a day');
    });
  });

  group('the streak after deleting', () {
    Future<FoodStore> week() async {
      final s = await _store();
      for (final day in [6, 5, 4, 3, 2, 1, 0]) {
        await log(s, _food('a'), MealType.lunch, daysAgo: day);
      }
      expect(s.streak, 7);
      return s;
    }

    Future<void> clear(FoodStore s, List<int> days) => s.deleteEntries({
      for (final e in s.allEntries)
        if (days.any((d) => _key(e.loggedAt) == _key(_daysAgo(d)))) e.id,
    });

    test('today only loses today', () async {
      final s = await week();
      await clear(s, [0]);
      expect(s.streak, 6);
      await log(s, _food('a'), MealType.lunch);
      expect(s.streak, 7);
    });

    test('a day in the middle leaves what came after it', () async {
      final s = await week();
      await clear(s, [3]);
      expect(s.streak, 3);
      await log(s, _food('a'), MealType.lunch, daysAgo: 3);
      expect(s.streak, 7, reason: 'filled in again');
    });

    test('the last day and one before it, at once', () async {
      final s = await week();
      await clear(s, [0, 2]);
      expect(s.streak, 1);
    });

    test('one of two entries on a day changes nothing', () async {
      final s = await week();
      final second = await s.logFood(
        _food('b'),
        100,
        MealType.dinner,
        promptReview: false,
      );
      await s.deleteEntry(second.id);
      expect(s.streak, 7);
    });

    test('a day before the streak changes nothing', () async {
      final s = await week();
      await log(s, _food('a'), MealType.lunch, daysAgo: 9);
      await clear(s, [9]);
      expect(s.streak, 7);
    });

    test('everything leaves nothing, also after a restart', () async {
      final s = await week();
      await clear(s, [0, 1, 2, 3, 4, 5, 6]);
      expect(s.streak, 0);
      expect(FoodStore(await StorageService.init()).streak, 0);
    });
  });

  group('a food that was edited since', () {
    Recipe soup(double kcal) => Recipe(
      id: 'soup',
      name: 'soup',
      servings: 1,
      ingredients: [
        RecipeIngredient(item: _food('peas', kcal: kcal), grams: 100),
      ],
    );

    test('a recipe is offered with its new values everywhere', () async {
      final s = await _store();
      await s.saveRecipe(soup(100));
      await s.logRecipe(soup(100), 1, MealType.lunch, promptReview: false);
      await s.toggleFavourite(s.recents.first);
      await s.saveRecipe(soup(300));

      expect(s.recents.first.caloriesPer100, 300);
      expect(s.favourites.single.caloriesPer100, 300);
      expect(s.favourites.single.isFavourite, isTrue);
      expect(s.recentsExcept(const []).first.caloriesPer100, 300);
      expect(s.localMatches('soup').first.caloriesPer100, 300);
      expect(s.usualsFor(MealType.lunch).first.caloriesPer100, 300);
      expect(s.allEntries.single.caloriesPer100, 100, reason: 'history stays');
    });

    test('one that was deleted keeps the values it had', () async {
      final s = await _store();
      await s.saveRecipe(soup(100));
      await s.logRecipe(soup(100), 1, MealType.lunch, promptReview: false);
      await s.deleteRecipe('soup');
      expect(s.recents.first.caloriesPer100, 100);
    });
  });

  test('an amount that is no longer allowed is not offered again', () async {
    final s = await _store();
    await log(s, _food('rice'), MealType.lunch, daysAgo: 2, grams: 180);
    await log(s, _food('rice'), MealType.lunch, daysAgo: 1, grams: 18000);
    expect(s.amountFor(_food('rice')).quantity, 180);
    await log(s, _food('salt'), MealType.lunch, daysAgo: 1, grams: 18000);
    expect(s.amountFor(_food('salt')).quantity, 100);
  });

  group('water', () {
    test('yesterday\'s glasses do not count today', () async {
      final now = DateTime.now();
      final s = await _store({
        'sp.water.date.v1': _key(DateTime(now.year, now.month, now.day - 1)),
        'sp.water.glasses.v1': 6,
      });
      expect(s.waterGlasses, 0);
      await s.addWater();
      expect(s.waterGlasses, 1);
      await s.removeWater();
      await s.removeWater();
      expect(s.waterGlasses, 0);
    });
  });
}
