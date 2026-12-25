// The raw pictures for the Mac App Store page, in every language of the
// listing:
//   flutter test --dart-define=STORE_SHOTS=true test/mac/mac_store_shots_test.dart
// writes build/store_shots/mac/<language>_<screen>.png (the window at 2x);
// store_assets/v2/make_mac_shots.py puts them in their frames. LOCALES and
// MAC_SCREENS limit the run.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/screens/mac/food_search_panel.dart';
import 'package:simple_plate/screens/mac/mac_desk.dart';
import 'package:simple_plate/services/food_search_service.dart';
import 'package:simple_plate/services/subscription_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/widgets/weight_trend_card.dart';

import '../helpers/ui_harness.dart';
import '../store_shots_test.dart' show foodItem, kWrite, storeSeed;
import 'mac_harness.dart';

const String _locales = String.fromEnvironment('LOCALES');
const String _screens = String.fromEnvironment('MAC_SCREENS');

/// What is typed in the search field, and the products it finds: yoghurt 0%,
/// with honey and walnuts, natural 3.5% and strawberry.
const _yoghurts = <String, (String, List<String>)>{
  'en': (
    'yogh',
    [
      'Greek yoghurt 0%',
      'Yoghurt with honey and walnuts',
      'Natural yoghurt 3.5%',
      'Strawberry yoghurt',
    ],
  ),
  'nl': (
    'yogh',
    [
      'Griekse yoghurt 0%',
      'Yoghurt met honing en walnoten',
      'Volle yoghurt 3,5%',
      'Aardbeienyoghurt',
    ],
  ),
  'de': (
    'jogh',
    [
      'Griechischer Joghurt 0 %',
      'Joghurt mit Honig und Walnüssen',
      'Naturjoghurt 3,5 %',
      'Erdbeerjoghurt',
    ],
  ),
  'fr': (
    'yao',
    [
      'Yaourt grec 0 %',
      'Yaourt au miel et aux noix',
      'Yaourt nature 3,5 %',
      'Yaourt à la fraise',
    ],
  ),
  'es': (
    'yog',
    [
      'Yogur griego 0 %',
      'Yogur con miel y nueces',
      'Yogur natural 3,5 %',
      'Yogur de fresa',
    ],
  ),
  'it': (
    'yog',
    [
      'Yogurt greco 0%',
      'Yogurt con miele e noci',
      'Yogurt bianco 3,5%',
      'Yogurt alla fragola',
    ],
  ),
  'pt': (
    'iog',
    [
      'Iogurte grego 0%',
      'Iogurte com mel e nozes',
      'Iogurte natural 3,5%',
      'Iogurte de morango',
    ],
  ),
  'tr': (
    'yoğ',
    [
      'Yunan yoğurdu %0',
      'Ballı ve cevizli yoğurt',
      'Sade yoğurt %3,5',
      'Çilekli yoğurt',
    ],
  ),
  'pl': (
    'jog',
    [
      'Jogurt grecki 0%',
      'Jogurt z miodem i orzechami',
      'Jogurt naturalny 3,5%',
      'Jogurt truskawkowy',
    ],
  ),
  'ja': (
    'ヨーグ',
    [
      'ギリシャヨーグルト 0%',
      'はちみつとくるみのヨーグルト',
      'プレーンヨーグルト 3.5%',
      'いちごヨーグルト',
    ],
  ),
  'zh-Hant': (
    '優格',
    ['希臘優格 0%', '蜂蜜核桃優格', '原味優格 3.5%', '草莓優格'],
  ),
};

/// Fibre, sugar, saturated fat and salt per 100 g, so that the nutrients of
/// the day have something to show.
const _facts = <String, List<double>>{
  'yoghurt': [0, 4, 3.3, 0.1],
  'blueberries': [2.4, 10, 0, 0],
  'granola': [7, 18, 3.1, 0.2],
  'chicken': [0, 0, 1, 0.2],
  'rice': [1.8, 0.4, 0.2, 0.01],
  'avocado': [6.7, 0.7, 2.1, 0.02],
  'almonds': [12.5, 4.4, 3.8, 0],
  'banana': [2.6, 12, 0.1, 0],
  'salmon': [1.6, 1.4, 1.9, 0.3],
  'porridge': [2.2, 2.1, 0.5, 0.05],
  'pasta': [1.9, 3.2, 0.4, 0.5],
  'cappuccino': [0, 3.4, 1, 0.1],
};

class _Yoghurts extends FakeFoods {
  _Yoghurts(this.names);

  final List<String> names;

  static const _values = [
    (54.0, 10.3, 3.0, 0.0, 170.0),
    (138.0, 4.1, 14.0, 7.2, 125.0),
    (66.0, 4.0, 5.1, 3.5, 150.0),
    (92.0, 3.4, 13.2, 2.6, 125.0),
  ];

  @override
  Stream<FoodSearchResult> search(String query, {Locale? locale}) async* {
    yield FoodSearchResult([
      for (final (i, v) in _values.indexed)
        FoodItem(
          id: 'store-$i',
          name: names[i],
          brand: '',
          caloriesPer100: v.$1,
          proteinPer100: v.$2,
          carbsPer100: v.$3,
          fatPer100: v.$4,
          servingSizeGrams: v.$5,
        ),
    ]);
  }
}

/// The iPhone's sample diary without a brand, with nutrients and a plan for
/// the weight.
Map<String, Object> _diary(String loc, {bool dinner = false, int water = 5}) {
  final prefs = storeSeed(loc, dinner: dinner, water: water);
  Object? plain(Object? value) => switch (value) {
    Map() => {
      for (final MapEntry(:key, :value) in value.entries)
        key: key == 'brand' || key == 'foodBrand' ? '' : plain(value),
    },
    List() => [for (final v in value) plain(v)],
    _ => value,
  };
  final now = DateTime.now();
  return {
    for (final MapEntry(:key, :value) in prefs.entries)
      key: value is List<String>
          ? [
              for (final line in value)
                jsonEncode(switch (plain(jsonDecode(line))) {
                  final Map m when _facts[m['foodItemId']] != null => {
                    ...m,
                    'facts': {
                      for (final (i, name) in const [
                        'fiber',
                        'sugar',
                        'saturatedFat',
                        'salt',
                      ].indexed)
                        name: _facts[m['foodItemId']]![i],
                    },
                  },
                  final other => other,
                }),
            ]
          : value,
    'sp.userProfile.v1': jsonEncode({
      'age': 34,
      'sex': 0,
      'heightCm': 178,
      'weightKg': 78.4,
      'activityLevel': 2,
      'weightGoal': 0,
    }),
    'sp.weightPlan.v1': jsonEncode({
      'targetKg': 75,
      'startKg': 80.6,
      'startedAt': now.subtract(const Duration(days: 30)).toIso8601String(),
      'weeklyKg': 0.4,
    }),
  };
}

/// Chinese has its own shapes for signs it shares with Japanese.
Future<void> _loadChinese() async {
  final bytes = await File(
    '/System/Library/Fonts/STHeiti Medium.ttc',
  ).readAsBytes();
  await (FontLoader(
    'Heiti',
  )..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
}

Future<void> _snap(WidgetTester tester, String loc, String name) async {
  expect(tester.takeException(), isNull);
  expectMacWords(tester);
  if (!kWrite) return;
  final boundary =
      tester.renderObject(find.byKey(shotKey)) as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..drawImage(image, Offset.zero, Paint());
    for (final (i, color) in const [
      Color(0xFFFF5F57),
      Color(0xFFFEBC2E),
      Color(0xFF28C840),
    ].indexed) {
      canvas.drawCircle(Offset(40.0 + 40 * i, 38), 12, Paint()..color = color);
    }
    final framed = await recorder.endRecording().toImage(
      image.width,
      image.height,
    );
    final data = await framed.toByteData(format: ui.ImageByteFormat.png);
    final out = File('build/store_shots/mac/${loc}_$name.png');
    await out.parent.create(recursive: true);
    await out.writeAsBytes(data!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() async {
    // Premium is saved, and [open] switches it on before the diary is set up.
    SharedPreferences.setMockInitialValues({});
    await loadMacFonts();
    await _loadChinese();
  });
  tearDown(() => SubscriptionService.instance.debugSetPremium(false));

  final search = find.byKey(const Key('mac_search'));
  final fallback = <String>[];
  final tags = _locales.isEmpty ? _yoghurts.keys : _locales.split(',');

  for (final loc in tags) {
    Future<MacWindow> open(
      WidgetTester tester, {
      bool dark = false,
      bool dinner = false,
      int water = 5,
      bool premium = false,
    }) async {
      if (fallback.isEmpty) fallback.addAll(PtText.debugFontFallback!);
      PtText.debugFontFallback = [
        if (loc == 'zh-Hant') 'Heiti',
        ...fallback,
      ];
      SubscriptionService.instance.debugSetPremium(premium);
      final window = await pumpMac(
        tester,
        dark: dark,
        lang: loc == 'zh-Hant' ? 'zh_Hant' : loc,
        prefs: _diary(loc, dinner: dinner, water: water),
        foods: _Yoghurts(_yoghurts[loc]!.$2),
      );
      await tester.runAsync(() async {
        for (final image in tester.widgetList<Image>(find.byType(Image))) {
          await precacheImage(image.image, tester.element(search));
        }
      });
      // Dinner is still to come, whatever the clock says.
      tester.element(search).read<MacDesk>().finder.meal = MealType.dinner;
      await settle(tester);
      return window;
    }

    void screen(String name, Future<void> Function(WidgetTester) body) {
      if (_screens.isNotEmpty && !_screens.split(',').contains(name)) return;
      testWidgets('$loc $name', (tester) async {
        await body(tester);
        await _snap(tester, loc, name);
        await settle(tester, frames: 40);
      }, variant: onMac);
    }

    screen('01_today', open);

    screen('02_log', (tester) async {
      await open(tester);
      await tester.enterText(search, _yoghurts[loc]!.$1);
      await settle(tester);
    });

    screen('04_detail', (tester) async {
      await open(tester, premium: true);
      final finder = tester.element(search).read<MacDesk>().finder;
      finder.meal = MealType.breakfast;
      await tester.enterText(search, _yoghurts[loc]!.$1);
      await settle(tester);
      await press(tester, LogicalKeyboardKey.enter);
    });

    screen('05_recipes', (tester) async {
      final window = await open(tester);
      final context = tester.element(search);
      openRecipe(
        context,
        context.read<MacDesk>().finder,
        window.store.recipes.first,
      );
      await settle(tester, frames: 24);
    });

    screen('06_celebrate', (tester) async {
      final store = (await open(tester, water: 8)).store;
      await tester.runAsync(() async {
        await store.logFood(foodItem(loc, 'salmon'), 300, MealType.dinner);
        await store.logFood(foodItem(loc, 'rice'), 150, MealType.dinner);
      });
      await tester.pump();
      for (var i = 0; i < 7; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    });

    screen('07_history', (tester) async {
      await open(tester, premium: true);
      await press(tester, LogicalKeyboardKey.digit2, command: true);
      await settle(tester, frames: 24);
      // The caption is about the weight graph: scroll until it is in view.
      await Scrollable.ensureVisible(
        tester.element(find.byType(WeightTrendCard)),
        alignment: 1,
      );
      await settle(tester, frames: 24);
    });

    screen('09_goals', (tester) async {
      await open(tester, premium: true);
      await press(tester, LogicalKeyboardKey.digit3, command: true);
      await settle(tester, frames: 24);
    });

    screen('08_dark', (tester) => open(tester, dark: true, premium: true));
  }
}
