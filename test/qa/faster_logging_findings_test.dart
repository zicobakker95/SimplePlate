// What QA found in the faster logging: each of these failed on pull request
// #18 as it was opened.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/models/recipe.dart';
import 'package:simple_plate/models/serving_unit.dart';
import 'package:simple_plate/screens/history/history_screen.dart';
import 'package:simple_plate/screens/home/home_shell.dart';
import 'package:simple_plate/screens/home/today_screen.dart';
import 'package:simple_plate/screens/log/add_food_screen.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/ui/theme/appearance.dart';
import 'package:simple_plate/widgets/amount_editor.dart';

import '../helpers/ui_harness.dart';

const _bread = FoodItem(
  id: 'bread',
  name: 'Bread',
  caloriesPer100: 240,
  proteinPer100: 11,
  carbsPer100: 40,
  fatPer100: 3,
  servingSizeGrams: 35,
);
const _oil = FoodItem(
  id: 'oil',
  name: 'Olive oil',
  caloriesPer100: 884,
  proteinPer100: 0,
  carbsPer100: 0,
  fatPer100: 100,
);

Recipe _soup(List<RecipeIngredient> ingredients) =>
    Recipe(id: 'soup', name: 'Pea soup', servings: 4, ingredients: ingredients);

DateTime _daysAgo(int days, [int hour = 12]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - days, hour);
}

Future<FoodStore> _pump(
  WidgetTester t,
  Widget home, {
  Future<void> Function(FoodStore store)? seed,
}) async {
  await usePhoneSurface(t);
  SharedPreferences.setMockInitialValues({'sp.onboarding.v1': true});
  final storage = (await t.runAsync(StorageService.init))!;
  final store = FoodStore(storage);
  await seed?.call(store);
  await t.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: store),
        ChangeNotifierProvider(create: (_) => AppearanceController(storage)),
      ],
      child: MaterialApp(
        theme: buildPlateTheme(Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await settle(t);
  return store;
}

Future<void> _open(WidgetTester t, Widget screen) async {
  t
      .state<NavigatorState>(find.byType(Navigator).first)
      .push(MaterialPageRoute<void>(builder: (_) => screen));
  await settle(t);
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  setUpAll(() async {
    await loadUiFonts();
    mockPlugins();
  });

  testWidgets('1. an edited recipe is logged from Recent as it is now', (
    t,
  ) async {
    final store = await _pump(
      t,
      const TodayScreen(),
      seed: (s) async {
        final before = _soup(const [
          RecipeIngredient(item: _bread, grams: 800),
        ]);
        await s.saveRecipe(before);
        await s.logRecipe(
          before,
          1,
          MealType.lunch,
          at: _daysAgo(1),
          promptReview: false,
        );
        await s.saveRecipe(
          _soup(const [
            RecipeIngredient(item: _bread, grams: 400),
            RecipeIngredient(item: _oil, grams: 40),
          ]),
        );
      },
    );
    final now = store.recipes.single.caloriesPerServing;

    // Dinner has no usual foods yet, so the soup is offered under Recent.
    await _open(t, const AddFoodScreen(defaultMeal: MealType.dinner));
    await t.tap(find.byTooltip(en.addToMeal(en.mealDinner)).first);
    await settle(t);

    expect(store.todayEntries.single.calories, closeTo(now, 1));
  });

  testWidgets('2. Undo can be tapped after logging from a day in History', (
    t,
  ) async {
    final store = await _pump(
      t,
      const HomeShell(),
      seed: (s) => s.logFood(
        _bread,
        70,
        MealType.lunch,
        at: _daysAgo(1),
        promptReview: false,
      ),
    );
    await t.tap(find.text(en.navHistory));
    await settle(t);
    showDaySheet(t.element(find.byType(HistoryScreen)), _daysAgo(1));
    await settle(t);
    await t.tap(find.text(en.addFoodTitle));
    await settle(t);
    await t.tap(find.text('Bread').hitTestable().first);
    await settle(t);
    await t.tap(find.byType(PtButton).hitTestable().last);
    await settle(t);

    expect(store.yesterdayEntries, hasLength(2));
    expect(find.text(en.undo).hitTestable(), findsWidgets);
  });

  testWidgets('3. taking an entry back also takes its streak back', (t) async {
    final store = await _pump(
      t,
      const TodayScreen(),
      seed: (s) async {
        for (final day in [5, 4, 3, 2]) {
          await s.logFood(
            _bread,
            70,
            MealType.lunch,
            at: _daysAgo(day),
            promptReview: false,
          );
        }
      },
    );
    expect(store.streak, 0);
    final entry = await store.logFood(
      _bread,
      70,
      MealType.lunch,
      at: _daysAgo(1),
      promptReview: false,
    );
    expect(store.streak, 5);
    await store.deleteEntry(entry.id);
    expect(store.streak, 0);
  });

  testWidgets('4. a recipe that weighs nothing is not logged as 0 g', (
    t,
  ) async {
    final store = await _pump(
      t,
      const TodayScreen(),
      seed: (s) => s.saveRecipe(
        const Recipe(
          id: 'empty',
          name: 'Empty',
          servings: 2,
          ingredients: [RecipeIngredient(item: _bread, grams: 0)],
        ),
      ),
    );
    await _open(t, const AddFoodScreen(defaultMeal: MealType.dinner));
    await t.tap(find.text(en.tabRecipes));
    await settle(t);
    await t.tap(find.text('Empty'));
    await settle(t);
    await t.tap(find.text(en.logAction), warnIfMissed: false);
    await settle(t);

    expect(store.todayEntries, isEmpty);
  });

  testWidgets('5. a copy of last night does not lie in the future', (t) async {
    final store = await _pump(
      t,
      const TodayScreen(),
      seed: (s) => s.logFood(
        _bread,
        70,
        MealType.dinner,
        at: _daysAgo(1, 23),
        promptReview: false,
      ),
    );
    await store.copyEntries(store.yesterdayEntries);
    expect(store.todayEntries.single.loggedAt.isAfter(DateTime.now()), isFalse);

    // Logged again with another amount: that is the one to remember.
    await store.logFood(_bread, 105, MealType.dinner, promptReview: false);
    expect(store.amountFor(_bread).gramsFor(35), 105);
  });

  testWidgets('6. switching the unit keeps the weight', (t) async {
    FoodAmount? got;
    await _pump(
      t,
      Scaffold(
        body: AmountEditor(
          initial: const FoodAmount(30, ServingUnit.teaspoon),
          servingSizeGrams: null,
          onChanged: (a) => got = a,
        ),
      ),
    );
    await t.tap(find.text(en.unitGram));
    await settle(t);
    expect(got?.gramsFor(null), 150);
  });
}
