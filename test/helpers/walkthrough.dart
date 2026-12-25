import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/screens/goals/goals_screen.dart';
import 'package:simple_plate/screens/goals/tdee_calculator_sheet.dart';
import 'package:simple_plate/screens/history/history_screen.dart';
import 'package:simple_plate/screens/home/home_shell.dart';
import 'package:simple_plate/screens/home/today_screen.dart';
import 'package:simple_plate/screens/log/add_food_screen.dart';
import 'package:simple_plate/screens/log/create_custom_food_screen.dart';
import 'package:simple_plate/screens/log/create_recipe_screen.dart';
import 'package:simple_plate/screens/log/food_detail_screen.dart';
import 'package:simple_plate/screens/onboarding/onboarding_screen.dart';
import 'package:simple_plate/screens/premium/premium_screen.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/widgets/meal_section.dart';

import 'ui_harness.dart';

/// Walks a new user through the main screens by tapping, from onboarding to
/// Premium, and hands every stop to [capture].
///
/// Used twice: `test/walkthrough_test.dart` runs it headless on narrow
/// phones, with large text and in every language; the test with the same name
/// in `integration_test/` runs it on a simulator and saves real screenshots.
/// The app must have just started without any saved data.
Future<void> walkMainScreens(
  WidgetTester tester, {
  required Future<void> Function(String name) capture,
}) async {
  AppLocalizations l10n() =>
      AppLocalizations.of(tester.element(find.byType(Scaffold).first));

  Future<void> tap(Finder finder) async {
    final target = finder.hitTestable();
    if (target.evaluate().isEmpty) {
      await tester.ensureVisible(finder.first);
      await settle(tester, frames: 4);
    }
    await tester.tap(finder.hitTestable().first);
    await settle(tester);
  }

  /// Scrolls the list of [screen] down until [finder] is on it.
  Future<void> scrollTo(Type screen, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .descendant(
            of: find.byType(screen),
            matching: find.byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            ),
          )
          .first,
      maxScrolls: 80,
    );
    await settle(tester, frames: 4);
  }

  Finder on(Type screen, Finder matching) =>
      find.descendant(of: find.byType(screen), matching: matching);

  /// Finds [food] on Today. Which meal it went to depends on the time of day,
  /// so it can be above or below what the list shows now.
  Future<Finder> logged(String food) async {
    final list = find.byType(TodayScreen);
    await tester.drag(list, const Offset(0, 5000));
    await settle(tester);
    final entry = on(MealSection, find.text(food));
    await scrollTo(TodayScreen, entry);
    return entry;
  }

  // ── Onboarding ────────────────────────────────────────────────────────────
  expect(find.byType(OnboardingScreen), findsOneWidget);
  await capture('01_welcome');
  await tap(find.text(l10n().getStarted));
  await tester.enterText(find.byType(TextField).hitTestable().first, '1900');
  await settle(tester);
  await capture('02_goals');
  await tap(find.text(l10n().continueLabel));
  await capture('03_reminders');
  await tap(find.text(l10n().skipForNow));

  // ── An empty day ──────────────────────────────────────────────────────────
  expect(find.byType(HomeShell), findsOneWidget);
  await capture('04_today_empty');

  // ── Own food, straight into today ─────────────────────────────────────────
  await tap(find.text(l10n().logFood));
  await capture('05_add_food');
  await tap(find.text(l10n().tabRecentFav));
  await tap(find.text(l10n().createCustomFood));
  for (final (label, text) in [
    (l10n().foodNameLabel, 'Oat porridge'),
    (l10n().fieldCalories, '120'),
    (l10n().fieldProtein, '4'),
    (l10n().fieldCarbohydrates, '20'),
    (l10n().fieldFat, '3'),
    (l10n().gramsPerServingLabel, '250'),
  ]) {
    final field = on(
      CreateCustomFoodScreen,
      find.widgetWithText(TextFormField, label),
    );
    await scrollTo(CreateCustomFoodScreen, field);
    await tester.enterText(field, text);
  }
  await settle(tester);
  await capture('06_own_food');
  await tap(find.text(l10n().saveAndLog));
  expect(find.byType(FoodDetailScreen), findsOneWidget);
  // A food with a serving size opens at one serving.
  await tap(on(FoodDetailScreen, find.text(l10n().unitGram)));
  await tester.enterText(
    on(FoodDetailScreen, find.byType(TextField)).first,
    '250',
  );
  await settle(tester);
  await capture('07_food_detail');
  await tap(on(FoodDetailScreen, find.byType(PtButton)).last);
  expect(find.byType(FoodDetailScreen), findsNothing);
  final porridge = await logged('Oat porridge');
  expect(porridge, findsOneWidget);
  await capture('08_today_one_food');

  // ── Change the amount ─────────────────────────────────────────────────────
  await tap(porridge);
  await tester.enterText(find.byType(TextField).hitTestable().first, '300');
  await settle(tester);
  await capture('09_edit_entry');
  await tap(find.text(l10n().update));
  expect(find.text('360 kcal'), findsWidgets);

  // ── A recipe from that food ───────────────────────────────────────────────
  await tap(find.text(l10n().logFood));
  await tap(find.text(l10n().tabRecipes));
  await tap(find.text(l10n().createNewRecipe));
  await tester.enterText(
    on(CreateRecipeScreen, find.byType(TextField)).first,
    'Breakfast bake',
  );
  await tap(on(CreateRecipeScreen, find.text(l10n().add)));
  await tap(on(AddFoodScreen, find.text('Oat porridge')).last);
  await settle(tester);
  await capture('10_recipe');
  await tap(find.text(l10n().save));
  await capture('11_recipes');
  await tap(on(AddFoodScreen, find.text('Breakfast bake')));
  await capture('12_log_recipe');
  await tap(find.text(l10n().logAction));
  await settle(tester);
  if (find.byType(AddFoodScreen).evaluate().isNotEmpty) {
    await tester.pageBack();
    await settle(tester);
  }
  expect(await logged('Breakfast bake'), findsOneWidget);

  // ── History ───────────────────────────────────────────────────────────────
  await tap(find.text(l10n().navHistory));
  await capture('13_history');
  showDaySheet(tester.element(find.byType(HistoryScreen)), DateTime.now());
  await settle(tester);
  await capture('14_day');
  Navigator.of(tester.element(find.byType(HistoryScreen))).pop();
  await settle(tester);

  // ── Goals, dark, Premium ──────────────────────────────────────────────────
  await tap(find.text(l10n().navGoals));
  await capture('15_goals');
  TdeeCalculatorSheet.show(tester.element(find.byType(HomeShell)));
  await settle(tester);
  await capture('16_calculator');
  Navigator.of(tester.element(find.byType(HomeShell))).pop();
  await settle(tester);
  final dark = find.byIcon(Icons.dark_mode_rounded);
  await scrollTo(GoalsScreen, dark);
  await tap(dark);
  await capture('17_goals_dark');
  await tap(find.text(l10n().navToday));
  await capture('18_today_dark');
  PremiumScreen.show(
    tester.element(find.byType(HomeShell)),
    source: 'walkthrough',
  );
  await settle(tester);
  await capture('19_premium_dark');
}
