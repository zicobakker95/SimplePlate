// The target weight on the Goals tab and on Today: setting one up, what is
// refused, reaching it, and the adaptive goal for free and Premium users.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/models/user_profile.dart';
import 'package:simple_plate/models/weight_plan.dart';
import 'package:simple_plate/screens/premium/premium_screen.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/services/subscription_service.dart';
import 'package:simple_plate/ui/theme/plate_theme.dart';
import 'package:simple_plate/utils/weight_math.dart';
import 'package:simple_plate/widgets/weight_plan_card.dart';

import '../helpers/ui_harness.dart';

const _woman = UserProfile(
  age: 34,
  sex: BiologicalSex.female,
  heightCm: 168,
  weightKg: 74,
  activityLevel: ActivityLevel.light,
  weightGoal: WeightGoal.maintain,
);

const _food = FoodItem(
  id: 'f',
  name: 'Everything',
  brand: '',
  caloriesPer100: 100,
  proteinPer100: 0,
  carbsPer100: 0,
  fatPer100: 0,
);

void main() {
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
    WidgetTester tester, {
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
            debugShowCheckedModeBanner: false,
            theme: buildPlateTheme(brightness),
            locale: locale ?? testLocale ?? const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SafeArea(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: const [
                    // As on Today, and below it as on the Goals tab.
                    WeightPlanCheckIn(),
                    SizedBox(height: 40),
                    WeightPlanCard(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pump();
    await tester.tap(what);
    await settle(tester);
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  final day = DateTime.now();
  WeightPlan plan({double start = 74, double target = 68}) => WeightPlan(
    targetKg: target,
    startKg: start,
    startedAt: day.subtract(const Duration(days: 28)),
    weeklyKg: 0.5,
  );

  /// Four weeks at 1900 kcal without losing anything.
  Future<void> standStill() async {
    for (var d = 27; d >= 0; d--) {
      final at = DateTime(day.year, day.month, day.day - d, 1);
      if (d > 0) {
        await store.logFood(
          _food,
          1900,
          MealType.lunch,
          at: at,
          promptReview: false,
        );
      }
      if (d % 3 == 0) await store.logWeight(74, at: at);
    }
  }

  testWidgets('somebody new answers the questions first', (tester) async {
    await show(tester);
    await tap(tester, find.byKey(const Key('weight_plan_start')));
    await tester.enterText(field('Age'), '34');
    await tester.enterText(field('Height'), '168');
    await tester.enterText(field('Weight'), '74');
    await settle(tester);
    await shot(tester, 'plan_questions');
    expect(find.text('Lose weight'), findsNothing);
    final goals = store.goals.toJson();
    await tap(tester, find.text('Continue'));

    // Straight on to the target, with the weight filled in and the daily
    // goals untouched.
    expect(store.goals.toJson(), goals);
    expect(store.userProfile!.age, 34);
    expect(find.widgetWithText(TextField, '74'), findsOneWidget);
    await tester.enterText(field('Target weight'), '68');
    await settle(tester);
    await shot(tester, 'plan_sheet');
    await tap(tester, find.byKey(const Key('weight_plan_save')));

    final saved = store.weightPlan!;
    expect((saved.startKg, saved.targetKg, saved.weeklyKg), (74, 68, 0.5));
    expect(store.latestWeight!.kg, 74);
    // A moderately active man, as nothing else was chosen: 1625 * 1.55 - 550.
    expect(store.goals.dailyCalories, 1970);
    expect(find.text('6 kg to go'), findsOneWidget);
    expect(find.textContaining('Around '), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'the weight in the questions counts, also with an older weigh-in',
    (tester) async {
      await store.logWeight(90, at: day.subtract(const Duration(days: 20)));
      await show(tester);
      await tap(tester, find.byKey(const Key('weight_plan_start')));
      await tester.enterText(field('Age'), '34');
      await tester.enterText(field('Height'), '168');
      await tester.enterText(field('Weight'), '75,5');
      await tap(tester, find.text('Continue'));
      expect(find.widgetWithText(TextField, '75.5'), findsOneWidget);
      expect(store.latestWeight!.kg, 75.5);
      await tester.enterText(field('Target weight'), '70');
      await settle(tester);
      await tap(tester, find.byKey(const Key('weight_plan_save')));
      expect(store.weightPlan!.startKg, 75.5);
      expect(store.weightLog.length, 2);
    },
  );

  testWidgets('a decimal comma where the language writes one', (tester) async {
    await store.saveUserProfile(_woman);
    await store.setWeightPlan(plan(target: 68.5));
    await store.logWeight(73.2);
    await show(tester, locale: const Locale('de'));
    await tap(tester, find.byKey(const Key('weight_plan_edit')));
    expect(find.widgetWithText(TextField, '73,2'), findsOneWidget);
    expect(find.widgetWithText(TextField, '68,5'), findsOneWidget);
    await tap(tester, find.byKey(const Key('weight_plan_save')));
    expect(store.weightLog.length, 1);
    expect(store.weightPlan!.targetKg, 68.5);
  });

  testWidgets('closing the questions changes nothing', (tester) async {
    await show(tester);
    await tap(tester, find.byKey(const Key('weight_plan_start')));
    await tester.tapAt(const Offset(200, 10));
    await settle(tester);
    expect(store.userProfile, isNull);
    expect(store.weightPlan, isNull);
  });

  testWidgets('the daily goal can stay as it is', (tester) async {
    await store.saveUserProfile(_woman);
    await show(tester);
    await tap(tester, find.byKey(const Key('weight_plan_start')));
    await tester.enterText(field('Target weight'), '70,5');
    await settle(tester);
    await tap(tester, find.byType(Switch));
    final before = store.goals.dailyCalories;
    await tap(tester, find.byKey(const Key('weight_plan_save')));
    expect(store.goals.dailyCalories, before);
    expect(store.weightPlan!.targetKg, 70.5);
  });

  testWidgets('a target below a healthy weight is refused', (tester) async {
    await store.saveUserProfile(_woman);
    await show(tester);
    await tap(tester, find.byKey(const Key('weight_plan_start')));
    await tester.enterText(field('Target weight'), '50');
    await settle(tester);
    // 18.5 * 1.68² = 52.21, rounded up.
    expect(find.textContaining('Choose 52.3 kg or more'), findsOneWidget);
    await shot(tester, 'plan_too_low');
    await tap(tester, find.byKey(const Key('weight_plan_save')));
    expect(store.weightPlan, isNull);

    await tester.enterText(field('Target weight'), '52.3');
    await settle(tester);
    await tap(tester, find.byKey(const Key('weight_plan_save')));
    expect(store.weightPlan!.targetKg, 52.3);
  });

  testWidgets('a child gets no plan to lose weight, but can keep it', (
    tester,
  ) async {
    await store.saveUserProfile(
      const UserProfile(
        age: 14,
        sex: BiologicalSex.female,
        heightCm: 160,
        weightKg: 60,
        activityLevel: ActivityLevel.moderate,
        weightGoal: WeightGoal.maintain,
      ),
    );
    await show(tester);
    await tap(tester, find.byKey(const Key('weight_plan_start')));
    await tester.enterText(field('Target weight'), '55');
    await settle(tester);
    expect(find.textContaining('still growing'), findsOneWidget);
    await tap(tester, find.byKey(const Key('weight_plan_save')));
    expect(store.weightPlan, isNull);

    await tester.enterText(field('Target weight'), '60');
    await settle(tester);
    expect(find.textContaining('still growing'), findsNothing);
    await tap(tester, find.byKey(const Key('weight_plan_save')));
    expect(store.weightPlan!.direction, WeightGoal.maintain);
  });

  testWidgets('says so when the pace would mean eating too little', (
    tester,
  ) async {
    await store.saveUserProfile(
      const UserProfile(
        age: 60,
        sex: BiologicalSex.female,
        heightCm: 158,
        weightKg: 66,
        activityLevel: ActivityLevel.sedentary,
        weightGoal: WeightGoal.maintain,
      ),
    );
    await show(tester);
    await tap(tester, find.byKey(const Key('weight_plan_start')));
    await tester.enterText(field('Target weight'), '60');
    await settle(tester);
    expect(find.text('1200 kcal a day'), findsOneWidget);
    expect(find.textContaining("isn't healthy"), findsOneWidget);
    await shot(tester, 'plan_limited');
  });

  testWidgets('works in pounds', (tester) async {
    await store.saveUserProfile(_woman);
    await store.setWeightUnit(WeightUnit.lb);
    await show(tester);
    await tap(tester, find.byKey(const Key('weight_plan_start')));
    await tester.enterText(field('Target weight'), '150');
    await settle(tester);
    for (final pace in ['0.5 lb', '1 lb', '1.5 lb']) {
      expect(find.text(pace), findsWidgets, reason: pace);
    }
    await tap(tester, find.text('1.5 lb').first);
    await tap(tester, find.byKey(const Key('weight_plan_save')));
    expect(store.weightPlan!.targetKg, closeTo(68.04, 0.01));
    expect(store.weightPlan!.weeklyKg, closeTo(0.68, 0.01));
  });

  testWidgets('changing the target keeps the way behind it', (tester) async {
    await store.saveUserProfile(_woman);
    await store.setWeightPlan(plan());
    await store.logWeight(71);
    await show(tester);
    await tap(tester, find.byKey(const Key('weight_plan_edit')));
    await tester.enterText(field('Target weight'), '66');
    await settle(tester);
    await tap(tester, find.byKey(const Key('weight_plan_save')));
    expect((store.weightPlan!.startKg, store.weightPlan!.targetKg), (74, 66));
    // The weight was known already.
    expect(store.weightLog.length, 1);

    // Turning round starts again from here.
    await tap(tester, find.byKey(const Key('weight_plan_edit')));
    await tester.enterText(field('Target weight'), '76');
    await settle(tester);
    await tap(tester, find.byKey(const Key('weight_plan_save')));
    expect((store.weightPlan!.startKg, store.weightPlan!.targetKg), (71, 76));
  });

  testWidgets('removing can be undone', (tester) async {
    await store.saveUserProfile(_woman);
    await store.setWeightPlan(plan());
    await show(tester);
    await tap(tester, find.byKey(const Key('weight_plan_edit')));
    await tap(tester, find.byKey(const Key('weight_plan_remove')));
    expect(store.weightPlan, isNull);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(store.weightPlan!.targetKg, 68);
  });

  testWidgets('reaching the target asks what comes next', (tester) async {
    await store.saveUserProfile(_woman);
    await store.setWeightPlan(plan(), calories: 1440);
    await store.logWeight(67.8);
    await show(tester);
    // On Today and on the Goals tab.
    expect(find.text("You've reached your target weight!"), findsNWidgets(2));
    await shot(tester, 'plan_reached');
    await tap(tester, find.text('Keep this weight').first);
    expect(store.weightPlan!.direction, WeightGoal.maintain);
    // What she uses at 67.8 kg: 1.375 * 1397 = 1921.
    expect(store.goals.dailyCalories, 1920);
    expect(find.text("You've reached your target weight!"), findsNothing);
    expect(find.text('Holding steady'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a new target after reaching one starts from here', (
    tester,
  ) async {
    await store.saveUserProfile(_woman);
    await store.setWeightPlan(plan());
    await store.logWeight(67.8);
    await show(tester);
    await tap(tester, find.text('New target').first);
    expect(find.byKey(const Key('weight_plan_remove')), findsNothing);
    await tester.enterText(field('Target weight'), '65');
    await settle(tester);
    await tap(tester, find.byKey(const Key('weight_plan_save')));
    expect((store.weightPlan!.startKg, store.weightPlan!.targetKg), (67.8, 65));
  });

  testWidgets('reaching the target: "Not now" lasts until the next weigh-in', (
    tester,
  ) async {
    await store.saveUserProfile(_woman);
    await store.setWeightPlan(plan(), calories: 1440);
    await store.logWeight(67.8, at: day.subtract(const Duration(minutes: 5)));
    await show(tester);
    await tap(tester, find.text('Not now'));
    // Still on the Goals tab, where the target can be changed or removed.
    expect(find.text("You've reached your target weight!"), findsOneWidget);
    expect(find.text('Not now'), findsNothing);
    expect(store.goals.dailyCalories, 1440);
    await tap(tester, find.byKey(const Key('weight_plan_edit')));
    expect(find.byKey(const Key('weight_plan_remove')), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);

    await store.logWeight(67.5);
    await settle(tester);
    expect(find.text('Not now'), findsOneWidget);
  });

  group('the adaptive goal', () {
    testWidgets('free: the plan is all there, the tile opens Premium', (
      tester,
    ) async {
      await store.saveUserProfile(_woman);
      await store.setWeightPlan(plan(), calories: 1900);
      await standStill();
      await show(tester);
      expect(find.textContaining('Around '), findsOneWidget);
      expect(find.text('Use this goal'), findsNothing);
      await shot(tester, 'plan_free');
      await tap(tester, find.byKey(const Key('adaptive_goal_teaser')));
      expect(find.byType(PremiumScreen), findsOneWidget);
    });

    testWidgets('Premium: shows how much is still missing', (tester) async {
      await SubscriptionService.instance.debugSetPremium(true);
      await store.saveUserProfile(_woman);
      await store.setWeightPlan(plan());
      await store.logWeight(73.5);
      await show(tester);
      expect(find.text('0 of 10 days with all your meals'), findsOneWidget);
      expect(find.text('1 of 4 weigh-ins'), findsOneWidget);
      await shot(tester, 'plan_measuring');
    });

    testWidgets('Premium: says so when meals are missing', (tester) async {
      await SubscriptionService.instance.debugSetPremium(true);
      await store.saveUserProfile(_woman);
      await store.setWeightPlan(plan(), calories: 1900);
      // Whole days on paper, but fewer calories than a body at rest uses.
      for (var d = 27; d >= 0; d--) {
        final at = DateTime(day.year, day.month, day.day - d, 1);
        for (final meal in [MealType.lunch, MealType.dinner]) {
          await store.logFood(_food, 550, meal, at: at, promptReview: false);
        }
        if (d % 3 == 0) await store.logWeight(74, at: at);
      }
      await show(tester);
      expect(find.textContaining('some meals are probably'), findsOneWidget);
      expect(find.textContaining('kcal a day'), findsNothing);
      expect(find.text('Use this goal'), findsNothing);
      await shot(tester, 'plan_meals_missing');
    });

    testWidgets('Premium: a new goal, from Today', (tester) async {
      await SubscriptionService.instance.debugSetPremium(true);
      await store.saveUserProfile(_woman);
      await store.setWeightPlan(plan(), calories: 1900);
      await standStill();
      await show(tester);
      expect(find.textContaining('New daily goal: '), findsNWidgets(2));
      expect(find.text('Your weight: 0 kg per week.'), findsOneWidget);
      // Standing still never gets there.
      expect(find.textContaining('Around '), findsNothing);
      await shot(tester, 'plan_due');
      await tap(tester, find.text('Use this goal').first);
      expect(store.goals.dailyCalories, inInclusiveRange(1300, 1450));
      expect(find.text('Your daily goal still fits.'), findsOneWidget);
      expect(find.textContaining('Next check: '), findsOneWidget);
      expect(find.text('Use this goal'), findsNothing);
      await shot(tester, 'plan_fits');
    });

    testWidgets('Premium: "Not now" keeps it off Today for a week', (
      tester,
    ) async {
      await SubscriptionService.instance.debugSetPremium(true);
      await store.saveUserProfile(_woman);
      await store.setWeightPlan(plan(), calories: 1900);
      await standStill();
      await show(tester);
      await tap(tester, find.text('Not now'));
      expect(store.goals.dailyCalories, 1900);
      expect(find.text('Not now'), findsNothing);
      // It is still there on the Goals tab.
      await tap(tester, find.text('Use this goal'));
      expect(store.goals.dailyCalories, lessThan(1900));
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
        Future<void> look2() => show(
          tester,
          size: size,
          textScale: scale,
          brightness: brightness,
          locale: locale,
        );
        await look2();
        await SubscriptionService.instance.debugSetPremium(true);
        await store.saveUserProfile(_woman);
        await store.setWeightPlan(plan(), calories: 1900);
        await look2();
        await shot(tester, 'plan_measuring_$name');
        await tap(tester, find.byKey(const Key('weight_plan_edit')));
        await shot(tester, 'plan_sheet_$name');
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await settle(tester);
        await standStill();
        await settle(tester);
        await shot(tester, 'plan_due_$name');
        await SubscriptionService.instance.debugSetPremium(false);
        await settle(tester);
        await shot(tester, 'plan_free_$name');
        await store.logWeight(67);
        await settle(tester);
        await shot(tester, 'plan_reached_$name');
        expect(tester.takeException(), isNull);
      });
    }
  });
}
