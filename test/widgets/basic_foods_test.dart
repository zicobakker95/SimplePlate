// The foods that come with the app, in the food search: there at once, without
// a connection, once each, and complete when they are logged.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/screens/log/add_food_screen.dart';
import 'package:simple_plate/screens/log/food_detail_screen.dart';
import 'package:simple_plate/services/basic_foods.dart';
import 'package:simple_plate/services/food_search_service.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/openfoodfacts_service.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/ui/theme/appearance.dart';

import '../helpers/ui_harness.dart';

const _packet = FoodItem(
  id: '8710000000001',
  name: 'Banana crisps',
  caloriesPer100: 520,
  proteinPer100: 2,
  carbsPer100: 58,
  fatPer100: 31,
);

/// Answers with [results], fails without a connection when they are null, or
/// never answers.
class _Search extends FoodSearchService {
  _Search(this.results, {this.answers = true});
  final List<FoodItem>? results;
  final bool answers;

  @override
  Stream<FoodSearchResult> search(String query, {Locale? locale}) async* {
    if (!answers) {
      yield* StreamController<FoodSearchResult>().stream;
    } else if (results case final items?) {
      yield FoodSearchResult(items);
    } else {
      throw OpenFoodFactsException('No connection');
    }
  }
}

void main() {
  final locale = testLocale ?? const Locale('en');
  final l10n = lookupAppLocalizations(locale);
  late StorageService storage;
  late FoodStore store;
  Object? picked;

  setUpAll(() async {
    await loadUiFonts();
    mockPlugins();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({'sp.onboarding.v1': true});
    storage = await StorageService.init();
    store = FoodStore(storage);
    picked = null;
  });

  Future<void> open(
    WidgetTester tester,
    FoodSearchService search, {
    bool pickMode = false,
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
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () async {
                    picked = await Navigator.of(context).push<Object?>(
                      MaterialPageRoute(
                        builder: (_) => AddFoodScreen(
                          searchService: search,
                          pickMode: pickMode,
                        ),
                      ),
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField).first, text);
    await tester.pump(const Duration(milliseconds: 700)); // debounce
    await settle(tester);
  }

  String word(String key) => BasicFoods.all(
    locale.languageCode,
  ).firstWhere((f) => f.id == 'basic-$key').name;
  Finder header() => find.text(l10n.sectionBasicFoods.toUpperCase());

  testWidgets('are there while the online search is still busy', (
    tester,
  ) async {
    await open(tester, _Search(null, answers: false));
    await tester.enterText(find.byType(TextField).first, word('banana'));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text(word('banana')), findsWidgets);
    expect(find.text(l10n.basicFoodsHint), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
    await settle(tester);
    expect(header(), findsOneWidget);
    await shot(tester, 'basic_foods_busy');
  });

  testWidgets('are there without a connection, above the retry', (
    tester,
  ) async {
    await open(tester, _Search(null));
    await type(tester, word('banana'));

    expect(header(), findsOneWidget);
    expect(find.text(l10n.foodSearchUnreachable), findsOneWidget);
    expect(
      tester.getTopLeft(header()).dy,
      lessThan(tester.getTopLeft(find.text(l10n.foodSearchUnreachable)).dy),
    );
    expect(tester.takeException(), isNull);
    await shot(tester, 'basic_foods_offline');
  });

  testWidgets('stand above what was found online', (tester) async {
    await open(tester, _Search([_packet]));
    await type(tester, word('banana'));

    expect(header(), findsOneWidget);
    expect(find.text('Banana crisps'), findsOneWidget);
    expect(
      tester.getTopLeft(header()).dy,
      lessThan(tester.getTopLeft(find.text('Banana crisps')).dy),
    );
    await shot(tester, 'basic_foods_online');
  });

  testWidgets('nothing online: a quiet line, and the ways out stay', (
    tester,
  ) async {
    await open(tester, _Search([]));
    await type(tester, word('banana'));

    expect(header(), findsOneWidget);
    expect(find.text(l10n.noMatchFor(word('banana'))), findsOneWidget);
    expect(find.text(l10n.noMatchHint), findsNothing);
    expect(find.text(l10n.addAsCustomFood), findsOneWidget);
    expect(find.text(l10n.quickAddCalories), findsOneWidget);
    await shot(tester, 'basic_foods_nothing_online');
  });

  testWidgets('no header when none of them match', (tester) async {
    await open(tester, _Search([]));
    await type(tester, 'xyzzyq');

    expect(header(), findsNothing);
    expect(find.text(l10n.noMatchHint), findsOneWidget);
  });

  testWidgets('logs with every value and a usual portion', (tester) async {
    await open(tester, _Search(null));
    await type(tester, word('banana'));
    await tester.tap(find.text(word('banana')).last);
    await settle(tester);

    expect(find.byType(FoodDetailScreen), findsOneWidget);
    final add = find.descendant(
      of: find.byType(FoodDetailScreen),
      matching: find.byType(PtButton),
    );
    await tester.ensureVisible(add.last);
    await settle(tester);
    await shot(tester, 'basic_foods_detail');
    await tester.tap(add.last);
    await settle(tester);

    final entry = store.todayEntries.single;
    expect(entry.foodItemId, 'basic-banana');
    expect(entry.servingGrams, 120, reason: 'one banana');
    expect(entry.facts?.fiber, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('one that was logged before is not listed twice', (tester) async {
    final banana = BasicFoods.search(
      word('banana'),
      locale.languageCode,
    ).firstWhere((f) => f.id == 'basic-banana');
    await store.logFood(banana, 120, MealType.snack, promptReview: false);

    await open(tester, _Search(null));
    await type(tester, banana.name);
    expect(
      find.byWidgetPredicate((w) => w.key == const ValueKey('basic-banana')),
      findsOneWidget,
    );
    expect(find.text(l10n.sectionYourFoods.toUpperCase()), findsOneWidget);
  });

  testWidgets('can be an ingredient of a recipe', (tester) async {
    await open(tester, _Search(null), pickMode: true);
    await type(tester, word('banana'));
    await tester.tap(find.text(word('banana')).last);
    await settle(tester);

    final food = picked! as FoodItem;
    expect(food.id, 'basic-banana');
    expect(food.facts, isNotNull);
  });

  testWidgets('fit a small phone with large text, and the dark', (
    tester,
  ) async {
    await open(
      tester,
      _Search([_packet]),
      brightness: Brightness.dark,
      textScale: 1.6,
      size: const Size(320 * 3, 640 * 3),
    );
    await type(tester, word('banana'));
    expect(tester.takeException(), isNull);
    await shot(tester, 'basic_foods_small');
  });

  testWidgets('say cooked or raw on a small phone with large text', (
    tester,
  ) async {
    await open(
      tester,
      _Search(null),
      textScale: 1.8,
      size: const Size(320 * 3, 1400 * 3),
    );
    for (final key in ['chicken-breast', 'chicken-breast-raw']) {
      await type(tester, word(key));
      final name = find.descendant(
        of: find.text(word(key)).last,
        matching: find.byType(RichText),
      );
      final text = tester.renderObject<RenderParagraph>(name);
      expect(text.didExceedMaxLines, isFalse, reason: word(key));
    }
  });
}
