import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/models/nutrient_facts.dart';
import 'package:simple_plate/screens/mac/mac_shell.dart';
import 'package:simple_plate/services/food_search_service.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/ui/theme/appearance.dart';

import '../helpers/ui_harness.dart';

/// The Mac window: its smallest, the one it opens with, and larger ones.
const macSizes = [
  Size(760, 600),
  Size(1180, 780),
  Size(1440, 900),
  Size(1920, 1080),
];

/// Runs a test as the Mac app.
final onMac = TargetPlatformVariant.only(TargetPlatform.macOS);

/// The languages the window can speak.
Locale localeOf(String tag) => tag == 'zh_Hant'
    ? const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')
    : Locale(tag);

/// The fonts of the app plus the system's own for emoji, Japanese and
/// Chinese, so that the pictures look like the real window.
Future<void> loadMacFonts() async {
  await loadUiFonts();
  for (final (family, path) in const [
    ('Emoji', '/System/Library/Fonts/Apple Color Emoji.ttc'),
    ('Hiragino', '/System/Library/Fonts/ヒラギノ角ゴシック W4.ttc'),
  ]) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = await file.readAsBytes();
    await (FontLoader(
      family,
    )..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
    PtText.debugFontFallback = [...?PtText.debugFontFallback, family];
  }
}

/// Open Food Facts without a network.
class FakeFoods extends FoodSearchService {
  FakeFoods({this.offline = false});

  bool offline;
  final searches = <String>[];
  final lookUps = <String>[];

  static const products = [
    FoodItem(
      id: '5201054017432',
      name: 'Total 0% Greek yoghurt',
      brand: 'Fage',
      caloriesPer100: 54,
      proteinPer100: 10.3,
      carbsPer100: 3,
      fatPer100: 0,
      servingSizeGrams: 170,
      barcode: '5201054017432',
    ),
    FoodItem(
      id: '8715700017006',
      name: 'Greek style yoghurt with honey and walnuts',
      brand: 'Zuivelhoeve',
      caloriesPer100: 138,
      proteinPer100: 4.1,
      carbsPer100: 14,
      fatPer100: 7.2,
      servingSizeGrams: 125,
      barcode: '8715700017006',
    ),
    FoodItem(
      id: '4056489007180',
      name: 'Yoghurt nature 3.5%',
      brand: 'Milbona',
      caloriesPer100: 66,
      proteinPer100: 4,
      carbsPer100: 5.1,
      fatPer100: 3.5,
      barcode: '4056489007180',
    ),
  ];

  @override
  Stream<FoodSearchResult> search(String query, {Locale? locale}) async* {
    searches.add(query);
    if (offline) throw const SocketException('offline');
    yield FoodSearchResult([
      for (final p in products)
        if ('${p.name} ${p.brand}'.toLowerCase().contains(query.toLowerCase()))
          p,
    ]);
  }

  @override
  Future<FoodItem?> lookupBarcode(String code) async {
    lookUps.add(code);
    if (offline) throw const SocketException('offline');
    for (final p in products) {
      if (p.barcode == code) return p;
    }
    return null;
  }

  @override
  Future<NutrientFacts?> factsFor(FoodItem item) async => null;
}

class MacWindow {
  MacWindow(this.store, this.foods, this.navigator);

  final FoodStore store;
  final FakeFoods foods;
  final GlobalKey<NavigatorState> navigator;
  BuildContext get context => navigator.currentContext!;
}

/// Opens the Mac window at [size].
Future<MacWindow> pumpMac(
  WidgetTester tester, {
  Size size = const Size(1180, 780),
  bool dark = false,
  String lang = 'en',
  Map<String, Object>? prefs,
  FakeFoods? foods,
  Widget? home,
}) async {
  mockPlugins();
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('platesimple/mac'),
    (call) async => null,
  );
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs ?? seededPrefs());
  final storage = (await tester.runAsync(StorageService.init))!;
  final store = FoodStore(storage);
  final navigator = GlobalKey<NavigatorState>();
  final source = foods ?? FakeFoods();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: store),
        ChangeNotifierProvider(create: (_) => AppearanceController(storage)),
      ],
      child: RepaintBoundary(
        key: shotKey,
        child: MaterialApp(
          navigatorKey: navigator,
          debugShowCheckedModeBanner: false,
          theme: buildPlateTheme(Brightness.light),
          darkTheme: buildPlateTheme(Brightness.dark),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          locale: localeOf(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home ?? MacShell(searchService: source),
        ),
      ),
    ),
  );
  await tester.runAsync(
    () => precacheImage(
      const AssetImage('assets/icon/icon.png'),
      navigator.currentContext!,
    ),
  );
  await settle(tester);
  return MacWindow(store, source, navigator);
}

/// A key, with the command or shift key held down.
Future<void> press(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool command = false,
  bool shift = false,
}) async {
  if (command) await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(key);
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  if (command) await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  await settle(tester);
}

/// Words that belong to a phone, in every language of the app.
final _phoneWords = {
  'en': r"\btap|(?<!i)phone\b|home screen|swipe|\bscan\b|touch",
  'de':
      r'\btipp(?!en durchsucht)|handy|telefon|startbildschirm|(?<!z)wisch|scann',
  'es': r'\btoca\b|teléfono|móvil|pantalla de inicio|desliza|escane',
  'fr': r"touche[rz]\b|appuyez|téléphone|écran d.accueil|balay|glissez|scanne",
  'it': r'\btocca\b|telefono|schermata home|scorri|scansion',
  'ja': r'タップ|スマホ|携帯|ホーム画面|スワイプ|スキャンし',
  'nl': r'\btik\b|telefoon|beginscherm|veeg|\bscan\b',
  'pl': r'stuknij|dotknij|telefon|ekranie głównym|przesuń|zeskanuj',
  'pt': r'\btoque\b|telemóvel|celular|telefone|tela inicial|deslize|escanei',
  'tr': r'dokun|telefon|ana ekran|kaydır|tarayın',
  'zh': r'輕觸|點一下|手機|主畫面|滑動|掃描條碼',
}.map((lang, words) => MapEntry(lang, RegExp(words, caseSensitive: false)));

/// Nothing on the screen speaks of a phone.
void expectMacWords(WidgetTester tester) {
  final lang = Localizations.localeOf(
    tester.element(find.byType(Overlay).first),
  ).languageCode;
  final said = {
    for (final text in tester.widgetList<RichText>(find.byType(RichText)))
      text.text.toPlainText(),
    for (final tip in tester.widgetList<Tooltip>(find.byType(Tooltip)))
      ?tip.message,
  };
  expect(said.where(_phoneWords[lang]!.hasMatch), isEmpty, reason: lang);
}

/// Checks the words of the window and writes it to build/mac_shots/[name].png
/// with
/// `--dart-define=UI_SHOTS=true`, with the window buttons drawn in.
Future<void> macShot(WidgetTester tester, String name) async {
  expectMacWords(tester);
  if (!kWriteShots) return;
  final boundary =
      tester.renderObject(find.byKey(shotKey)) as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..drawImage(image, Offset.zero, Paint());
    for (final (i, color) in const [
      Color(0xFFFF5F57),
      Color(0xFFFEBC2E),
      Color(0xFF28C840),
    ].indexed) {
      canvas.drawCircle(Offset(20.0 + 20 * i, 19), 6, Paint()..color = color);
    }
    final framed = await recorder.endRecording().toImage(
      image.width,
      image.height,
    );
    final data = await framed.toByteData(format: ui.ImageByteFormat.png);
    final out = File('build/mac_shots/$name.png');
    await out.parent.create(recursive: true);
    await out.writeAsBytes(data!.buffer.asUint8List());
  });
}
