// The number fields of the goals, the calculator, a custom food, a recipe and
// an activity: decimal commas, pounds and feet, empty fields and nonsense.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/models/nutrition_goals.dart';
import 'package:simple_plate/models/recipe.dart';
import 'package:simple_plate/models/serving_unit.dart';
import 'package:simple_plate/models/user_profile.dart';
import 'package:simple_plate/screens/goals/goals_screen.dart';
import 'package:simple_plate/screens/goals/tdee_calculator_sheet.dart';
import 'package:simple_plate/screens/log/create_custom_food_screen.dart';
import 'package:simple_plate/screens/log/create_recipe_screen.dart';
import 'package:simple_plate/screens/onboarding/onboarding_screen.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/services/subscription_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/ui/theme/appearance.dart';
import 'package:simple_plate/utils/weight_math.dart';
import 'package:simple_plate/widgets/activity_section.dart';
import 'package:simple_plate/widgets/amount_editor.dart';
import 'package:simple_plate/widgets/edit_entry_sheet.dart';
import 'package:simple_plate/widgets/meal_section.dart';

import '../helpers/ui_harness.dart';

const _bread = FoodItem(
  id: 'bread',
  name: 'Bread',
  caloriesPer100: 240,
  proteinPer100: 11,
  carbsPer100: 40,
  fatPer100: 3,
);

final _en = lookupAppLocalizations(const Locale('en'));

Future<FoodStore> _pump(
  WidgetTester t,
  Widget home, {
  Future<void> Function(FoodStore store)? seed,
  Locale? locale,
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
        ChangeNotifierProvider.value(value: SubscriptionService.instance),
      ],
      child: MaterialApp(
        theme: buildPlateTheme(Brightness.light),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await settle(t);
  return store;
}

Finder _field(String label) => find.byWidgetPredicate(
  (w) => w is TextField && w.decoration?.labelText == label,
);

String _text(WidgetTester t, String label) =>
    t.widget<TextField>(_field(label)).controller!.text;

Future<void> _type(WidgetTester t, String label, String text) async {
  await t.ensureVisible(_field(label));
  await t.enterText(_field(label), text);
  await settle(t);
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await settle(t);
  await t.tap(f);
  await settle(t);
}

/// A screen with one button that calls [open].
Widget _opener(void Function(BuildContext context) open) => Scaffold(
  body: Builder(
    builder: (context) =>
        TextButton(onPressed: () => open(context), child: const Text('open')),
  ),
);

void main() {
  setUpAll(() async {
    await loadUiFonts();
    mockPlugins();
  });

  group('calculator', () {
    Future<FoodStore> open(
      WidgetTester t, {
      Future<void> Function(FoodStore store)? seed,
    }) async {
      final store = await _pump(
        t,
        _opener(TdeeCalculatorSheet.show),
        seed: seed,
      );
      await t.tap(find.text('open'));
      await settle(t);
      return store;
    }

    testWidgets('takes a decimal comma and a height in metres', (t) async {
      final store = await open(t);
      await _type(t, _en.fieldAge, '30');
      await _type(t, _en.fieldHeight, '1,80');
      await _type(t, _en.fieldWeight, '80,5');
      await _tap(t, find.text(_en.calculate));
      await _tap(t, find.text(_en.applyGoals));
      expect(store.userProfile!.heightCm, 180);
      expect(store.userProfile!.weightKg, 80.5);
    });

    testWidgets('asks for pounds, feet and inches when weighing in pounds', (
      t,
    ) async {
      final store = await open(t, seed: (s) => s.setWeightUnit(WeightUnit.lb));
      expect(find.text('lb'), findsOneWidget);
      await _type(t, _en.fieldAge, '30');
      await _type(t, _en.fieldHeight, '5');
      final inches = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.suffixText == 'in',
      );
      await t.enterText(inches, '11');
      await _type(t, _en.fieldWeight, '180');
      await _tap(t, find.text(_en.calculate));
      await _tap(t, find.text(_en.applyGoals));
      expect(store.userProfile!.heightCm, closeTo(180.34, 0.01));
      expect(store.userProfile!.weightKg, closeTo(81.65, 0.01));
    });

    testWidgets('starts with the last weigh-in', (t) async {
      await open(
        t,
        seed: (s) async {
          await s.saveUserProfile(
            const UserProfile(
              age: 30,
              sex: BiologicalSex.female,
              heightCm: 170,
              weightKg: 90,
              activityLevel: ActivityLevel.light,
              weightGoal: WeightGoal.lose,
            ),
          );
          await s.logWeight(82.5);
        },
      );
      expect(_text(t, _en.fieldWeight), '82.5');
      expect(_text(t, _en.fieldHeight), '170');
    });

    testWidgets('another weight than the last weigh-in is one', (t) async {
      final store = await open(
        t,
        seed: (s) async {
          await s.saveUserProfile(
            const UserProfile(
              age: 30,
              sex: BiologicalSex.female,
              heightCm: 170,
              weightKg: 74,
              activityLevel: ActivityLevel.light,
              weightGoal: WeightGoal.lose,
            ),
          );
          await s.logWeight(74);
        },
      );
      await _tap(t, find.text(_en.calculate));
      await _tap(t, find.text(_en.applyGoals));
      expect(store.weightLog.length, 1);

      await _tap(t, find.text('open'));
      await _type(t, _en.fieldWeight, '70');
      await _tap(t, find.text(_en.calculate));
      await _tap(t, find.text(_en.applyGoals));
      expect(store.latestWeight!.kg, 70);
      expect(store.profileNow!.weightKg, 70);
    });

    testWidgets('hides a result that belongs to other numbers', (t) async {
      await open(t);
      await _type(t, _en.fieldAge, '30');
      await _type(t, _en.fieldHeight, '180');
      await _type(t, _en.fieldWeight, '80');
      await _tap(t, find.text(_en.calculate));
      expect(find.text(_en.applyGoals), findsOneWidget);
      await _type(t, _en.fieldWeight, '60');
      expect(find.text(_en.applyGoals), findsNothing);
    });

    testWidgets('does not offer a child a diet, and says why', (t) async {
      final store = await open(t);
      await _type(t, _en.fieldAge, '14');
      await _type(t, _en.fieldHeight, '165');
      await _type(t, _en.fieldWeight, '60');
      await _tap(t, find.text(_en.goalLose));
      await _tap(t, find.text(_en.calculate));
      expect(find.text(_en.tdeeNoteMinor), findsOneWidget);
      await _tap(t, find.text(_en.applyGoals));
      final p = store.userProfile!;
      expect(store.goals.dailyCalories, p.tdee.round());
    });
  });

  group('goals', () {
    testWidgets('an empty field or a zero goal is not saved', (t) async {
      final store = await _pump(t, const GoalsScreen());
      for (final bad in ['', '0', 'abc', '99999999']) {
        await _type(t, _en.fieldCalories, bad);
        await _tap(t, find.text(_en.goalsSaveBtn));
        expect(store.goals.dailyCalories, 2000, reason: '"$bad"');
        expect(find.text(_en.tdeeInvalid), findsWidgets, reason: '"$bad"');
      }
      await _type(t, _en.fieldCalories, '1.850');
      await _tap(t, find.text(_en.goalsSaveBtn));
      expect(store.goals.dailyCalories, 1850);
    });

    testWidgets('the fields follow goals that were set elsewhere', (t) async {
      final store = await _pump(t, const GoalsScreen());
      await t.runAsync(
        () => store.saveGoals(
          const NutritionGoals(
            dailyCalories: 1700,
            proteinGrams: 120,
            carbsGrams: 170,
            fatGrams: 57,
          ),
        ),
      );
      await settle(t);
      await t.ensureVisible(_field(_en.fieldCalories));
      expect(_text(t, _en.fieldCalories), '1700');
      expect(_text(t, _en.fieldProtein), '120');
      await _tap(t, find.text(_en.goalsSaveBtn));
      expect(store.goals.dailyCalories, 1700);
    });

    testWidgets('the welcome screens do not go on without a goal', (t) async {
      final store = await _pump(t, const OnboardingScreen());
      await _tap(t, find.text(_en.getStarted));
      await _type(t, _en.fieldCalories, '');
      await _tap(t, find.text(_en.continueLabel));
      expect(find.text(_en.letsGo).hitTestable(), findsNothing);
      await _type(t, _en.fieldCalories, '1900');
      await _tap(t, find.text(_en.continueLabel));
      expect(find.text(_en.letsGo).hitTestable(), findsOneWidget);
      expect(store.goals.dailyCalories, 2000);
    });
  });

  testWidgets('a custom food takes decimal commas', (t) async {
    final store = await _pump(
      t,
      const CreateCustomFoodScreen(defaultMeal: MealType.lunch),
    );
    final fields = find.byType(TextFormField);
    // Name, brand, then the four values per 100 g.
    await t.enterText(fields.at(0), 'Oat drink');
    for (final (i, v) in ['46,5', '1,0', '6,7', '1,5'].indexed) {
      await t.enterText(fields.at(i + 2), v);
    }
    await settle(t);
    await _tap(t, find.text(_en.saveAndLog));
    final food = store.customFoods.single;
    expect(food.caloriesPer100, 46.5);
    expect(food.proteinPer100, 1);
    expect(food.carbsPer100, 6.7);
    expect(food.fatPer100, 1.5);
  });

  testWidgets('a recipe keeps half grams and refuses an empty amount', (
    t,
  ) async {
    const recipe = Recipe(
      id: 'r',
      name: 'Toast',
      servings: 2,
      ingredients: [RecipeIngredient(item: _bread, grams: 12.5)],
    );
    final store = await _pump(
      t,
      const CreateRecipeScreen(existing: recipe),
      seed: (s) => s.saveRecipe(recipe),
    );
    final grams = find.byWidgetPredicate(
      (w) => w is TextField && w.controller?.text == '12.5',
    );
    expect(grams, findsOneWidget);
    final ctrl = t.widget<TextField>(grams).controller!;

    ctrl.text = '';
    await _tap(t, find.text(_en.save));
    expect(find.text(_en.enterValidNumber), findsOneWidget);
    expect(store.recipes.single.ingredients.single.grams, 12.5);

    ctrl.text = '7,5';
    await _tap(t, find.text(_en.save));
    expect(store.recipes.single.ingredients.single.grams, 7.5);
  });

  testWidgets('an activity uses the last weigh-in and refuses nonsense', (
    t,
  ) async {
    final store = await _pump(
      t,
      const Scaffold(body: SingleChildScrollView(child: ActivitySection())),
      seed: (s) => s.logWeight(100),
    );
    await _tap(t, find.text(_en.addActivity));
    await _tap(t, find.text(_en.actWalking));
    await _type(t, _en.durationLabel, '99999');
    await _tap(t, find.text(_en.logActivityTitle).last);
    expect(store.todayActivities, isEmpty);

    await _type(t, _en.durationLabel, '60');
    await _tap(t, find.text(_en.logActivityTitle).last);
    // MET 3.5 for an hour at 100 kg, not at the default 70.
    expect(store.todayActivities.single.caloriesBurned, 350);
  });

  group('in German', () {
    testWidgets('an amount has a comma in the field and around it', (t) async {
      FoodAmount? amount;
      await _pump(
        t,
        Scaffold(
          body: AmountEditor(
            initial: const FoodAmount(1.5, ServingUnit.serving),
            servingSizeGrams: 35,
            onChanged: (a) => amount = a,
          ),
        ),
        locale: const Locale('de'),
      );
      String field() =>
          t.widget<TextField>(find.byType(TextField)).controller!.text;
      expect(field(), '1,5');
      expect(find.text('53 g (1,5 Portionen)'), findsOneWidget);

      // The buttons go on from what the field says.
      await t.tap(find.byTooltip('+0,5'));
      await t.pump();
      expect(field(), '2');
      await t.tap(find.byTooltip('+0,5'));
      await t.pump();
      expect(field(), '2,5');
      expect(amount!.quantity, 2.5);

      // A point is still fine.
      await t.enterText(find.byType(TextField), '0.75');
      await t.pump();
      expect(amount!.quantity, 0.75);
      await t.tap(find.byTooltip('−0,5'));
      await t.pump();
      expect(field(), '0,25');
    });

    testWidgets('so do the nutrients of a food', (t) async {
      await _pump(
        t,
        const Scaffold(
          body: Column(
            children: [
              MacroDots(protein: 12.34, carbs: 30, fat: 0.5),
              NutrientRow(calories: 240.4, protein: 7.7, carbs: 1, fat: 0),
            ],
          ),
        ),
        locale: const Locale('de'),
      );
      expect(find.text('P 12,3g  C 30,0g  F 0,5g'), findsOneWidget);
      expect(find.text('7,7'), findsOneWidget);
      expect(find.text('240'), findsOneWidget);
    });
  });
}
