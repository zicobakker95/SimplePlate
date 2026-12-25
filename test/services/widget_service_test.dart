import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/models/activity_entry.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/services/widget_service.dart';

/// What the home screen widget gets to read.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('home_widget');

  late Map<String, Object?> saved;
  late List<Map<Object?, Object?>> updates;

  setUp(() {
    saved = {};
    updates = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = call.arguments;
      if (call.method == 'saveWidgetData') {
        saved['${(args as Map)['id']}'] = args['data'];
      }
      if (call.method == 'updateWidget') updates.add(args as Map);
      return true;
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  const rice = FoodItem(
    id: 'rice',
    name: 'Rice',
    caloriesPer100: 130,
    proteinPer100: 2.7,
    carbsPer100: 28,
    fatPer100: 0.3,
  );

  WidgetDay dayOf(
    DateTime day, {
    double eaten = 0,
    double burned = 0,
    WidgetMacro protein = (eaten: 0, goal: 150),
  }) => WidgetDay(
    day: day,
    eaten: eaten,
    burned: burned,
    goal: 2000,
    protein: protein,
    carbs: (eaten: 0, goal: 200),
    fat: (eaten: 0, goal: 65),
  );

  Future<FoodStore> open([Map<String, Object> prefs = const {}]) async {
    SharedPreferences.setMockInitialValues(prefs);
    final store = FoodStore(await StorageService.init());
    await pumpEventQueue();
    return store;
  }

  test('a day is written the way LocalDate reads it', () {
    expect(dayOf(DateTime(2026, 1, 5, 23, 59)).dayKey, '2026-01-05');
    expect(dayOf(DateTime(2026, 12, 25)).dayKey, '2026-12-25');
  });

  test('activity counts against the food, never below zero', () {
    WidgetDay sum(double eaten, double burned) =>
        dayOf(DateTime(2026), eaten: eaten, burned: burned);
    expect(sum(1200.4, 0).net, 1200);
    expect(sum(1200, 300).net, 900);
    expect(sum(100, 300).net, 0);
  });

  test('opening the app fills the widget', () async {
    await open();
    expect(saved['net'], 0);
    expect(saved['goal_calories'], isA<int>());
    expect(saved['day'], matches(r'^\d{4}-\d\d-\d\d$'));
    // As a full class name: the plugin puts the package in front of any other.
    expect(
      updates.last['qualifiedAndroidName'],
      'com.zibaentertainment.simple_plate.CalorieWidgetProvider',
    );
    expect(updates.last['android'], isNull);
  });

  test('food and activity both reach the widget, as whole numbers', () async {
    final store = await open();
    final entry = await store.logFood(rice, 250, MealType.lunch);
    await pumpEventQueue();
    expect(saved['net'], 325);
    expect(saved['burned'], 0);

    final walk = ActivityEntry(
      id: 'walk',
      name: 'Walk',
      caloriesBurned: 100,
      durationMinutes: 30,
      loggedAt: DateTime.now(),
    );
    await store.logActivity(walk);
    await pumpEventQueue();
    expect(saved['net'], 225);
    expect(saved['burned'], 100);

    await store.deleteActivity('walk');
    await store.deleteEntry(entry.id);
    await pumpEventQueue();
    expect(saved['net'], 0);
    expect(saved['burned'], 0);
    expect(
      saved.values.whereType<double>(),
      isEmpty,
      reason: 'the plugin stores a double as the bits of a Long',
    );
  });

  test('food logged on another day stays off the widget', () async {
    final store = await open();
    final now = DateTime.now();
    await store.logFood(
      rice,
      250,
      MealType.lunch,
      at: DateTime(now.year, now.month, now.day - 2, 12),
    );
    await pumpEventQueue();
    expect(saved['net'], 0);
  });

  // Kotlin does not compile on this Mac; at least the names have to match.
  test('the Android widget reads what the app writes', () async {
    await open();
    final kt = File(
      'android/app/src/main/kotlin/com/zibaentertainment/simple_plate/CalorieWidgetProvider.kt',
    ).readAsStringSync();
    final read = {
      for (final m in RegExp(r'data\.get(Int|String)\("(\w+)"').allMatches(kt))
        m[2]!: m[1]!,
    };
    expect(read.keys.toSet(), saved.keys.toSet());
    for (final MapEntry(:key, value: type) in read.entries) {
      expect(saved[key], type == 'Int' ? isA<int>() : isA<String>());
    }
  });

  test('every widget text is there in every language of the app', () {
    const res = 'android/app/src/main/res';
    Map<String, String> strings(String folder) => {
      for (final m in RegExp(
        r'<string name="(widget_\w+)">(.*?)</string>',
      ).allMatches(File('$res/$folder/strings.xml').readAsStringSync()))
        m[1]!: m[2]!,
    };
    final en = strings('values');
    final used = RegExp(r'(?:R\.string\.|@string/)(widget_\w+)')
        .allMatches(
          [
            for (final f in Directory(
              'android/app/src/main',
            ).listSync(recursive: true).whereType<File>())
              if (f.path.endsWith('.kt') || f.path.endsWith('.xml'))
                f.readAsStringSync(),
          ].join('\n'),
        )
        .map((m) => m[1]!)
        .toSet();
    expect(en.keys.toSet(), used);
    for (final lang in [
      'de',
      'es',
      'fr',
      'it',
      'ja',
      'nl',
      'pl',
      'pt',
      'tr',
      'b+zh+Hant',
    ]) {
      final other = strings('values-$lang');
      expect(other.keys, en.keys, reason: lang);
      for (final key in en.keys) {
        expect(
          other[key]!.contains(r'%1$d'),
          en[key]!.contains(r'%1$d'),
          reason: '$lang $key',
        );
        expect(
          other[key],
          isNot(contains(RegExp(r"(?<!\\)'"))),
          reason: '$lang $key: an apostrophe has to be escaped',
        );
      }
    }
  });
}
