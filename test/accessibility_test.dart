// What VoiceOver, TalkBack and a finger need, on every stop of the walk
// through the main screens: a name for everything that can be tapped or typed
// in, and room to hit it.
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/screens/history/history_screen.dart';
import 'package:simple_plate/screens/onboarding/onboarding_screen.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/services/subscription_service.dart';
import 'package:simple_plate/ui/theme/appearance.dart';
import 'package:simple_plate/ui/theme/plate_theme.dart';

import 'helpers/ui_harness.dart';
import 'helpers/walkthrough.dart';

/// Everything a screen reader stops at now, from top to bottom.
List<SemanticsData> _stops(WidgetTester tester) {
  final stops = <SemanticsData>[];
  bool visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (!data.flagsCollection.isHidden) stops.add(data);
    if (!node.mergeAllDescendantsIntoThisNode) node.visitChildren(visit);
    return true;
  }

  visit(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
  return stops;
}

void main() {
  setUpAll(() async {
    await loadUiFonts();
    mockPlugins();
  });

  testWidgets('every screen can be read out and tapped', (tester) async {
    await usePhoneSurface(tester);
    final handle = tester.ensureSemantics();
    SharedPreferences.setMockInitialValues({});
    final storage = (await tester.runAsync(StorageService.init))!;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FoodStore(storage)),
          ChangeNotifierProvider(create: (_) => AppearanceController(storage)),
        ],
        child: Consumer<AppearanceController>(
          builder: (context, appearance, _) => MaterialApp(
            theme: buildPlateTheme(Brightness.light),
            darkTheme: buildPlateTheme(Brightness.dark),
            themeMode: appearance.value,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const OnboardingScreen(),
          ),
        ),
      ),
    );
    await settle(tester);

    final problems = <String>[];
    // 44, except for the days of the calendar: seven of them share the width.
    const size = MinimumTapTargetGuideline(
      size: Size(42, 42),
      link: 'https://developer.apple.com/design/human-interface-guidelines',
    );
    await walkMainScreens(
      tester,
      capture: (screen) async {
        for (final guideline in [labeledTapTargetGuideline, size]) {
          final result = await guideline.evaluate(tester);
          if (!result.passed) problems.add('$screen: ${result.reason}');
        }
        for (final stop in _stops(tester)) {
          final flags = stop.flagsCollection;
          if (flags.isTextField && stop.label.isEmpty && stop.hint.isEmpty) {
            problems.add('$screen: no name for the field "${stop.value}"');
          }
          // Read out as a button, but a double tap does nothing.
          if (flags.isButton &&
              flags.isEnabled != Tristate.isFalse &&
              flags.isSelected != Tristate.isTrue &&
              !stop.hasAction(SemanticsAction.tap)) {
            problems.add('$screen: "${stop.label}" can\'t be tapped');
          }
        }
      },
    );
    expect(problems, isEmpty, reason: problems.join('\n'));
    handle.dispose();
  });

  testWidgets('a day of the calendar says its date and calories once', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 3000);
    addTearDown(tester.view.reset);
    final handle = tester.ensureSemantics();
    SharedPreferences.setMockInitialValues({});
    final storage = (await tester.runAsync(StorageService.init))!;
    final store = FoodStore(storage);
    await store.logFood(
      const FoodItem(
        id: 'oats',
        name: 'Oats',
        caloriesPer100: 370,
        proteinPer100: 13,
        carbsPer100: 60,
        fatPer100: 7,
      ),
      100,
      MealType.snack,
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: store),
          ChangeNotifierProvider.value(value: SubscriptionService.instance),
        ],
        child: MaterialApp(
          theme: buildPlateTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HistoryScreen(),
        ),
      ),
    );
    await settle(tester);
    final today = DateFormat.MMMd('en').format(DateTime.now());
    expect(find.bySemanticsLabel('$today, 370 kcal'), findsOneWidget);
    handle.dispose();
  });
}
