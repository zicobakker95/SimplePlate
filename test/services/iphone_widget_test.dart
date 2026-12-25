import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/services/widget_service.dart';

/// The iPhone widget: what the app hands it, and the parts of the iOS project
/// that go wrong without a word.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const iPhone = MethodChannel('platesimple/widget');
  const android = MethodChannel('home_widget');

  String read(String path) => File(path).readAsStringSync();

  /// The strings under [key] in a plist.
  List<String> plist(String path, String key) {
    final value = RegExp(
      '<key>$key</key>\\s*(<array>.*?</array>|<string>.*?</string>)',
      dotAll: true,
    ).firstMatch(read(path))![1]!;
    return [
      for (final m in RegExp('<string>(.*?)</string>').allMatches(value)) m[1]!,
    ];
  }

  group('on an iPhone', () {
    late List<Map<String, dynamic>> saved;
    late List<String> androidCalls;

    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      saved = [];
      androidCalls = [];
      messenger
        ..setMockMethodCallHandler(iPhone, (call) async {
          if (call.method == 'save') {
            saved.add(jsonDecode(call.arguments as String));
          }
          return null;
        })
        ..setMockMethodCallHandler(android, (call) async {
          androidCalls.add(call.method);
          return null;
        });
    });
    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
      messenger
        ..setMockMethodCallHandler(iPhone, null)
        ..setMockMethodCallHandler(android, null);
    });

    test('food reaches the widget with its macros', () async {
      SharedPreferences.setMockInitialValues({});
      final store = FoodStore(await StorageService.init());
      await pumpEventQueue();
      expect(saved.last['net'], 0);

      const rice = FoodItem(
        id: 'rice',
        name: 'Rice',
        caloriesPer100: 130,
        proteinPer100: 2.7,
        carbsPer100: 28,
        fatPer100: 0.3,
      );
      await store.logFood(rice, 250, MealType.lunch);
      await pumpEventQueue();
      final goals = store.goals;
      expect(saved.last, {
        'day': matches(r'^\d{4}-\d\d-\d\d$'),
        'net': 325,
        'goal': goals.dailyCalories,
        'protein': {'eaten': 7, 'goal': goals.proteinGrams},
        'carbs': {'eaten': 70, 'goal': goals.carbsGrams},
        'fat': {'eaten': 1, 'goal': goals.fatGrams},
      });
      expect(androidCalls, isEmpty, reason: 'home_widget needs an App Group');
    });

    test('a widget that cannot be written never stops the app', () async {
      messenger.setMockMethodCallHandler(iPhone, (call) async {
        throw PlatformException(code: 'keychain', message: '-34018');
      });
      SharedPreferences.setMockInitialValues({});
      FoodStore(await StorageService.init());
      await pumpEventQueue();
    });
  });

  test('the widget reads what the app writes', () {
    final json = WidgetDay(
      day: DateTime(2026, 12, 25),
      eaten: 1540.6,
      burned: 300,
      goal: 2000,
      protein: (eaten: 95.5, goal: 150),
      carbs: (eaten: 118.2, goal: 200),
      fat: (eaten: 41, goal: 65),
    ).toJson();
    expect(json['day'], '2026-12-25');
    expect(json['net'], 1241);
    expect(json['protein'], {'eaten': 96, 'goal': 150});

    // Swift gives up on the whole day when one name or type is off.
    final swift = read(
      'ios/PlateWidget/WidgetDay.swift',
    ).split('extension WidgetDay').first;
    final fields = {
      for (final m in RegExp(
        r'^( +)var ([\w, ]+): (\w+)',
        multiLine: true,
      ).allMatches(swift))
        for (final name in m[2]!.split(', ')) '${m[1]!.length}$name': m[3]!,
    };
    String type(Object value) => switch (value) {
      int() => 'Int',
      String() => 'String',
      _ => 'Macro',
    };
    final protein = json['protein']! as Map<String, int>;
    expect(fields, {
      for (final e in json.entries) '2${e.key}': type(e.value),
      for (final e in protein.entries) '4${e.key}': 'Int',
    });
  });

  test('every widget text is there in every language of the app', () {
    Map<String, String> strings(String lang) => {
      for (final m in RegExp(
        r'^"(\w+)" = "(.*)";$',
        multiLine: true,
      ).allMatches(read('ios/PlateWidget/$lang.lproj/Localizable.strings')))
        m[1]!: m[2]!,
    };
    final used = {
      for (final file in ['PlateWidget', 'DayView'])
        for (final m in RegExp(
          r'"(description|start|today|logFood|kcal\w+|protein|carbs|fat)"',
        ).allMatches(read('ios/PlateWidget/$file.swift')))
          m[1]!,
    };
    final langs = plist('ios/Runner/Info.plist', 'CFBundleLocalizations');
    expect(langs, hasLength(11));
    final project = read('ios/Runner.xcodeproj/project.pbxproj');
    for (final lang in langs) {
      final texts = strings(lang);
      expect(texts.keys.toSet(), used, reason: lang);
      expect(texts.values, everyElement(isNotEmpty), reason: lang);
      expect(
        project,
        contains(RegExp('path = "?$lang\\.lproj/Localizable\\.strings')),
      );
      // The words of the app itself.
      final arb =
          jsonDecode(read('lib/l10n/app_${lang.replaceAll('-', '_')}.arb'))
              as Map<String, dynamic>;
      String app(String key) =>
          (arb[key] as String).replaceAll('{n}', '%@ kcal');
      expect(texts, {
        'description': texts['description'],
        'start': texts['start'],
        'today': app('today'),
        'logFood': app('logFood'),
        'kcalLeft': app('kcalLeft'),
        'kcalOver': app('kcalOver'),
        'protein': app('macroProtein'),
        'carbs': app('macroCarbs'),
        'fat': app('macroFat'),
      }, reason: lang);
    }
  });

  test('app and widget share a keychain group, after the app\'s own', () {
    const key = 'keychain-access-groups';
    const own = 'AZ999RDQ84.com.zibaentertainment.simplePlate';
    // The first one is where everything the app stored before still is.
    expect(plist('ios/Runner/Runner.entitlements', key), [own, '$own.shared']);
    expect(plist('ios/PlateWidget/PlateWidget.entitlements', key), [
      '$own.shared',
    ]);
    expect(read('ios/PlateWidget/WidgetDay.swift'), contains('"$own.shared"'));
  });

  test('the widget has the version of the app', () {
    const path = 'ios/PlateWidget/Info.plist';
    expect(plist(path, 'CFBundleShortVersionString'), [
      r'$(FLUTTER_BUILD_NAME)',
    ]);
    expect(plist(path, 'CFBundleVersion'), [r'$(FLUTTER_BUILD_NUMBER)']);
  });

  test('the link of the plus button opens this app', () {
    final link = Uri.parse(
      RegExp(
        r'URL\(string: "(.*?)"\)',
      ).firstMatch(read('ios/PlateWidget/DayView.swift'))![1]!,
    );
    expect(link.host, 'log');
    expect(plist('ios/Runner/Info.plist', 'CFBundleURLSchemes'), [link.scheme]);
    expect(
      read('ios/Runner/WidgetBridge.swift'),
      contains('scheme == "${link.scheme}"'),
    );
  });

  test('Flutter does not open the link as a screen of its own', () {
    // It would put a second Today on top instead of the log screen.
    expect(
      read('ios/Runner/Info.plist'),
      matches(RegExp(r'<key>FlutterDeepLinkingEnabled</key>\s*<false/>')),
    );
  });
}
