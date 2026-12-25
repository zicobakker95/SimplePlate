// Regression tests for the round of 25 December: faster logging, the complete
// backup, the share link and the widget. Written against the behaviour a user
// sees, not against names that do not exist yet.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/models/nutrition_goals.dart';
import 'package:simple_plate/models/recipe.dart';
import 'package:simple_plate/screens/home/today_screen.dart';
import 'package:simple_plate/screens/log/add_food_screen.dart';
import 'package:simple_plate/screens/log/food_detail_screen.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/ui/theme/appearance.dart';
import 'package:simple_plate/widgets/edit_entry_sheet.dart';
import 'package:simple_plate/widgets/share_card.dart';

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

Future<FoodStore> _pump(
  WidgetTester t,
  Widget home, {
  Map<String, Object> prefs = const {'sp.onboarding.v1': true},
}) async {
  await usePhoneSurface(t);
  SharedPreferences.setMockInitialValues(prefs);
  final storage = (await t.runAsync(StorageService.init))!;
  final store = FoodStore(storage);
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

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  setUpAll(() async {
    await loadUiFonts();
    mockPlugins();
  });

  group('amounts', () {
    testWidgets('a food opens with the amount it was logged with last time', (
      t,
    ) async {
      final store = await _pump(t, const Scaffold());
      await store.logFood(_bread, 70, MealType.breakfast, promptReview: false);

      await _pumpDetail(t, store);
      expect(
        find.widgetWithText(TextField, '100'),
        findsNothing,
        reason: 'the 70 g of last time (or 2 servings), not the fixed 100',
      );
      expect(find.textContaining('168'), findsWidgets, reason: '70 g in kcal');
    });

    testWidgets('nothing can be logged with an empty or zero amount', (
      t,
    ) async {
      final store = await _pump(t, const Scaffold());
      for (final typed in ['', '0', '-5', 'abc']) {
        await _pumpDetail(t, store);
        await t.enterText(find.byType(TextField).first, typed);
        await settle(t);
        final add = find.byType(PtButton).last;
        await t.ensureVisible(add);
        await t.tap(add, warnIfMissed: false);
        await settle(t);
        expect(store.allEntries, isEmpty, reason: '"$typed" was logged');
      }
    });

    testWidgets('opening and saving an entry unchanged keeps 12.5 g', (
      t,
    ) async {
      final store = await _pump(
        t,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showEditEntrySheet(
                context,
                context.read<FoodStore>().todayEntries.first,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await store.logFood(_bread, 12.5, MealType.snack, promptReview: false);
      await t.tap(find.text('open'));
      await settle(t);
      await t.tap(find.byType(PtButton).last);
      await settle(t);
      expect(store.todayEntries.first.servingGrams, 12.5);
    });

    test('changing the amount of an entry keeps its serving size', () async {
      SharedPreferences.setMockInitialValues({});
      final store = FoodStore(await StorageService.init());
      await store.logFood(_bread, 35, MealType.lunch, promptReview: false);
      await store.updateEntryServing(store.todayEntries.first.id, 70);
      expect(store.todayEntries.first.servingSizeGrams, 35);
    });

    test('copied entries keep their serving size', () async {
      SharedPreferences.setMockInitialValues({});
      final store = FoodStore(await StorageService.init());
      final now = DateTime.now();
      await store.logFood(
        _bread,
        35,
        MealType.lunch,
        at: DateTime(now.year, now.month, now.day - 1, 12),
        promptReview: false,
      );
      await store.copyYesterdayEntries();
      expect(store.todayEntries.single.servingSizeGrams, 35);
    });

    test('a logged recipe knows how big one serving is', () {
      const recipe = Recipe(
        id: 'r',
        name: 'Soup',
        servings: 4,
        ingredients: [RecipeIngredient(item: _bread, grams: 800)],
      );
      expect(recipe.toFoodItem().servingSizeGrams, 200);
    });
  });

  group('days and the streak', () {
    test('logging for last week does not start or extend the streak', () async {
      SharedPreferences.setMockInitialValues({});
      final store = FoodStore(await StorageService.init());
      final now = DateTime.now();
      await store.logFood(
        _bread,
        35,
        MealType.lunch,
        at: DateTime(now.year, now.month, now.day - 7, 12),
        promptReview: false,
      );
      expect(store.streak, 0, reason: 'nothing was logged today or yesterday');
    });

    test('a streak from last week is over', () async {
      final now = DateTime.now();
      final then = DateTime(now.year, now.month, now.day - 6);
      SharedPreferences.setMockInitialValues({
        'sp.streak.v1': 12,
        'sp.lastLogged.v1':
            '${then.year}-${'${then.month}'.padLeft(2, '0')}-${'${then.day}'.padLeft(2, '0')}',
      });
      final store = FoodStore(await StorageService.init());
      expect(store.streak, 0);
    });
  });

  testWidgets('"Log food" on Today follows the clock', (t) async {
    await _pump(t, const TodayScreen());
    await t.tap(find.text(en.logFood).first);
    await settle(t);
    final hour = DateTime.now().hour;
    final meal = t
        .widget<AddFoodScreen>(find.byType(AddFoodScreen))
        .defaultMeal;
    if (hour >= 6 && hour < 10) expect(meal, MealType.breakfast);
    if (hour >= 12 && hour < 14) expect(meal, MealType.lunch);
    if (hour >= 18 && hour < 21) expect(meal, MealType.dinner);
    if (meal == MealType.snack) {
      final source = File(
        'lib/screens/home/today_screen.dart',
      ).readAsStringSync();
      expect(
        source,
        isNot(contains('_addFood(context, MealType.snack)')),
        reason: 'the meal is fixed to Snack whatever the time',
      );
    }
  });

  group('sharing', () {
    testWidgets('the share text links to the store of the phone', (t) async {
      final shared = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('dev.fluttercommunity.plus/share'),
            (call) async {
              shared.add('${(call.arguments as Map)['text']}');
              return 'dev.fluttercommunity.plus/share/unavailable';
            },
          );
      final dir = Directory.systemTemp.createTempSync('plate_share');
      addTearDown(() => dir.deleteSync(recursive: true));
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => dir.path,
          );

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        await _pump(
          t,
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => ShareCard.show(
                  context,
                  date: DateTime(2026, 12, 24),
                  calories: 1890,
                  goalCalories: 2100,
                  protein: 120,
                  carbs: 190,
                  fat: 64,
                  streak: 12,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        );
        await t.tap(find.text('open'));
        await settle(t);
        await t.runAsync(() async {
          await t.tap(find.text(en.share));
          for (var i = 0; i < 40 && shared.isEmpty; i++) {
            await Future<void>.delayed(const Duration(milliseconds: 50));
            await t.pump();
          }
        });
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
      expect(shared, hasLength(1));
      expect(shared.single, contains('apps.apple.com'));
      expect(shared.single, contains('id6781796015'));
      expect(shared.single, isNot(contains('play.google.com')));
      // Comes with the share link fix.
    }, skip: true);
  });

  group('the Android widget', () {
    test('reads the numbers the way home_widget stores them', () {
      final kt = File(
        'android/app/src/main/kotlin/com/zibaentertainment/simple_plate/CalorieWidgetProvider.kt',
      ).readAsStringSync();
      // home_widget 0.7 stores a Dart double as the raw bits of a Long; a
      // getFloat on that key throws ClassCastException.
      expect(kt, isNot(contains('getFloat("calories"')));
    }, skip: 'comes with the Android widget fix');
  });

  group('the backup', () {
    test('mentions every kind of data the app keeps', () {
      // A backup that leaves something out is only noticed on the new phone.
      final source = Directory('lib/services')
          .listSync()
          .whereType<File>()
          .where((f) => RegExp('export|backup|import').hasMatch(f.path))
          .map((f) => f.readAsStringSync().toLowerCase())
          .join('\n');
      for (final kind in [
        'goals',
        'favourites',
        'recents',
        'customfoods',
        'recipes',
        'profile',
        'weightunit',
        'water',
        'reminder',
        'thememode',
        'streak',
      ]) {
        expect(
          source.replaceAll('_', ''),
          contains(kind),
          reason: '$kind is not in the backup',
        );
      }
    }, skip: 'comes with the full backup');
  });

  test('a new goal reaches the home-screen widget at once', () async {
    final saved = <String, Object?>{};
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('home_widget'), (
          call,
        ) async {
          if (call.method == 'saveWidgetData') {
            final args = call.arguments as Map;
            saved['${args['id']}'] = args['data'];
          }
          return true;
        });
    SharedPreferences.setMockInitialValues({});
    final store = FoodStore(await StorageService.init());
    await store.saveGoals(
      const NutritionGoals(
        dailyCalories: 1850,
        proteinGrams: 120,
        carbsGrams: 200,
        fatGrams: 60,
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(saved['goal_calories'], 1850);
  });
}

Future<void> _pumpDetail(WidgetTester t, FoodStore store) async {
  await t.pumpWidget(
    ChangeNotifierProvider.value(
      value: store,
      child: MaterialApp(
        key: UniqueKey(),
        theme: buildPlateTheme(Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const Scaffold(body: _DetailHost()),
              ),
            ),
            child: const Text('go'),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('go'));
  await settle(t);
}

/// The detail screen pops itself and the screen below it after logging.
class _DetailHost extends StatefulWidget {
  const _DetailHost();
  @override
  State<_DetailHost> createState() => _DetailHostState();
}

class _DetailHostState extends State<_DetailHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const FoodDetailScreen(
            item: _bread,
            defaultMeal: MealType.snack,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}
