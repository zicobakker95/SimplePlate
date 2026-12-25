// Restoring a backup, from choosing the file to the screens behind it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/meal_reminders.dart';
import 'package:simple_plate/models/nutrition_goals.dart';
import 'package:simple_plate/screens/goals/goals_screen.dart';
import 'package:simple_plate/screens/home/home_shell.dart';
import 'package:simple_plate/screens/onboarding/onboarding_screen.dart';
import 'package:simple_plate/services/backup.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/services/subscription_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/ui/theme/appearance.dart';
import 'package:simple_plate/widgets/restore_sheet.dart';
import 'package:timezone/data/latest_all.dart' as tz;

import '../helpers/ui_harness.dart';

final _l10n = lookupAppLocalizations(testLocale ?? const Locale('en'));
final _confirm = find.byKey(const Key('restore_confirm'));

/// The backup of a well-used phone. 1750 kcal, dark, 11 glasses, a reminder
/// at 18:45.
Future<String> _fullBackup() async {
  SharedPreferences.setMockInitialValues(seededPrefs());
  final store = FoodStore(await StorageService.init());
  await store.saveGoals(
    const NutritionGoals(
      dailyCalories: 1750,
      proteinGrams: 130,
      carbsGrams: 170,
      fatGrams: 61,
    ),
  );
  await store.setWaterSettings(enabled: true, goal: 11);
  await store.setReminder(enabled: true, hour: 18, minute: 45);
  await store.setMealReminders(
    MealReminders().change(MealType.lunch, enabled: true),
  );
  await (await StorageService.init()).setThemeMode('dark');
  return store.backup().encode();
}

/// The same data as the export of version 2.3 gave.
String _olderExport(String full) {
  final all = jsonDecode(full) as Map<String, dynamic>;
  return jsonEncode({
    for (final key in ['exported_at', 'food_entries', 'weight_log'])
      key: all[key],
    'activities': all['activities'],
  });
}

Future<(FoodStore, AppearanceController)> _pump(
  WidgetTester t,
  Widget home, {
  Map<String, Object> prefs = const {},
  Brightness brightness = Brightness.light,
  double textScale = 1,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final storage = (await t.runAsync(StorageService.init))!;
  final store = FoodStore(storage);
  final appearance = AppearanceController(storage);
  await t.pumpWidget(
    RepaintBoundary(
      key: shotKey,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: store),
          ChangeNotifierProvider.value(value: appearance),
          ChangeNotifierProvider.value(value: SubscriptionService.instance),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildPlateTheme(brightness),
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: home,
        ),
      ),
    ),
  );
  await settle(t);
  return (store, appearance);
}

/// A screen with one button that restores; the result goes to [onDone].
Widget _opener([void Function(Backup?)? onDone]) => Scaffold(
  body: Builder(
    builder: (context) => TextButton(
      onPressed: () async {
        final restored = await restoreBackup(context);
        onDone?.call(restored);
      },
      child: const Text('go'),
    ),
  ),
);

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await settle(t, frames: 4);
  await t.tap(f);
  await settle(t, frames: 25);
}

void main() {
  late String full;
  late List<String> notified;
  late bool allowed;

  setUpAll(() async {
    await loadUiFonts();
    tz.initializeTimeZones();
    full = await _fullBackup();
  });

  setUp(() {
    mockPlugins();
    notified = [];
    allowed = true;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async {
            notified.add(call.method);
            return call.method == 'requestNotificationsPermission'
                ? allowed
                : null;
          },
        );
    debugPickBackup = () async => full;
  });
  tearDown(() => debugPickBackup = null);

  testWidgets('shows what is new, and adds it after a tap', (t) async {
    await usePhoneSurface(t);
    Backup? restored;
    final (store, appearance) = await _pump(t, _opener((b) => restored = b));
    await _tap(t, find.text('go'));

    expect(find.text(_l10n.restoreTitle), findsOneWidget);
    expect(find.text(_l10n.restoreDiary), findsOneWidget);
    final entries = Backup.decode(full).entries.length;
    expect(find.text('+$entries'), findsOneWidget);
    expect(store.allEntries, isEmpty, reason: 'nothing happens before the tap');

    await _tap(t, _confirm);
    expect(find.text(_l10n.restoreDone), findsOneWidget);
    expect(store.allEntries, hasLength(entries));
    expect(store.goals.dailyCalories, 1750);
    expect(store.recipes, hasLength(1));
    expect(appearance.value, ThemeMode.dark);
    expect(notified, contains('requestNotificationsPermission'));
    expect(restored!.settings, isNotNull);
    await settle(t, frames: 40);
  });

  testWidgets('leaves the settings alone when asked to', (t) async {
    await usePhoneSurface(t);
    Backup? restored;
    final (store, appearance) = await _pump(t, _opener((b) => restored = b));
    final goal = store.goals.dailyCalories;
    await _tap(t, find.text('go'));
    await _tap(t, find.byType(Switch));
    await _tap(t, _confirm);

    expect(store.allEntries, isNotEmpty);
    expect(store.goals.dailyCalories, goal);
    expect(store.reminderEnabled, isFalse);
    expect(appearance.value, ThemeMode.system);
    expect(notified, isEmpty, reason: 'no question about notifications');
    expect(restored!.settings, isNull);
    await settle(t, frames: 40);
  });

  testWidgets('a second time there is nothing to add', (t) async {
    await usePhoneSurface(t);
    final (store, _) = await _pump(t, _opener());
    await _tap(t, find.text('go'));
    await _tap(t, _confirm);
    final before = store.allEntries.length;

    await _tap(t, find.text('go'));
    expect(find.text(_l10n.restoreAllHere), findsOneWidget);
    expect(find.textContaining('+'), findsNothing);
    await _tap(t, find.byType(Switch));
    expect(t.widget<PtButton>(_confirm).onPressed, isNull);
    await _tap(t, find.text(_l10n.cancel));
    expect(store.allEntries, hasLength(before));
  });

  testWidgets('cancelled, or no file chosen, changes nothing', (t) async {
    await usePhoneSurface(t);
    final results = <Backup?>[];
    final (store, _) = await _pump(t, _opener(results.add));
    await _tap(t, find.text('go'));
    await _tap(t, find.text(_l10n.cancel));

    debugPickBackup = () async => null;
    await _tap(t, find.text('go'));
    expect(find.text(_l10n.restoreTitle), findsNothing);
    expect(results, [null, null]);
    expect(store.allEntries, isEmpty);
  });

  testWidgets('says why a file cannot be used', (t) async {
    await usePhoneSurface(t);
    final (store, _) = await _pump(t, _opener());
    for (final (pick, message) in [
      (() async => 'a shopping list', _l10n.restoreNotABackup),
      (() async => '{"format": 9, "food_entries": []}', _l10n.restoreTooNew),
      // A photo renamed to .json, or a cloud file that cannot be fetched.
      (
        () async => throw const FormatException('not UTF-8'),
        _l10n.restoreNotABackup,
      ),
    ]) {
      debugPickBackup = pick;
      await _tap(t, find.text('go'));
      expect(find.text(message), findsOneWidget);
      await settle(t, frames: 70);
    }
    expect(store.allEntries, isEmpty);
  });

  testWidgets('without permission the reminder stays off', (t) async {
    await usePhoneSurface(t);
    allowed = false;
    final (store, _) = await _pump(t, _opener());
    await _tap(t, find.text('go'));
    await _tap(t, _confirm);
    expect(store.reminderEnabled, isFalse);
    expect(store.reminderHour, 18, reason: 'the time is worth keeping');
    expect(store.mealReminders!.on, isEmpty);
    expect(notified, isNot(contains('zonedSchedule')));
    await settle(t, frames: 40);
  });

  testWidgets('the settings screen shows the restored values', (t) async {
    await usePhoneSurface(t);
    allowed = false;
    final (store, _) = await _pump(
      t,
      const GoalsScreen(),
      prefs: {'sp.onboarding.v1': true},
    );
    final restore = find.byKey(const Key('settings_restore'));
    await t.scrollUntilVisible(
      restore,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(t);
    await shot(t, 'backup_settings');
    await _tap(t, restore);
    await _tap(t, _confirm);

    // The reminder came along, but this phone does not allow it.
    expect(find.text(_l10n.reminderPermissionDenied), findsOneWidget);
    expect(store.waterGoal, 11);
    await t.scrollUntilVisible(
      find.widgetWithText(TextField, '11', skipOffstage: false),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await t.scrollUntilVisible(
      find.widgetWithText(TextField, '1750', skipOffstage: false),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(t, frames: 60);
  });

  testWidgets('Android can keep the backup on the phone', (t) async {
    await usePhoneSurface(t);
    final temp = Directory.systemTemp.createTempSync('plate_backup_');
    addTearDown(() => temp.deleteSync(recursive: true));
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => temp.path,
    );
    const channel = MethodChannel('platesimple/backup');
    final files = <String>[];
    var saves = <Future<bool> Function()>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (c) {
      files.add(c.arguments as String);
      return saves.removeAt(0)();
    });
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    final (store, _) = await _pump(
      t,
      const GoalsScreen(),
      prefs: seededPrefs(),
    );
    final row = find.byKey(const Key('settings_backup'));
    await t.scrollUntilVisible(
      row,
      300,
      scrollable: find.byType(Scrollable).first,
    );

    Future<void> save(Future<bool> Function() answer) async {
      saves = [answer];
      await _tap(t, row);
      await shot(t, 'backup_where');
      await t.tap(find.byKey(const Key('backup_save_here')));
      for (var i = 0; saves.isNotEmpty && i < 100; i++) {
        await t.runAsync(() => Future<void>.delayed(Pt.fast));
        await t.pump();
      }
      await settle(t, frames: 25);
    }

    // The window was closed without saving: nothing to say.
    await save(() async => false);
    expect(find.text(_l10n.backupSaved), findsNothing);
    expect(find.text(_l10n.backupNotSaved), findsNothing);

    await save(() async => true);
    expect(find.text(_l10n.backupSaved), findsOneWidget);
    expect(files.last, endsWith('.json'));
    expect(
      Backup.decode(File(files.last).readAsStringSync()).entries,
      hasLength(store.allEntries.length),
    );
    await settle(t, frames: 60);

    await save(() async => throw PlatformException(code: 'not_saved'));
    expect(find.text(_l10n.backupNotSaved), findsOneWidget);
    await settle(t, frames: 60);
  });

  group('a new phone', () {
    testWidgets('is ready after restoring the goals', (t) async {
      await usePhoneSurface(t);
      final (store, _) = await _pump(t, const OnboardingScreen());
      await shot(t, 'backup_welcome');
      await _tap(t, find.byKey(const Key('onboarding_restore')));
      await _tap(t, _confirm);
      expect(find.byType(HomeShell), findsOneWidget);
      expect(store.goals.dailyCalories, 1750);
      expect(store.onboardingDone, isTrue);
      await settle(t, frames: 40);
    });

    testWidgets('still asks for goals the backup does not have', (t) async {
      await usePhoneSurface(t);
      debugPickBackup = () async => _olderExport(full);
      final (store, _) = await _pump(t, const OnboardingScreen());
      await _tap(t, find.byKey(const Key('onboarding_restore')));
      expect(find.byType(Switch), findsNothing);
      await _tap(t, _confirm);
      expect(store.allEntries, isNotEmpty);
      expect(find.byType(HomeShell), findsNothing);
      expect(find.text(_l10n.continueLabel), findsOneWidget);
      await settle(t, frames: 40);
    });

    testWidgets('stays at the start after a cancel', (t) async {
      await usePhoneSurface(t);
      final (store, _) = await _pump(t, const OnboardingScreen());
      await _tap(t, find.byKey(const Key('onboarding_restore')));
      await _tap(t, find.text(_l10n.cancel));
      expect(find.text(_l10n.getStarted), findsOneWidget);
      expect(store.onboardingDone, isFalse);
    });
  });

  group('fits', () {
    for (final (name, size, scale, brightness) in [
      ('phone', const Size(390, 844), 1.0, Brightness.light),
      ('dark', const Size(390, 844), 1.0, Brightness.dark),
      ('narrow', const Size(320, 568), 1.0, Brightness.light),
      ('large_text', const Size(360, 740), 2.0, Brightness.light),
    ]) {
      testWidgets(name, (t) async {
        t.view.physicalSize = size * 3;
        t.view.devicePixelRatio = 3;
        addTearDown(t.view.reset);
        final file = jsonDecode(full) as Map<String, dynamic>;
        (file['weight_log'] as List).add('broken');
        debugPickBackup = () async => jsonEncode(file);

        // The phone has part of it already.
        await _pump(
          t,
          _opener(),
          prefs: {'sp.recipes.v1': seededPrefs()['sp.recipes.v1']!},
          brightness: brightness,
          textScale: scale,
        );
        await _tap(t, find.text('go'));
        expect(find.text(_l10n.restoreTitle), findsOneWidget);
        expect(t.takeException(), isNull);
        await shot(t, 'backup_sheet_$name');
        await t.ensureVisible(_confirm);
        await settle(t);
        await shot(t, 'backup_sheet_${name}_end');
        expect(_confirm.hitTestable(), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('$name, the welcome page', (t) async {
        t.view.physicalSize = size * 3;
        t.view.devicePixelRatio = 3;
        addTearDown(t.view.reset);
        await _pump(
          t,
          const OnboardingScreen(),
          brightness: brightness,
          textScale: scale,
        );
        expect(t.takeException(), isNull);
        await shot(t, 'backup_welcome_$name');
        await t.ensureVisible(find.byKey(const Key('onboarding_restore')));
        await settle(t);
        expect(t.takeException(), isNull);
      });
    }
  });
}
