// Fibre, sugar, saturated fat and salt on the screens: under a food, in the
// form for an own food, and what a day adds up to for free, Premium and young
// users. Also changing and deleting an own food, and scanning it again.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/l10n/app_localizations_de.dart';
import 'package:simple_plate/l10n/app_localizations_en.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/models/nutrient_facts.dart';
import 'package:simple_plate/models/user_profile.dart';
import 'package:simple_plate/screens/log/add_food_screen.dart';
import 'package:simple_plate/screens/log/barcode_screen.dart';
import 'package:simple_plate/screens/log/create_custom_food_screen.dart';
import 'package:simple_plate/screens/log/food_detail_screen.dart';
import 'package:simple_plate/screens/premium/premium_screen.dart';
import 'package:simple_plate/services/food_search_service.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/services/subscription_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/widgets/edit_entry_sheet.dart';
import 'package:simple_plate/widgets/nutrient_facts.dart';

import '../helpers/ui_harness.dart';

const _code = '8710000000000';
const _facts = NutrientFacts(
  fiber: 14,
  sugar: 2.4,
  saturatedFat: 0.3,
  salt: 0.6,
);

FoodItem _bread([NutrientFacts? facts]) => FoodItem(
  id: _code,
  name: 'Wholemeal bread',
  caloriesPer100: 250,
  proteinPer100: 9,
  carbsPer100: 42,
  fatPer100: 3,
  servingSizeGrams: 35,
  facts: facts,
);

const _own = FoodItem(
  id: 'custom-1',
  name: 'Rye crisps',
  caloriesPer100: 380,
  proteinPer100: 9,
  carbsPer100: 65,
  fatPer100: 1.5,
  isCustom: true,
  servingSizeGrams: 20,
  barcode: _code,
);

/// Knows [answer] and nothing else, without a database or a connection.
class _Source extends FoodSearchService {
  _Source(this.answer);
  final FoodItem? answer;
  int asked = 0;

  @override
  Future<FoodItem?> lookupBarcode(String barcode) async {
    asked++;
    return answer;
  }
}

void main() {
  final en = AppLocalizationsEn();
  late FoodStore store;

  setUpAll(() async {
    await loadUiFonts();
    mockPlugins();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = FoodStore(await StorageService.init());
    await SubscriptionService.instance.debugSetPremium(false);
  });
  tearDown(() => SubscriptionService.instance.debugSetPremium(false));

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    Size size = const Size(390, 844),
    double textScale = 1,
    Brightness brightness = Brightness.light,
    Locale? locale,
  }) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = size * 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: store,
        child: RepaintBoundary(
          key: shotKey,
          child: MaterialApp(
            key: UniqueKey(),
            debugShowCheckedModeBanner: false,
            theme: buildPlateTheme(brightness),
            locale: locale ?? testLocale ?? const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: home,
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Widget detail(FoodItem item, {FoodItem? answer}) => FoodDetailScreen(
    item: item,
    defaultMeal: MealType.lunch,
    searchService: _Source(answer),
  );

  Widget day() => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Consumer<FoodStore>(
            builder: (_, s, _) => DayNutrientsCard(entries: s.todayEntries),
          ),
        ],
      ),
    ),
  );

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pump();
    await tester.tap(what);
    await settle(tester);
  }

  Future<void> log(FoodItem item, double grams) =>
      store.logFood(item, grams, MealType.lunch, promptReview: false);

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  /// The value next to [label] in the card under a food.
  Finder valueOf(String label, String value) => find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(Row)).first,
    matching: find.text(value),
  );

  group('under a food', () {
    testWidgets('the four follow the amount', (tester) async {
      await log(_bread(_facts), 70);
      await show(tester, detail(_bread(_facts)));
      expect(valueOf(en.nutrientFiber, '9.8 g'), findsOneWidget);
      expect(valueOf(en.nutrientSugar, '1.7 g'), findsOneWidget);
      expect(valueOf(en.nutrientSalt, '0.42 g'), findsOneWidget);
      await shot(tester, 'nutrients_food');
      await tester.enterText(find.byType(TextField).first, '4');
      await settle(tester);
      expect(valueOf(en.nutrientFiber, '9.8 g'), findsNothing);
      expect(find.byType(PremiumScreen), findsNothing);
    });

    testWidgets('one the label leaves out says so', (tester) async {
      await show(tester, detail(_bread(const NutrientFacts(salt: 1))));
      expect(valueOf(en.nutrientFiber, en.nutrientUnknown), findsOneWidget);
      expect(find.text('0.0 g'), findsNothing);
    });

    testWidgets('nothing known, nothing shown', (tester) async {
      await show(tester, detail(_bread(const NutrientFacts())));
      expect(find.text(en.nutrientFiber), findsNothing);
    });

    testWidgets('a food from before this gets them while you look', (
      tester,
    ) async {
      await log(_bread(), 100);
      await show(tester, detail(_bread(), answer: _bread(_facts)));
      expect(find.text(en.nutrientFiber), findsOneWidget);
      expect(store.todayEntries.single.facts!.fiber, 14);
    });

    testWidgets('decimals follow the language', (tester) async {
      await log(_bread(_facts), 100);
      await show(tester, detail(_bread(_facts)), locale: const Locale('nl'));
      expect(find.text('0,60 g'), findsOneWidget);
    });

    testWidgets('they are there when you correct what you logged', (
      tester,
    ) async {
      await log(_bread(_facts), 100);
      await show(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  showEditEntrySheet(context, store.todayEntries.single),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tap(tester, find.text('go'));
      expect(valueOf(en.nutrientFiber, '14.0 g'), findsOneWidget);
      await shot(tester, 'nutrients_edit_entry');
      await tester.enterText(find.byType(TextField).first, '50');
      await settle(tester);
      expect(valueOf(en.nutrientFiber, '7.0 g'), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await settle(tester);
    });
  });

  group('an own food', () {
    Widget form({FoodItem? food, String? barcode}) => CreateCustomFoodScreen(
      defaultMeal: MealType.lunch,
      food: food,
      barcode: barcode,
    );

    Future<void> fill(WidgetTester tester) async {
      await tester.enterText(field(en.foodNameLabel), 'Rye crisps');
      await tester.enterText(field(en.fieldCalories), '380');
      await tester.enterText(field(en.fieldProtein), '9');
      await tester.enterText(field(en.fieldCarbohydrates), '65');
      await tester.enterText(field(en.fieldFat), '1,5');
    }

    testWidgets('takes the rest of the label, with a comma too', (
      tester,
    ) async {
      await show(tester, form(barcode: _code));
      expect(find.text(en.barcodeKept(_code)), findsOneWidget);
      await fill(tester);
      await tester.enterText(field(en.nutrientFiber), '14,5');
      await tester.enterText(field(en.nutrientSalt), '0.6');
      await settle(tester);
      await shot(tester, 'nutrients_form');
      await tap(tester, find.text(en.saveAndLog));
      final food = store.customFoods.single;
      expect(food.facts!.fiber, 14.5);
      expect(food.facts!.salt, 0.6);
      expect(food.facts!.sugar, isNull);
      expect(food.barcode, _code);
      expect(find.byType(FoodDetailScreen), findsOneWidget);
      expect(find.text(en.nutrientFiber), findsOneWidget);
    });

    testWidgets('left empty, they are unknown', (tester) async {
      await show(tester, form());
      await fill(tester);
      await tap(tester, find.text(en.saveAndLog));
      expect(store.customFoods.single.facts!.isEmpty, isTrue);
    });

    testWidgets('a part can\'t be more than its whole', (tester) async {
      await show(tester, form());
      await fill(tester);
      await tester.enterText(field(en.nutrientSugar), '70');
      await tester.enterText(field(en.nutrientSaturatedFat), '4');
      await tester.enterText(field(en.nutrientSalt), 'a lot');
      await tap(tester, find.text(en.saveAndLog));
      expect(find.text(en.sugarAboveCarbs), findsOneWidget);
      expect(find.text(en.saturatedAboveFat), findsOneWidget);
      expect(find.text(en.enterValidNumber), findsOneWidget);
      expect(store.customFoods, isEmpty);
      await shot(tester, 'nutrients_form_wrong');
    });

    testWidgets('saving from the bottom still checks the top', (tester) async {
      await show(tester, form(), size: const Size(375, 560));
      await fill(tester);
      await tester.enterText(field(en.foodNameLabel), '');
      await tester.ensureVisible(field(en.nutrientSalt));
      await settle(tester);
      await tester.tap(find.text(en.saveAndLog));
      await settle(tester, frames: 40);
      expect(store.customFoods, isEmpty);
      // And brings the empty name back into view.
      expect(field(en.foodNameLabel).hitTestable(), findsOneWidget);
    });

    testWidgets('can be corrected', (tester) async {
      await store.addCustomFood(_own);
      await show(tester, detail(_own));
      await tap(tester, find.byKey(const Key('own_food_menu')));
      await shot(tester, 'nutrients_own_menu');
      await tap(tester, find.text(en.edit).last);
      expect(find.text(en.editFoodTitle), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '1.5'), findsOneWidget);
      await tester.enterText(field(en.fieldCalories), '400');
      await tester.enterText(field(en.nutrientFiber), '14');
      await tester.enterText(field(en.gramsPerServingLabel), '25');
      await tap(tester, find.text(en.save));
      expect(find.byType(CreateCustomFoodScreen), findsNothing);
      expect(find.text(en.foodSaved), findsOneWidget);
      expect(find.text('400 kcal / 100 g'), findsOneWidget);
      // One serving of 25 g now.
      expect(valueOf(en.nutrientFiber, '3.5 g'), findsOneWidget);
      final food = store.customFoods.single;
      expect(food.id, _own.id);
      expect(food.barcode, _code);
      await shot(tester, 'nutrients_own_saved');
    });

    testWidgets('and keeps the amount that was typed', (tester) async {
      await store.addCustomFood(_own);
      // Logging closes the food and the search it came from.
      await show(tester, const Scaffold());
      final screens = tester.state<NavigatorState>(find.byType(Navigator));
      for (final screen in [const Scaffold(), detail(_own)]) {
        screens.push(MaterialPageRoute<void>(builder: (_) => screen));
      }
      await settle(tester);
      final amount = find.byType(TextField);
      Future<void> edit(String serving) async {
        await tap(tester, find.byKey(const Key('own_food_menu')));
        await tap(tester, find.text(en.edit).last);
        await tester.enterText(field(en.gramsPerServingLabel), serving);
        await tap(tester, find.text(en.save));
      }

      await tester.enterText(amount, '3');
      await edit('20');
      expect(tester.widget<TextField>(amount).controller!.text, '3');

      // Three servings of another size is not what was meant.
      await edit('25');
      expect(tester.widget<TextField>(amount).controller!.text, '1');

      // In grams it doesn't matter.
      await tap(tester, find.text(en.unitGram));
      await tester.enterText(amount, '70');
      await edit('30');
      expect(tester.widget<TextField>(amount).controller!.text, '70');
      await tap(tester, find.byType(PtButton).last);
      expect(store.todayEntries.single.servingGrams, 70);
    });

    testWidgets('starts with the decimal sign of the language', (tester) async {
      await store.addCustomFood(_own);
      await show(tester, form(food: _own), locale: const Locale('de'));
      expect(find.widgetWithText(TextFormField, '1,5'), findsOneWidget);
      await tap(tester, find.text(AppLocalizationsDe().save));
      expect(store.customFoods.single.fatPer100, 1.5);
    });

    testWidgets('can be deleted, after asking', (tester) async {
      await store.addCustomFood(_own);
      await log(_own, 20);
      await show(tester, const Scaffold());
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(MaterialPageRoute<void>(builder: (_) => detail(_own)));
      await settle(tester);
      await tap(tester, find.byKey(const Key('own_food_menu')));
      await tap(tester, find.text(en.delete).last);
      expect(find.text(en.deleteFoodBody), findsOneWidget);
      await shot(tester, 'nutrients_own_delete');
      await tap(tester, find.text(en.cancel));
      expect(store.customFoods, hasLength(1));

      await tap(tester, find.byKey(const Key('own_food_menu')));
      await tap(tester, find.text(en.delete).last);
      await tap(tester, find.text(en.delete).last);
      expect(store.customFoods, isEmpty);
      expect(store.todayEntries, hasLength(1));
      expect(find.byType(FoodDetailScreen), findsNothing);
    });

    testWidgets('any other food has no such menu', (tester) async {
      await show(tester, detail(_bread(_facts)));
      expect(find.byKey(const Key('own_food_menu')), findsNothing);
    });
  });

  group('scanning', () {
    setUpAll(() {
      // A phone whose camera may not be used: the test hands over the barcode.
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const scanner = 'dev.steenbakker.mobile_scanner/scanner';
      messenger.setMockMethodCallHandler(
        const MethodChannel('$scanner/method'),
        (call) async => call.method == 'state' ? 2 : null,
      );
      for (final events in ['event', 'deviceOrientation']) {
        messenger.setMockMethodCallHandler(
          MethodChannel('$scanner/$events'),
          (_) async => null,
        );
      }
    });

    Future<_Source> scan(WidgetTester tester, {FoodItem? answer}) async {
      final source = _Source(answer);
      await SubscriptionService.instance.debugSetPremium(true);
      await show(tester, AddFoodScreen(searchService: source));
      await tester.tap(find.byIcon(Icons.qr_code_scanner_rounded).first);
      await settle(tester);
      Navigator.of(tester.element(find.byType(BarcodeScreen))).pop(_code);
      await settle(tester);
      return source;
    }

    testWidgets('an own food comes up without asking the database', (
      tester,
    ) async {
      await store.addCustomFood(_own);
      final source = await scan(tester, answer: _bread(_facts));
      expect(source.asked, 0);
      expect(find.byType(FoodDetailScreen), findsOneWidget);
      expect(find.text('Rye crisps'), findsWidgets);
    });

    testWidgets('a food nobody knows is made for its barcode', (tester) async {
      await scan(tester);
      await tester.tap(
        find.widgetWithText(SnackBarAction, en.createCustomFood),
      );
      await settle(tester);
      expect(find.text(en.barcodeKept(_code)), findsOneWidget);
    });

    testWidgets('so is one without calories', (tester) async {
      await scan(
        tester,
        answer: const FoodItem(
          id: _code,
          name: 'Rye crisps',
          caloriesPer100: 0,
          proteinPer100: 0,
          carbsPer100: 0,
          fatPer100: 0,
          hasCompleteNutrition: false,
        ),
      );
      expect(field('Rye crisps'), findsOneWidget);
      expect(find.text(en.barcodeKept(_code)), findsOneWidget);
    });

    testWidgets('logging again with one tap learns them on the way', (
      tester,
    ) async {
      await log(_bread(), 70);
      await show(
        tester,
        AddFoodScreen(
          defaultMeal: MealType.lunch,
          searchService: _Source(_bread(_facts)),
        ),
      );
      await tester.tap(find.byTooltip(en.addToMeal(en.mealLunch)).first);
      await settle(tester);
      expect(store.todayEntries, hasLength(2));
      expect(store.todayEntries.every((e) => e.facts?.fiber == 14), isTrue);
    });
  });

  group('a day', () {
    Future<void> eat() async {
      await log(_bread(_facts), 200);
      await log(
        const FoodItem(
          id: 'p',
          name: 'Pizza',
          caloriesPer100: 270,
          proteinPer100: 11,
          carbsPer100: 33,
          fatPer100: 10,
          facts: NutrientFacts(sugar: 4, saturatedFat: 6, salt: 1.8),
        ),
        400,
      );
    }

    testWidgets('free: says what it is and opens Premium', (tester) async {
      await eat();
      await show(tester, day());
      expect(find.text(en.nutrientsSub), findsOneWidget);
      expect(find.text(en.nutrientFiber), findsNothing);
      await shot(tester, 'nutrients_day_free');
      await tap(tester, find.byKey(const Key('day_nutrients_teaser')));
      expect(find.byType(PremiumScreen), findsOneWidget);
      expect(find.text(en.nutrientsTitle), findsOneWidget);
    });

    testWidgets('Premium: the total, the usual amount and how sure it is', (
      tester,
    ) async {
      await SubscriptionService.instance.debugSetPremium(true);
      await eat();
      await show(tester, day());
      expect(find.text('28.0 g'), findsOneWidget);
      expect(find.text('24.6 g'), findsOneWidget);
      expect(find.text('8.4 g'), findsOneWidget);
      expect(find.text(en.nutrientAtLeast('25')), findsOneWidget);
      expect(find.text(en.nutrientAtMost('20')), findsOneWidget);
      // Only the bread states its fibre.
      expect(find.text(en.nutrientsKnown(1, 2)), findsOneWidget);
      expect(find.text(en.nutrientsReference), findsOneWidget);
      await shot(tester, 'nutrients_day');
    });

    testWidgets('Premium: nothing known is said once', (tester) async {
      await SubscriptionService.instance.debugSetPremium(true);
      await log(_own, 100);
      await show(tester, day());
      expect(find.text(en.nutrientsNoneKnown), findsOneWidget);
      expect(find.text(en.nutrientFiber), findsNothing);
      await shot(tester, 'nutrients_day_unknown');
    });

    testWidgets('a teenager sees no amounts to stay under', (tester) async {
      await SubscriptionService.instance.debugSetPremium(true);
      await store.saveUserProfile(
        const UserProfile(
          age: 15,
          sex: BiologicalSex.female,
          heightCm: 165,
          weightKg: 55,
          activityLevel: ActivityLevel.light,
          weightGoal: WeightGoal.maintain,
        ),
      );
      await eat();
      await show(tester, day());
      expect(find.text('28.0 g'), findsOneWidget);
      expect(find.byType(FillBar), findsNothing);
      expect(find.text(en.nutrientAtMost('20')), findsNothing);
      expect(find.text(en.nutrientsReference), findsNothing);
      await shot(tester, 'nutrients_day_teenager');
    });
  });

  group('fits', () {
    final looks = <String, (Size, double, Brightness, Locale)>{
      'narrow': (const Size(320, 640), 1, Brightness.light, const Locale('en')),
      'large_text': (
        const Size(390, 844),
        2,
        Brightness.dark,
        const Locale('en'),
      ),
      for (final l in AppLocalizations.supportedLocales)
        'text_$l': (const Size(360, 740), 1.3, Brightness.dark, l),
    };
    for (final MapEntry(key: name, value: look) in looks.entries) {
      testWidgets(name, (tester) async {
        final (size, scale, brightness, locale) = look;
        Future<void> see(Widget home, String what) async {
          await show(
            tester,
            home,
            size: size,
            textScale: scale,
            brightness: brightness,
            locale: locale,
          );
          await shot(tester, 'nutrients_${what}_$name');
        }

        await log(_bread(const NutrientFacts(fiber: 14, salt: 1)), 200);
        await log(_own, 100);
        await see(day(), 'day_free');
        await SubscriptionService.instance.debugSetPremium(true);
        await see(day(), 'day');
        await see(detail(_bread(_facts)), 'food');
        await store.addCustomFood(_own);
        await see(
          const CreateCustomFoodScreen(defaultMeal: MealType.lunch, food: _own),
          'form',
        );
        // The end of the form, with something to correct.
        await tester.enterText(find.byType(TextFormField).at(8), '99');
        await tester.enterText(find.byType(TextFormField).at(9), '99');
        await tester.tap(find.byType(PtButton));
        await settle(tester, frames: 40);
        await shot(tester, 'nutrients_form_wrong_$name');
        expect(tester.takeException(), isNull);
      });
    }
  });
}
