// The ingredients of a recipe, pasted into a new recipe: what the app finds,
// what it leaves to the user, and what is saved.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/screens/log/add_food_screen.dart';
import 'package:simple_plate/screens/log/create_recipe_screen.dart';
import 'package:simple_plate/services/basic_foods.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/ui/theme/appearance.dart';

import '../helpers/ui_harness.dart';

final _en = lookupAppLocalizations(const Locale('en'));

const _mascarpone = FoodItem(
  id: 'custom-1',
  name: 'Mascarpone',
  caloriesPer100: 400,
  proteinPer100: 4,
  carbsPer100: 4,
  fatPer100: 41,
  isCustom: true,
);

void main() {
  late StorageService storage;
  late FoodStore store;

  setUpAll(() async {
    await loadUiFonts();
    mockPlugins();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({'sp.onboarding.v1': true});
    storage = await StorageService.init();
    store = FoodStore(storage);
  });

  Future<void> open(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.light,
    double textScale = 1,
    Size? size,
  }) async {
    await usePhoneSurface(tester);
    if (size != null) tester.view.physicalSize = size;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: store),
          ChangeNotifierProvider(create: (_) => AppearanceController(storage)),
        ],
        child: RepaintBoundary(
          key: shotKey,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildPlateTheme(brightness),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              minScaleFactor: textScale,
              maxScaleFactor: textScale,
              child: child!,
            ),
            home: const Scaffold(),
          ),
        ),
      ),
    );
    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            MaterialPageRoute<void>(builder: (_) => const CreateRecipeScreen()),
          ),
    );
    await settle(tester);
  }

  /// Scrolls down to [finder] when it isn't there yet.
  Future<void> reach(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        finder,
        120,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .first,
      );
    } else {
      await tester.ensureVisible(finder);
    }
    await settle(tester, frames: 4);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await reach(tester, finder);
    await tester.tap(finder);
    await settle(tester, frames: 25);
  }

  Future<void> paste(
    WidgetTester tester,
    String text, {
    AppLocalizations? l10n,
  }) async {
    final words = l10n ?? _en;
    // A labelled button at first, an icon next to "Add" afterwards.
    final again = find.byTooltip(words.pasteIngredients);
    await tap(
      tester,
      again.evaluate().isNotEmpty ? again : find.text(words.pasteIngredients),
    );
    await tester.enterText(find.byType(TextField).last, text);
    await settle(tester, frames: 4);
    await tap(tester, find.widgetWithText(PtButton, words.add).last);
  }

  Finder gramsField(String food) => find.descendant(
    of: find.ancestor(of: find.text(food), matching: find.byType(PtCard)),
    matching: find.byType(TextField),
  );

  String gramsOf(WidgetTester tester, String food) =>
      tester.widget<TextField>(gramsField(food)).controller!.text;

  Future<void> name(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField).first, text);
    await settle(tester, frames: 4);
  }

  /// Picks Mascarpone from the foods of the user.
  Future<void> pickMascarpone(WidgetTester tester) async {
    expect(find.byType(AddFoodScreen), findsOneWidget);
    await tap(tester, find.text(_en.tabMyFoods));
    await tap(tester, find.text('Mascarpone').last);
    expect(find.byType(AddFoodScreen), findsNothing);
  }

  testWidgets('finds the foods, fills in the grams and saves them', (
    tester,
  ) async {
    await open(tester);
    await shot(tester, 'paste_1_empty');
    await tap(tester, find.text(_en.pasteIngredients));
    await shot(tester, 'paste_2_sheet');
    // Nothing to add yet.
    final add = find.widgetWithText(PtButton, _en.add).last;
    expect(tester.widget<PtButton>(add).onPressed, isNull);
    Navigator.of(tester.element(add)).pop();
    await settle(tester, frames: 25);

    await name(tester, 'Pancakes');
    await paste(tester, '• 200 g plain flour, sifted\n- 2 eggs\n1½ tbsp oil');
    expect(gramsOf(tester, 'Wheat flour'), '200');
    expect(gramsOf(tester, 'Boiled egg'), '110');
    expect(gramsOf(tester, 'Sunflower oil'), '21');
    // What it said stays there, to check it against.
    expect(find.text('200 g plain flour, sifted'), findsOneWidget);
    await shot(tester, 'paste_3_rows');

    await tap(tester, find.text(_en.save));
    final recipe = store.recipes.single;
    expect(recipe.name, 'Pancakes');
    expect(recipe.ingredients.map((i) => (i.item.id, i.grams)), [
      ('basic-flour', 200),
      ('basic-boiled-egg', 110),
      ('basic-sunflower-oil', 21),
    ]);
  });

  testWidgets('leaves a line it does not know to the user', (tester) async {
    await store.addCustomFood(_mascarpone);
    await open(tester);
    await name(tester, 'Dessert');
    await paste(tester, '100 g sugar\n250 g marscapone\n1 tsp fish sauce');
    expect(find.text('250 g marscapone'), findsOneWidget);
    expect(find.text(_en.chooseFood), findsNWidgets(2));
    await shot(tester, 'paste_4_open');

    // Choosing the food fills in the grams of the line.
    await tap(tester, find.text(_en.chooseFood).first);
    await pickMascarpone(tester);
    expect(gramsOf(tester, 'Mascarpone'), '250');
    expect(find.text(_en.chooseFood), findsOneWidget);

    // Saving asks about the one that is still open.
    await tap(tester, find.text(_en.save));
    expect(find.text(_en.recipeOpenTitle(1)), findsOneWidget);
    await shot(tester, 'paste_5_ask');
    await tap(tester, find.text(_en.cancel));
    expect(store.recipes, isEmpty);
    await tap(tester, find.text(_en.save));
    await tap(tester, find.text(_en.save).last);
    expect(store.recipes.single.ingredients.map((i) => i.item.name), [
      'Sugar',
      'Mascarpone',
    ]);
  });

  testWidgets('asks for the grams nobody can know', (tester) async {
    await open(tester);
    await name(tester, 'Syrup');
    await paste(tester, '5 cm fresh ginger\n100 g sugar');
    expect(gramsOf(tester, 'Fresh ginger'), isEmpty);
    // It stands out in the list, like a line without a food.
    bool standsOut(String food) =>
        tester
            .widget<PtCard>(
              find.ancestor(of: find.text(food), matching: find.byType(PtCard)),
            )
            .borderColor !=
        null;
    expect(standsOut('Fresh ginger'), isTrue);
    expect(standsOut('Sugar'), isFalse);
    await tap(tester, find.text(_en.save));
    expect(store.recipes, isEmpty);
    expect(find.text('Fresh ginger: ${_en.enterValidNumber}'), findsOneWidget);
    await settle(tester, frames: 80);
  });

  testWidgets('another food can be chosen for a line, and lines add up', (
    tester,
  ) async {
    await store.addCustomFood(_mascarpone);
    await open(tester);
    await paste(tester, '120 g butter');
    await tap(tester, find.text('Butter'));
    await pickMascarpone(tester);
    expect(find.text('Butter'), findsNothing);
    expect(gramsOf(tester, 'Mascarpone'), '120');

    await paste(tester, '100 g sugar');
    expect(gramsOf(tester, 'Mascarpone'), '120');
    expect(gramsOf(tester, 'Sugar'), '100');
    await reach(tester, find.text('Mascarpone'));
    await settle(tester);
    await shot(tester, 'paste_6_more');
  });

  testWidgets('grams somebody typed stay when the food changes', (
    tester,
  ) async {
    await store.addCustomFood(_mascarpone);
    await open(tester);
    await paste(tester, '120 g butter');
    await tester.enterText(gramsField('Butter'), '95');
    await tap(tester, find.text('Butter'));
    await pickMascarpone(tester);
    expect(gramsOf(tester, 'Mascarpone'), '95');
  });

  testWidgets('a kilo is not cut to 100 with large text', (tester) async {
    await open(tester, size: const Size(320, 640) * 3, textScale: 1.6);
    await paste(tester, '1.25 kg flour');
    await reach(tester, find.text('Wheat flour'));
    final field = tester.widget<EditableText>(
      find.descendant(
        of: gramsField('Wheat flour'),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.controller.text, '1250');
    final needs = TextPainter(
      text: TextSpan(text: '1250', style: field.style),
      textDirection: TextDirection.ltr,
      textScaler: const TextScaler.linear(1.6),
    )..layout();
    final has = tester.getSize(
      find.descendant(
        of: gramsField('Wheat flour'),
        matching: find.byType(EditableText),
      ),
    );
    expect(has.width, greaterThanOrEqualTo(needs.width));
    needs.dispose();
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('the example works on a narrow phone in $locale', (
      tester,
    ) async {
      final l10n = lookupAppLocalizations(locale);
      final language = locale.languageCode;
      String word(String key) => BasicFoods.byKey(key, language)!.name;
      await open(
        tester,
        locale: locale,
        size: const Size(320, 640) * 3,
        textScale: 1.6,
        brightness: Brightness.dark,
      );
      await paste(tester, '${l10n.pasteIngredientsExample}\nxyz', l10n: l10n);
      expect(tester.takeException(), isNull);
      await reach(tester, find.text(word('flour')));
      expect(gramsOf(tester, word('flour')), '200');
      await reach(tester, find.text(word('boiled-egg')));
      expect(gramsOf(tester, word('boiled-egg')), '110');
      await reach(tester, find.text(word('olive-oil')));
      expect(gramsOf(tester, word('olive-oil')), '14');
      await reach(tester, find.text(l10n.chooseFood));
      expect(tester.takeException(), isNull);
      if (language == 'de') await shot(tester, 'paste_7_narrow');
    });
  }
}
