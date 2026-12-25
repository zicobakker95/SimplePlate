// The report on the screen: the way in for free and Premium, the three
// periods, too few days, young users, and narrow phones with large text.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/nutrient_facts.dart';
import 'package:simple_plate/models/user_profile.dart';
import 'package:simple_plate/screens/history/report_screen.dart';
import 'package:simple_plate/screens/premium/premium_screen.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/services/subscription_service.dart';
import 'package:simple_plate/ui/kit.dart';

import '../helpers/ui_harness.dart';

FoodEntry _log(
  int daysAgo,
  String food,
  double kcal, {
  MealType meal = MealType.lunch,
  int hour = 12,
  NutrientFacts? facts,
}) {
  final now = DateTime.now();
  return FoodEntry(
    id: '$daysAgo-$food-$hour',
    foodItemId: food,
    foodName: food,
    servingGrams: 100,
    caloriesPer100: kcal,
    proteinPer100: kcal * 0.05,
    carbsPer100: kcal * 0.12,
    fatPer100: kcal * 0.035,
    meal: meal,
    loggedAt: DateTime(now.year, now.month, now.day - daysAgo, hour),
    facts: facts,
  );
}

/// [days] of food up to yesterday, a bit more every sixth day.
List<FoodEntry> _diary(int days) => [
  for (var d = 1; d <= days; d++)
    if (d % 9 != 0) ...[
      _log(
        d,
        'Oats with milk and blueberries',
        420,
        meal: MealType.breakfast,
        hour: 8,
        facts: const NutrientFacts(fiber: 9, sugar: 14, salt: 0.3),
      ),
      _log(d, 'Cheese sandwich', d % 6 == 0 ? 980 : 610),
      _log(d, 'Pasta', 700.0 + d % 4 * 90, meal: MealType.dinner, hour: 19),
      if (d.isEven) _log(d, 'Apple', 80, meal: MealType.snack, hour: 15),
    ],
];

void main() {
  final locale = testLocale ?? const Locale('en');
  final l10n = lookupAppLocalizations(locale);
  late FoodStore store;

  setUpAll(() async {
    await loadUiFonts();
    mockPlugins();
  });

  Future<void> fill(List<FoodEntry> entries) async {
    SharedPreferences.setMockInitialValues({
      'sp.entries.v1': [for (final e in entries) jsonEncode(e.toJson())],
    });
    store = FoodStore(await StorageService.init());
    expect(store.allEntries, hasLength(entries.length));
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SubscriptionService.instance.debugSetPremium(true);
  });
  tearDown(() => SubscriptionService.instance.debugSetPremium(false));

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    Size size = const Size(390, 844),
    double textScale = 1,
    Brightness brightness = Brightness.light,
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
            debugShowCheckedModeBanner: false,
            theme: buildPlateTheme(brightness),
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: home,
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester, frames: 12);
  }

  const tile = Scaffold(body: Center(child: ReportTile()));

  group('the way in', () {
    testWidgets('leads to Premium without it', (tester) async {
      await tester.runAsync(
        () => SubscriptionService.instance.debugSetPremium(false),
      );
      await tester.runAsync(() => fill(_diary(30)));
      await show(tester, tile);
      await tester.tap(find.byKey(const Key('report_tile')));
      await settle(tester);
      expect(find.byType(PremiumScreen), findsOneWidget);
      expect(find.byType(ReportScreen), findsNothing);
    });

    testWidgets('opens the report with it', (tester) async {
      await tester.runAsync(() => fill(_diary(30)));
      await show(tester, tile);
      await tester.tap(find.byKey(const Key('report_tile')));
      await settle(tester);
      expect(find.byType(ReportScreen), findsOneWidget);
      expect(find.text(l10n.reportPerDay), findsOneWidget);
    });
  });

  testWidgets('shows every part, over each period', (tester) async {
    await tester.runAsync(() => fill(_diary(200)));
    await show(tester, const ReportScreen());
    // 27 of the last 30 days have food: the 9th, 18th and 27th have none.
    expect(find.text('27'), findsOneWidget);
    await shot(tester, 'report_1_month');
    await tester.tap(find.text(l10n.reportMonths(3)));
    await settle(tester);
    expect(find.text('81'), findsOneWidget);
    await shot(tester, 'report_2_quarter');
    await tester.tap(find.text(l10n.reportMonths(12)));
    await settle(tester);
    await shot(tester, 'report_3_year');

    await scrollTo(tester, find.text(l10n.reportByWeekday));
    expect(find.text(l10n.reportByMeal, skipOffstage: false), findsOneWidget);
    await shot(tester, 'report_4_meals');
    await scrollTo(tester, find.text(l10n.reportNote));
    expect(find.text(l10n.reportFoods), findsOneWidget);
    expect(find.text('Cheese sandwich'), findsOneWidget);
    await shot(tester, 'report_5_foods');
  });

  testWidgets('waits for three days, today not counted', (tester) async {
    await tester.runAsync(
      () => fill([for (var d = 0; d < 3; d++) _log(d, 'Pasta', 700)]),
    );
    await show(tester, const ReportScreen());
    expect(find.text(l10n.reportEmptyTitle), findsOneWidget);
    expect(find.text(l10n.reportPerDay), findsNothing);
    await shot(tester, 'report_6_empty');
  });

  testWidgets('leaves nutrients out when no food states them', (tester) async {
    await tester.runAsync(
      () => fill([for (var d = 1; d < 5; d++) _log(d, 'Pasta', 700)]),
    );
    await show(tester, const ReportScreen());
    await scrollTo(tester, find.text(l10n.reportNote));
    expect(find.text(l10n.nutrientsTitle, skipOffstage: false), findsNothing);
  });

  testWidgets('shows a young user no amounts to stay under', (tester) async {
    await tester.runAsync(() => fill(_diary(30)));
    await show(tester, const ReportScreen());
    await scrollTo(tester, find.text(l10n.nutrientsReference));

    store.saveUserProfile(
      const UserProfile(
        age: 15,
        sex: BiologicalSex.female,
        heightCm: 165,
        weightKg: 55,
        activityLevel: ActivityLevel.moderate,
        weightGoal: WeightGoal.maintain,
      ),
    );
    await show(tester, const ReportScreen(key: ValueKey('young')));
    await scrollTo(tester, find.text(l10n.reportNote));
    expect(find.text(l10n.nutrientsTitle, skipOffstage: false), findsOneWidget);
    expect(
      find.text(l10n.nutrientsReference, skipOffstage: false),
      findsNothing,
    );
  });

  testWidgets('starts the week on the day of the language', (tester) async {
    await tester.runAsync(() => fill(_diary(30)));
    await show(tester, const ReportScreen());
    await scrollTo(tester, find.text(l10n.reportByWeekday));
    final semantics = tester.ensureSemantics();
    await settle(tester);
    double left(Pattern day) =>
        tester.getRect(find.bySemanticsLabel(RegExp('^$day: '))).left;
    expect(left('Sunday'), lessThan(left('Monday')));
    expect(left('Monday'), lessThan(left('Saturday')));
    semantics.dispose();
  }, skip: testLocale != null);

  for (final (size, scale) in [
    (const Size(320, 640), 1.0),
    (const Size(320, 640), 2.0),
    (const Size(844, 390), 1.3),
  ]) {
    testWidgets('fits $size with text x$scale', (tester) async {
      await tester.runAsync(() => fill(_diary(200)));
      await show(
        tester,
        const ReportScreen(),
        size: size,
        textScale: scale,
        brightness: Brightness.dark,
      );
      final name = 'report_7_${size.width.round()}_x$scale';
      await shot(tester, '${name}_a');
      await scrollTo(tester, find.text(l10n.reportByWeekday));
      await shot(tester, '${name}_b');
      await scrollTo(tester, find.text(l10n.reportNote));
      await shot(tester, '${name}_c');
      expect(tester.takeException(), isNull);
    });
  }
}
