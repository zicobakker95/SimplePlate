// The faster ways to log, as they are tapped: one-tap repeats, the meal and
// day above the lists, undo, half servings, "same as yesterday" and copying a
// day from the history.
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
import 'package:simple_plate/screens/home/today_screen.dart';
import 'package:simple_plate/screens/log/add_food_screen.dart';
import 'package:simple_plate/screens/log/food_detail_screen.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/ui/theme/appearance.dart';
import 'package:simple_plate/widgets/amount_editor.dart';
import 'package:simple_plate/widgets/meal_section.dart';

import '../helpers/ui_harness.dart';

const _bread = FoodItem(
  id: 'bread',
  name: 'Wholemeal bread',
  caloriesPer100: 240,
  proteinPer100: 11,
  carbsPer100: 40,
  fatPer100: 3,
  servingSizeGrams: 35,
);

const _soup = Recipe(
  id: 'soup',
  name: 'Pea soup',
  servings: 4,
  ingredients: [RecipeIngredient(item: _bread, grams: 800)],
);

DateTime _daysAgo(int days) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - days, 12);
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  setUpAll(() async {
    await loadUiFonts();
    mockPlugins();
  });

  Future<FoodStore> pump(
    WidgetTester t,
    Widget home, {
    Future<void> Function(FoodStore)? seed,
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

  Future<void> open(WidgetTester t, Widget screen) async {
    t
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    await settle(t);
  }

  Future<void> logBread(FoodStore s, {int daysAgo = 1}) => s.logFood(
    _bread,
    70,
    MealType.breakfast,
    at: _daysAgo(daysAgo),
    unit: ServingUnit.serving,
    promptReview: false,
  );

  group('the add screen', () {
    testWidgets('logs a usual food again with one tap, and undoes it', (
      t,
    ) async {
      final store = await pump(t, const TodayScreen(), seed: logBread);
      await open(t, const AddFoodScreen(defaultMeal: MealType.breakfast));

      expect(find.text('2 servings  ·  168 kcal'), findsOneWidget);
      await t.tap(find.byTooltip(en.addToMeal(en.mealBreakfast)));
      await settle(t);

      final e = store.todayEntries.single;
      expect(e.servingGrams, 70);
      expect(e.unit, ServingUnit.serving);
      expect(e.meal, MealType.breakfast);
      expect(find.byType(AddFoodScreen), findsOneWidget, reason: 'stays open');

      await t.tap(find.text(en.undo).hitTestable());
      await settle(t);
      expect(store.todayEntries, isEmpty);
      expect(store.yesterdayEntries, hasLength(1));
    });

    testWidgets('the meal chip decides where it goes', (t) async {
      final store = await pump(t, const TodayScreen(), seed: logBread);
      await open(t, const AddFoodScreen(defaultMeal: MealType.breakfast));

      final dinner = find.widgetWithText(PtChoiceChip, en.mealDinner);
      await t.ensureVisible(dinner);
      await t.tap(dinner);
      await settle(t);
      // Nothing usual at dinner yet, so the bread is listed as recent.
      expect(find.text(en.sectionRecent.toUpperCase()), findsOneWidget);
      await t.tap(find.byTooltip(en.addToMeal(en.mealDinner)));
      await settle(t);
      expect(store.todayEntries.single.meal, MealType.dinner);
    });

    testWidgets('logs to an earlier day', (t) async {
      final store = await pump(
        t,
        const TodayScreen(),
        seed: (s) => logBread(s, daysAgo: 5),
      );
      await open(
        t,
        AddFoodScreen(defaultMeal: MealType.breakfast, day: _daysAgo(1)),
      );
      expect(find.text(en.yesterday), findsOneWidget);
      await t.tap(find.byTooltip(en.addToMeal(en.mealBreakfast)));
      await settle(t);
      expect(store.todayEntries, isEmpty);
      expect(store.yesterdayEntries.single.loggedAt.hour, 8);
      expect(
        find.textContaining('· ${en.yesterday}').hitTestable(),
        findsOneWidget,
        reason: 'the toast says which day',
      );
    });

    testWidgets('the day chip opens a calendar without future days', (t) async {
      await pump(t, const AddFoodScreen(), seed: logBread);
      await t.tap(find.text(en.today));
      await settle(t);
      final picker = t.widget<DatePickerDialog>(find.byType(DatePickerDialog));
      final now = DateTime.now();
      expect(DateUtils.isSameDay(picker.lastDate, now), isTrue);
      expect(DateUtils.isSameDay(picker.initialDate, now), isTrue);
    });

    testWidgets('a new user can quick add straight away', (t) async {
      final store = await pump(t, const AddFoodScreen());
      expect(find.text(en.searchStartTitle), findsOneWidget);
      await t.tap(find.text(en.quickAddCalories));
      await settle(t);
      await t.enterText(
        find.widgetWithText(TextField, en.fieldCalories).last,
        '350',
      );
      await settle(t);
      final log = find.widgetWithText(PtButton, en.logAction);
      await t.ensureVisible(log);
      await t.tap(log);
      await settle(t);
      expect(store.todayEntries.single.calories, closeTo(350, 0.5));
      expect(store.todayEntries.single.meal, MealType.breakfast);
    });

    testWidgets('picking an ingredient has no day, meal or one-tap log', (
      t,
    ) async {
      await pump(t, const AddFoodScreen(pickMode: true), seed: logBread);
      expect(find.text(en.today), findsNothing);
      expect(find.text(en.quickAddCalories), findsNothing);
      expect(find.byTooltip(en.addToMeal(en.mealBreakfast)), findsNothing);
      expect(find.text('Wholemeal bread'), findsOneWidget);
    });

    testWidgets('a recipe takes one and a half servings, not zero', (t) async {
      final store = await pump(
        t,
        const TodayScreen(),
        seed: (s) => s.saveRecipe(_soup),
      );
      await open(t, const AddFoodScreen(defaultMeal: MealType.lunch));
      await t.tap(find.text(en.tabRecipes));
      await settle(t);
      await t.tap(find.text('Pea soup'));
      await settle(t);

      final field = find.descendant(
        of: find.byType(PtDialog),
        matching: find.byType(TextField),
      );
      final button = find
          .descendant(
            of: find.byType(PtDialog),
            matching: find.byType(PtButton),
          )
          .last;
      await t.enterText(field, '0');
      await settle(t);
      expect(t.widget<PtButton>(button).onPressed, isNull);
      await t.enterText(field, '1,5');
      await settle(t);
      await t.tap(button);
      await settle(t);
      expect(store.todayEntries.single.servingGrams, 300);
      expect(store.todayEntries.single.meal, MealType.lunch);
    });
  });

  group('the food screen', () {
    testWidgets('steps by half a serving and never below one step', (t) async {
      FoodAmount? got;
      await pump(
        t,
        Scaffold(
          body: AmountEditor(
            initial: const FoodAmount(1, ServingUnit.serving),
            servingSizeGrams: 35,
            onChanged: (a) => got = a,
          ),
        ),
      );
      await t.tap(find.byTooltip('+0.5'));
      await settle(t);
      expect(got!.quantity, 1.5);
      expect(find.text('53 g (1.5 servings)'), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await t.tap(find.byTooltip('−0.5'));
        await settle(t);
      }
      expect(got!.quantity, 0.5, reason: 'the minus stops at the last step');

      // To grams keeps the amount; another unit starts at one.
      await t.tap(find.widgetWithText(PtChoiceChip, en.unitGram));
      await settle(t);
      expect((got!.quantity, got!.unit), (17.5, ServingUnit.grams));
      await t.tap(find.widgetWithText(PtChoiceChip, en.unitCup));
      await settle(t);
      expect((got!.quantity, got!.unit), (1, ServingUnit.cup));

      await t.enterText(find.byType(TextField), '');
      await settle(t);
      expect(got, isNull);
    });

    testWidgets('grams typed before choosing grams stay as typed', (t) async {
      FoodAmount? got;
      await pump(
        t,
        Scaffold(
          body: AmountEditor(
            initial: const FoodAmount(1, ServingUnit.serving),
            servingSizeGrams: 250,
            onChanged: (a) => got = a,
          ),
        ),
      );
      await t.enterText(find.byType(TextField), '250');
      await settle(t);
      expect(got, isNull, reason: '250 servings is no meal');
      expect(find.text(en.enterValidNumber), findsOneWidget);
      await t.tap(find.widgetWithText(PtChoiceChip, en.unitGram));
      await settle(t);
      expect((got!.quantity, got!.unit), (250, ServingUnit.grams));
    });

    testWidgets('logs to the day it was opened for', (t) async {
      final store = await pump(t, const Scaffold());
      await open(t, const Scaffold());
      await open(
        t,
        FoodDetailScreen(
          item: _bread,
          defaultMeal: MealType.dinner,
          day: _daysAgo(1),
        ),
      );
      expect(find.text(en.yesterday), findsOneWidget);
      await t.ensureVisible(find.byType(PtButton).last);
      await t.tap(find.byType(PtButton).last);
      await settle(t);
      final e = store.yesterdayEntries.single;
      expect(e.servingGrams, 35);
      expect(e.loggedAt.hour, 19);
    });
  });

  group('same as yesterday', () {
    FoodEntry entry(MealType meal, String name) => FoodEntry(
      id: name,
      foodItemId: name,
      foodName: name,
      servingGrams: 100,
      caloriesPer100: 210,
      proteinPer100: 1,
      carbsPer100: 1,
      fatPer100: 1,
      meal: meal,
      loggedAt: _daysAgo(1),
    );

    testWidgets('is offered for an empty meal only', (t) async {
      List<FoodEntry>? copied;
      final oats = entry(MealType.breakfast, 'Oats');
      final milk = entry(MealType.breakfast, 'Milk');
      Widget section(List<FoodEntry> entries) => Scaffold(
        body: MealSection(
          meal: MealType.breakfast,
          entries: entries,
          onAdd: () {},
          onDelete: (_) {},
          yesterday: [oats, milk],
          onCopy: (e) => copied = e,
        ),
      );
      await pump(t, section(const []));
      expect(find.text('Oats, Milk'), findsOneWidget);
      expect(find.text('420 kcal'), findsOneWidget);
      await t.tap(find.text(en.sameAsYesterday));
      await settle(t);
      expect(copied, [oats, milk]);

      await pump(t, section([milk]));
      expect(find.text(en.sameAsYesterday), findsNothing);
    });
  });

  group('the day sheet', () {
    Future<FoodStore> openDay(WidgetTester t, int daysAgo) async {
      final store = await pump(t, const Scaffold(), seed: logBread);
      showDaySheet(t.element(find.byType(Scaffold)), _daysAgo(daysAgo));
      await settle(t);
      return store;
    }

    testWidgets('copies a day to today and takes it back', (t) async {
      final store = await openDay(t, 1);
      await t.tap(find.widgetWithText(PtButton, en.copyToToday));
      await settle(t);
      expect(store.todayEntries.single.foodName, 'Wholemeal bread');
      expect(find.text(en.copiedToToday(1)), findsOneWidget);
      await t.tap(find.text(en.undo));
      await settle(t);
      expect(store.todayEntries, isEmpty);
    });

    testWidgets('adds food to that day, starting at the empty meal', (t) async {
      await openDay(t, 1);
      await t.tap(find.widgetWithText(PtButton, en.addFoodTitle));
      await settle(t);
      final screen = t.widget<AddFoodScreen>(find.byType(AddFoodScreen));
      expect(screen.defaultMeal, MealType.lunch);
      expect(DateUtils.isSameDay(screen.day, _daysAgo(1)), isTrue);
    });

    testWidgets('of today has nothing to copy to itself', (t) async {
      await openDay(t, 0);
      expect(find.text(en.copyToToday), findsNothing);
      expect(find.widgetWithText(PtButton, en.addFoodTitle), findsOneWidget);
    });
  });
}
