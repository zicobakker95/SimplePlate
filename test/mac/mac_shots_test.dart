// Every section of the Mac window at four sizes, light and dark, in the
// longest languages: nothing may overflow. With
//   flutter test --dart-define=UI_SHOTS=true test/mac/mac_shots_test.dart
// it also writes build/mac_shots/*.png.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart' show ProductDetails;
import 'package:provider/provider.dart';
import 'package:simple_plate/models/fast.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/recipe.dart';
import 'package:simple_plate/screens/goals/tdee_calculator_sheet.dart';
import 'package:simple_plate/screens/mac/food_search_panel.dart';
import 'package:simple_plate/screens/mac/mac_desk.dart';
import 'package:simple_plate/screens/onboarding/onboarding_screen.dart';
import 'package:simple_plate/screens/premium/premium_screen.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/subscription_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/widgets/activity_section.dart';
import 'package:simple_plate/widgets/edit_entry_sheet.dart';
import 'package:simple_plate/widgets/fasting_sheet.dart';
import 'package:simple_plate/widgets/meal_reminders_sheet.dart';
import 'package:simple_plate/widgets/restore_sheet.dart';
import 'package:simple_plate/widgets/share_card.dart';
import 'package:simple_plate/widgets/weight_plan_sheet.dart';

import '../helpers/ui_harness.dart';
import 'mac_diary.dart';
import 'mac_harness.dart';

/// The languages with the longest words, and one without spaces.
const _longest = ['de', 'fr', 'pl', 'pt', 'ja', 'tr'];

void main() {
  setUpAll(loadMacFonts);
  tearDown(() => SubscriptionService.instance.debugSetPremium(false));

  final search = find.byKey(const Key('mac_search'));

  /// The panel with each meal chosen, not only the one of this hour.
  Future<void> everyMeal(WidgetTester tester, String name) async {
    final finder = tester.element(search).read<MacDesk>().finder;
    for (final meal in MealType.values) {
      finder.meal = meal;
      await settle(tester);
      await macShot(tester, '${name}_${meal.name}');
    }
  }

  /// Today and everything that happens next to it.
  Future<void> today(WidgetTester tester, String name) async {
    await macShot(tester, '${name}_today');
    await tester.enterText(search, 'yogh');
    await settle(tester);
    await macShot(tester, '${name}_search');
    await press(tester, LogicalKeyboardKey.enter);
    await macShot(tester, '${name}_amount');
    await everyMeal(tester, '${name}_amount');
    await press(tester, LogicalKeyboardKey.escape);
    await tester.enterText(search, '4006381333931');
    await settle(tester);
    await macShot(tester, '${name}_barcode');
    await press(tester, LogicalKeyboardKey.escape);
    await press(tester, LogicalKeyboardKey.escape);
    await press(tester, LogicalKeyboardKey.escape);
    await press(tester, LogicalKeyboardKey.bracketLeft, command: true);
    await macShot(tester, '${name}_yesterday');
    await tester.enterText(search, 'yogh');
    await settle(tester);
    await everyMeal(tester, '${name}_yesterday');
    await press(tester, LogicalKeyboardKey.escape);
    await press(tester, LogicalKeyboardKey.escape);
    await press(tester, LogicalKeyboardKey.keyT, command: true);
  }

  /// History without and with Premium, and the report.
  Future<void> history(WidgetTester tester, String name) async {
    await press(tester, LogicalKeyboardKey.digit2, command: true);
    await settle(tester, frames: 24);
    await macShot(tester, '${name}_history_free');
    SubscriptionService.instance.debugSetPremium(true);
    await settle(tester, frames: 24);
    await macShot(tester, '${name}_history');
    await tester.ensureVisible(find.byKey(const Key('report_tile')));
    await tester.tap(find.byKey(const Key('report_tile')));
    await settle(tester, frames: 30);
    await macShot(tester, '${name}_report');
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byKey(const Key('report_tile')), findsOneWidget);
    SubscriptionService.instance.debugSetPremium(false);
  }

  Future<void> goals(WidgetTester tester, String name) async {
    await press(tester, LogicalKeyboardKey.digit3, command: true);
    await settle(tester, frames: 24);
    await macShot(tester, '${name}_goals_free');
    SubscriptionService.instance.debugSetPremium(true);
    await settle(tester, frames: 24);
    await macShot(tester, '${name}_goals');
  }

  Future<void> settings(WidgetTester tester, String name) async {
    await press(tester, LogicalKeyboardKey.comma, command: true);
    await settle(tester, frames: 24);
    await macShot(tester, '${name}_settings');
    SubscriptionService.instance.debugSetPremium(true);
    await settle(tester);
    await macShot(tester, '${name}_settings_member');
  }

  /// The paywall: with a trial, with a payment that waits, without the store,
  /// and for somebody who has Premium.
  Future<void> premium(WidgetTester tester, String name) async {
    final service = SubscriptionService.instance;
    ProductDetails plan(String id, double price) => ProductDetails(
      id: id,
      title: '',
      description: '',
      price: '€$price',
      rawPrice: price,
      currencyCode: 'EUR',
    );
    addTearDown(service.debugReset);
    service.debugSetProducts(
      [
        plan(SubscriptionService.kMonthlyId, 3.99),
        plan(SubscriptionService.kYearlyId, 24.99),
      ],
      macTrials: {SubscriptionService.kYearlyId: 7},
    );
    PremiumScreen.show(tester.element(search));
    await settle(tester, frames: 24);
    await macShot(tester, '${name}_premium');
    service.debugSetProducts([]);
    await settle(tester);
    await macShot(tester, '${name}_premium_offline');
    service.debugSetPremium(true);
    await settle(tester, frames: 24);
    await macShot(tester, '${name}_premium_member');
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(PremiumScreen), findsNothing);
  }

  /// Everything that opens on top of the window, and Escape closes.
  Future<void> dialogs(WidgetTester tester, String name) async {
    final context = tester.element(search);
    final store = context.read<FoodStore>();
    final finder = context.read<MacDesk>().finder;
    final entry = store.todayEntries.first;
    final food = FakeFoods.products.first;
    await store.saveRecipe(
      Recipe(
        id: 'r1',
        name: 'Yoghurt bowl with oats',
        servings: 2,
        ingredients: [
          RecipeIngredient(item: food, grams: 300),
          RecipeIngredient(
            item: store.usualsFor(MealType.lunch).first,
            grams: 80,
          ),
        ],
      ),
    );
    debugPickBackup = () async => store.backup().encode();
    addTearDown(() => debugPickBackup = null);

    final open = <String, void Function()>{
      'food_new': () => createFood(context, finder),
      'food_edit': () => editFood(context, finder, food),
      'quick_add': () => quickAdd(context, finder),
      'recipe_new': () => openRecipe(context, finder),
      'recipe': () => openRecipe(context, finder, store.recipes.first),
      'entry': () => showEditEntrySheet(context, entry),
      'delete': () => confirmDeleteEntry(context, entry),
      'share': () => ShareCard.show(
        context,
        date: DateTime.now(),
        calories: 1480,
        goalCalories: 2050,
        protein: 92,
        carbs: 158,
        fat: 49,
        streak: 24,
      ),
      'reminders': () => showMealRemindersSheet(context),
      'weight_plan': () => editWeightPlan(context, startOver: true),
      'calculator': () => TdeeCalculatorSheet.show(context),
      'restore': () => restoreBackup(context),
      'fasting': () {
        store
          ..setFasting(const FastingSettings(enabled: true))
          ..startFast(DateTime.now().subtract(const Duration(hours: 13)));
        showFastingSheet(context);
      },
    };
    for (final MapEntry(key: dialog, value: show) in open.entries) {
      show();
      await settle(tester, frames: 24);
      await macShot(tester, '${name}_$dialog');
      expect(ModalRoute.of(context)!.isCurrent, isFalse, reason: dialog);
      await press(tester, LogicalKeyboardKey.escape);
      expect(ModalRoute.of(context)!.isCurrent, isTrue, reason: dialog);
    }

    final addActivity = find.descendant(
      of: find.byType(ActivitySection),
      matching: find.byType(PtButton),
    );
    await tester.ensureVisible(addActivity);
    await settle(tester);
    await tester.tap(addActivity);
    await settle(tester);
    await press(tester, LogicalKeyboardKey.enter);
    await macShot(tester, '${name}_activity');
    await tester.tap(find.byType(PtChoiceChip).hitTestable().first);
    await settle(tester);
    await press(tester, LogicalKeyboardKey.escape);

    openRecipe(context, finder);
    await settle(tester);
    await tester.tap(find.byIcon(Icons.add_rounded).hitTestable().last);
    await settle(tester);
    await tester.enterText(search.last, 'yogh');
    await settle(tester);
    await macShot(tester, '${name}_ingredient');
  }

  final sections = {
    'today': today,
    'history': history,
    'goals': goals,
    'settings': settings,
    'premium': premium,
    'dialogs': dialogs,
  };

  for (final MapEntry(key: section, value: walk) in sections.entries) {
    group(section, () {
      for (final size in macSizes) {
        final width = size.width.toInt();
        for (final dark in [false, true]) {
          final name = dark ? '${width}_dark' : '$width';
          testWidgets(name, (tester) async {
            await pumpMac(tester, size: size, dark: dark, prefs: diaryPrefs());
            await walk(tester, name);
          }, variant: onMac);
        }
      }
      for (final lang in [..._longest, 'es', 'it', 'nl', 'zh_Hant']) {
        for (final size in macSizes.take(_longest.contains(lang) ? 2 : 1)) {
          final name = '${size.width.toInt()}_$lang';
          testWidgets(name, (tester) async {
            await pumpMac(tester, size: size, lang: lang, prefs: diaryPrefs());
            await walk(tester, name);
          }, variant: onMac);
        }
      }
    });
  }

  testWidgets('the first start', (tester) async {
    for (final (name, size, lang, dark) in [
      for (final size in macSizes) ...[
        ('${size.width.toInt()}', size, 'en', false),
        ('${size.width.toInt()}_dark', size, 'en', true),
      ],
      for (final lang in _longest) ('760_$lang', macSizes.first, lang, false),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pumpMac(
        tester,
        size: size,
        lang: lang,
        dark: dark,
        prefs: {},
        home: const OnboardingScreen(),
      );
      await settle(tester, frames: 60);
      await macShot(tester, '${name}_start_welcome');
      await press(tester, LogicalKeyboardKey.enter);
      await settle(tester, frames: 40);
      await macShot(tester, '${name}_start_goals');
      await tester.tap(find.textContaining('%').first);
      await settle(tester, frames: 40);
      await macShot(tester, '${name}_start_percent');
    }
  }, variant: onMac);

  testWidgets('the first day', (tester) async {
    await pumpMac(tester, prefs: {'onboarding_done': true});
    await macShot(tester, 'first_day');
  }, variant: onMac);
}
