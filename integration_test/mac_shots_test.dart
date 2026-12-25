// The real Mac app with a believable diary: does everything work that only
// the Mac itself can prove, and what does every section look like?
//
//   flutter test integration_test/mac_shots_test.dart -d macos
//
// The diary lives in memory and the store is never asked, so nothing touches
// the user's own data and no password prompt appears. The pictures end up in
// the app's container; the test prints where.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart' show ProductDetails;
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/l10n/app_localizations_en.dart';
import 'package:simple_plate/main.dart';
import 'package:simple_plate/models/fast.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/platform_caps.dart';
import 'package:simple_plate/screens/goals/tdee_calculator_sheet.dart';
import 'package:simple_plate/screens/mac/food_search_panel.dart';
import 'package:simple_plate/screens/mac/mac_desk.dart';
import 'package:simple_plate/screens/mac/mac_files.dart';
import 'package:simple_plate/screens/premium/premium_screen.dart';
import 'package:simple_plate/services/food_search_service.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/notification_service.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/services/subscription_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/utils/reminder_plan.dart';
import 'package:simple_plate/widgets/edit_entry_sheet.dart';
import 'package:simple_plate/widgets/fasting_sheet.dart';
import 'package:simple_plate/widgets/restore_sheet.dart';
import 'package:simple_plate/widgets/share_card.dart';
import 'package:simple_plate/widgets/weight_plan_sheet.dart';

import '../test/mac/mac_diary.dart';

final _picture = GlobalKey();
final _search = find.byKey(const Key('mac_search'));
final _shots = Directory('${Directory.systemTemp.path}/mac_shots');

/// Lets the real clock run for a moment.
Future<void> settle(WidgetTester tester, {int ms = 700}) async {
  for (var i = 0; i < ms; i += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> press(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool command = false,
}) async {
  // Whoever uses the Mac meanwhile takes the keys away with their own window.
  if (tester.binding.lifecycleState != AppLifecycleState.resumed) {
    debugPrint('MAC SHOTS ${tester.binding.lifecycleState} before $key');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester, ms: 100);
  }
  if (command) await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
  await tester.sendKeyEvent(key);
  if (command) await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  await settle(tester);
}

/// Opens the app in a window of [size].
Future<void> open(
  WidgetTester tester, {
  required Size size,
  bool dark = false,
  String lang = 'en',
  Map<String, Object>? prefs,
}) async {
  await tester.pumpWidget(const SizedBox());
  tester.view
    ..physicalSize = size * 2
    ..devicePixelRatio = 2;
  tester.platformDispatcher.localesTestValue = [Locale(lang)];
  SharedPreferences.setMockInitialValues({
    ...prefs ?? diaryPrefs(),
    'sp.themeMode.v1': dark ? 'dark' : 'light',
  });
  final storage = await StorageService.init();
  await tester.pumpWidget(
    RepaintBoundary(
      key: _picture,
      child: SimplePlateApp(storage: storage),
    ),
  );
  await settle(tester, ms: 2000);
}

/// What the window shows now, with the window buttons drawn in.
Future<void> shot(String name) async {
  final boundary =
      _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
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
  await _shots.create(recursive: true);
  await File(
    '${_shots.path}/$name.png',
  ).writeAsBytes(data!.buffer.asUint8List());
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    if (_shots.existsSync()) _shots.deleteSync(recursive: true);
    debugPrint('MAC SHOTS ${_shots.path}');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.britannio.in_app_review'),
          (_) async => false,
        );
  });

  tearDown(() => SubscriptionService.instance.debugReset());

  testWidgets('the Mac underneath', (tester) async {
    expect(PlatformCaps.isMac, isTrue);
    await open(tester, size: const Size(1180, 780));
    final context = tester.element(_search);

    // Reminders reach the Mac's own notification centre, and leave it again.
    final notifications = NotificationService.instance;
    await notifications.init();
    final breakfast = PlannedReminder(
      MealType.breakfast,
      DateTime.now().add(const Duration(days: 1)),
    );
    Future<Iterable<int>> waiting() async => [
      for (final request
          in await FlutterLocalNotificationsPlugin()
              .pendingNotificationRequests())
        request.id,
    ];
    await notifications.plan(AppLocalizationsEn(), meals: [breakfast]);
    expect(await waiting(), contains(breakfast.id));
    await notifications.plan(AppLocalizationsEn());
    expect(await waiting(), isEmpty);

    // A product comes from Open Food Facts and stays in the cache.
    const nutella = '3017620422003';
    try {
      final product = await FoodSearchService.instance
          .lookupBarcode(nutella)
          .timeout(const Duration(seconds: 20));
      debugPrint('MAC OPEN FOOD FACTS ${product?.name}');
      expect(
        (await FoodSearchService.instance.cache.getBarcode(nutella))?.name,
        product?.name,
      );
    } on Exception catch (e) {
      debugPrint('MAC OPEN FOOD FACTS not reached: $e');
    }

    // Files are written and read in the sandbox.
    final folder = await Directory.systemTemp.createTemp('plate');
    addTearDown(() => folder.delete(recursive: true));
    debugSavePanel = (name) async => '${folder.path}/$name';
    debugFolderPanel = () async => folder.path;
    addTearDown(() => debugSavePanel = debugFolderPanel = null);
    if (!context.mounted) fail('the window closed');
    await saveBackupFile(context);
    if (!context.mounted) fail('the window closed');
    await saveCsvFiles(context);
    final files = folder.listSync(recursive: true).whereType<File>().toList();
    debugPrint('MAC FILES ${[for (final f in files) f.path.split('/').last]}');
    expect(files, hasLength(4));
    await settle(tester, ms: 4500);
  });

  const slow = Timeout(Duration(minutes: 4));
  for (final (name, size, lang, dark, withDialogs) in const [
    ('1180', Size(1180, 780), 'en', false, true),
    ('1180_dark', Size(1180, 780), 'en', true, false),
    ('1440', Size(1440, 900), 'en', false, true),
    ('1440_dark', Size(1440, 900), 'en', true, true),
    ('760', Size(760, 600), 'en', false, true),
    ('1920', Size(1920, 1080), 'en', false, false),
    ('1180_de', Size(1180, 780), 'de', false, true),
    ('1180_ja', Size(1180, 780), 'ja', false, false),
  ]) {
    testWidgets('pictures at $name', (tester) async {
      await open(tester, size: size, lang: lang, dark: dark);
      final service = SubscriptionService.instance;
      service
        ..debugSetPremium(false)
        ..debugSetProducts(
          [
            for (final (id, price) in [
              (SubscriptionService.kMonthlyId, 3.99),
              (SubscriptionService.kYearlyId, 24.99),
            ])
              ProductDetails(
                id: id,
                title: '',
                description: '',
                price: '€$price',
                rawPrice: price,
                currencyCode: 'EUR',
              ),
          ],
          macTrials: {SubscriptionService.kYearlyId: 7},
        );
      await settle(tester);
      await shot('${name}_01_today');

      // Type, choose and weigh, without the mouse.
      await press(tester, LogicalKeyboardKey.keyF, command: true);
      await tester.enterText(_search, 'yogh');
      await settle(tester, ms: 4000);
      await shot('${name}_02_search');
      await press(tester, LogicalKeyboardKey.enter);
      await shot('${name}_03_amount');
      await press(tester, LogicalKeyboardKey.enter);
      await shot('${name}_04_added');
      await press(tester, LogicalKeyboardKey.escape);
      await press(tester, LogicalKeyboardKey.escape);
      await press(tester, LogicalKeyboardKey.bracketLeft, command: true);
      await shot('${name}_05_yesterday');
      await press(tester, LogicalKeyboardKey.keyT, command: true);

      final context = tester.element(_search);
      final store = context.read<FoodStore>();
      final finder = context.read<MacDesk>().finder;
      debugPickBackup = () async => store.backup().encode();
      final dialogs = <String, void Function()>{
        '10_premium': () => PremiumScreen.show(context),
        '11_entry': () => showEditEntrySheet(context, store.todayEntries.first),
        '12_recipe': () => openRecipe(context, finder, store.recipes.first),
        '13_food': () => createFood(context, finder),
        '14_quick_add': () => quickAdd(context, finder),
        '15_share': () => ShareCard.show(
          context,
          date: DateTime.now(),
          calories: 1480,
          goalCalories: 2050,
          protein: 92,
          carbs: 158,
          fat: 49,
          streak: 24,
        ),
        '16_weight_plan': () => editWeightPlan(context, startOver: true),
        '17_calculator': () => TdeeCalculatorSheet.show(context),
        '18_restore': () => restoreBackup(context),
        '19_fasting': () {
          store
            ..setFasting(const FastingSettings(enabled: true))
            ..startFast(DateTime.now().subtract(const Duration(hours: 13)));
          showFastingSheet(context);
        },
      };
      for (final MapEntry(key: dialog, value: show)
          in withDialogs ? dialogs.entries : const <Never>[]) {
        show();
        await settle(tester);
        await shot('${name}_$dialog');
        await press(tester, LogicalKeyboardKey.escape);
      }

      service.debugSetPremium(true);
      await settle(tester);
      await shot('${name}_06_today_member');
      await press(tester, LogicalKeyboardKey.digit2, command: true);
      await shot('${name}_07_history');
      final report = find.byKey(const Key('report_tile'));
      await tester.ensureVisible(report);
      await tester.tap(report);
      await settle(tester, ms: 1500);
      await shot('${name}_07_report');
      await press(tester, LogicalKeyboardKey.escape);
      await press(tester, LogicalKeyboardKey.digit3, command: true);
      await settle(tester);
      await shot('${name}_08_goals');
      await press(tester, LogicalKeyboardKey.comma, command: true);
      await settle(tester);
      await shot('${name}_09_settings');
    }, timeout: slow);
  }

  testWidgets('pictures of the first start', (tester) async {
    for (final (name, size) in const [
      ('1180', Size(1180, 780)),
      ('1440', Size(1440, 900)),
    ]) {
      await open(tester, size: size, prefs: {});
      await settle(tester, ms: 1500);
      await shot('${name}_00_welcome');
      await press(tester, LogicalKeyboardKey.enter);
      await settle(tester, ms: 1500);
      await shot('${name}_00_welcome_goals');
    }
  }, timeout: slow);

  // The Mac's own share menu opens; the app ends while it is there.
  testWidgets('sharing', (tester) async {
    await open(tester, size: const Size(1180, 780));
    final context = tester.element(_search);
    unawaited(
      ShareCard.show(
        context,
        date: DateTime.now(),
        calories: 1480,
        goalCalories: 2050,
        protein: 92,
        carbs: 158,
        fat: 49,
        streak: 24,
      ),
    );
    await settle(tester);
    final l10n = AppLocalizations.of(context);
    await tester.tap(find.widgetWithText(PtButton, l10n.share));
    await settle(tester, ms: 1500);
    expect(find.byType(SnackBar), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
