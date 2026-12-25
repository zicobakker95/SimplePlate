// The fasting timer on the screens: the card, its sheet and the setting.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/l10n.dart';
import 'package:simple_plate/models/fast.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/models/user_profile.dart';
import 'package:simple_plate/screens/home/today_screen.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/widgets/fasting_card.dart';
import 'package:simple_plate/widgets/fasting_setting.dart';
import 'package:simple_plate/widgets/fasting_sheet.dart';
import 'package:simple_plate/widgets/time_tile.dart';
import 'package:timezone/data/latest_all.dart' as tz;

import '../helpers/ui_harness.dart';

const _bread = FoodItem(
  id: 'bread',
  name: 'Bread',
  caloriesPer100: 240,
  proteinPer100: 11,
  carbsPer100: 40,
  fatPer100: 3,
);
const _on = FastingSettings(enabled: true);
const _english = Locale('en');
final _en = lookupAppLocalizations(_english);

DateTime _ago(int hours, [int minutes = 0]) =>
    DateTime.now().subtract(Duration(hours: hours, minutes: minutes));

Fast _fast(int hours, {int? until, int goal = 14}) => Fast(
  start: _ago(hours),
  end: until == null ? null : _ago(until),
  goalHours: goal,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  var allowed = true;

  setUpAll(() async {
    await loadUiFonts();
    tz.initializeTimeZones();
  });
  setUp(() {
    mockPlugins();
    allowed = true;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async =>
              call.method == 'requestNotificationsPermission' ? allowed : null,
        );
  });

  Future<FoodStore> pump(
    WidgetTester t,
    Widget home, {
    FastingSettings? settings = _on,
    List<Fast> fasts = const [],
    UserProfile? profile,
    Locale? locale = _english,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    bool emptyToday = true,
  }) async {
    final seed = seededPrefs(emptyToday: emptyToday);
    // Just after midnight a long fast has yesterday's lunch in it.
    if (emptyToday) seed.remove('sp.entries.v1');
    SharedPreferences.setMockInitialValues(seed);
    final storage = (await t.runAsync(StorageService.init))!;
    if (settings != null) await storage.saveFasting(settings);
    await storage.saveFasts(fasts);
    if (profile != null) await storage.saveUserProfile(profile);
    final store = FoodStore(storage);
    await t.pumpWidget(
      RepaintBoundary(
        key: shotKey,
        child: ChangeNotifierProvider.value(
          value: store,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildPlateTheme(brightness),
            locale: locale,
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
    return store;
  }

  Widget page(Widget child) => Scaffold(
    body: SafeArea(
      child: ListView(padding: const EdgeInsets.all(16), children: [child]),
    ),
  );
  final card = page(const FastingCard());
  final setting = page(const FastingSetting());

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await settle(t, frames: 4);
    await t.tap(f);
    await settle(t, frames: 25);
  }

  /// In the sheet or dialog, when one is open: that is the last one.
  Future<void> tapText(WidgetTester t, String text) =>
      tap(t, find.text(text).last);

  /// Fills in the time picker that is open.
  Future<void> pick(WidgetTester t, DateTime at) async {
    await t.tap(find.byIcon(Icons.keyboard_outlined));
    await settle(t);
    final hour = at.hour % 12 == 0 ? 12 : at.hour % 12;
    await t.enterText(find.byType(TextField).at(0), '$hour');
    await t.enterText(find.byType(TextField).at(1), '${at.minute}');
    await t.tap(find.text(at.hour < 12 ? 'AM' : 'PM'));
    await settle(t, frames: 4);
    await t.tap(find.text('OK'));
    await settle(t, frames: 25);
  }

  String clock(WidgetTester t, DateTime at) =>
      clockTime(t.element(find.byType(Scaffold).first), at);

  group('today', () {
    testWidgets('has no card until it is turned on', (t) async {
      await usePhoneSurface(t);
      final store = await pump(t, const TodayScreen(), settings: null);
      expect(find.byType(FastingCard), findsNothing);
      await store.setFasting(_on);
      await settle(t);
      expect(find.byType(FastingCard, skipOffstage: false), findsOneWidget);
    });
  });

  group('the card', () {
    testWidgets('starts and ends a fast, with a way back', (t) async {
      await usePhoneSurface(t);
      final store = await pump(t, card);
      expect(find.text(_en.fastingSub), findsOneWidget);
      await tapText(t, _en.fastStart);
      expect(store.runningFast, isNotNull);
      expect(find.text(_en.fastLength(0, 0)), findsOneWidget);
      expect(
        find.text(
          _en.fastUntil(_en.fastHours(14), clock(t, store.runningFast!.goalAt)),
        ),
        findsOneWidget,
      );

      // Stopped right away: nothing to keep, but a slip of the thumb.
      await tapText(t, _en.fastEnd);
      expect(find.text(_en.fastTooShort), findsOneWidget);
      expect(store.runningFast, isNull);
      await tapText(t, _en.undo);
      expect(store.runningFast, isNotNull);
      await settle(t, frames: 60);
    });

    testWidgets('says when the goal is reached and keeps the fast', (t) async {
      await usePhoneSurface(t);
      final store = await pump(t, card, fasts: [_fast(15)]);
      expect(find.text(_en.fastLength(15, 0)), findsOneWidget);
      expect(find.text(_en.fastReached(_en.fastHours(14))), findsOneWidget);
      await tapText(t, _en.fastEnd);
      expect(find.text(_en.fastSaved(_en.fastLength(15, 0))), findsOneWidget);
      expect(find.text(_en.fastLast(_en.fastLength(15, 0))), findsOneWidget);
      expect(store.pastFasts, hasLength(1));
      await settle(t, frames: 60);
    });

    testWidgets('asks about food in the diary', (t) async {
      await usePhoneSurface(t);
      final store = await pump(t, card, fasts: [_fast(10)]);
      final at = _ago(2);
      await store.logFood(
        _bread,
        80,
        MealType.snack,
        at: at,
        promptReview: false,
      );
      await settle(t);
      expect(find.text(_en.fastFood(clock(t, at))), findsOneWidget);
      expect(find.text(_en.fastEnd), findsNothing);
      await tapText(t, _en.fastGoOn);
      expect(find.text(_en.fastEnd), findsOneWidget);

      final later = _ago(1);
      await store.logFood(
        _bread,
        80,
        MealType.snack,
        at: later,
        promptReview: false,
      );
      await settle(t);
      await tapText(t, _en.fastEndAt(clock(t, later)));
      expect(store.pastFasts.single.end, later);
      await settle(t, frames: 60);
    });

    testWidgets('asks when a forgotten fast ended', (t) async {
      await usePhoneSurface(t);
      final store = await pump(t, card, fasts: [_fast(50)]);
      expect(find.textContaining('Running since'), findsOneWidget);
      await tapText(t, _en.fastEnd);
      await pick(t, _ago(35));
      final kept = store.pastFasts.single;
      expect(kept.lengthAt(DateTime.now()).inMinutes, closeTo(15 * 60, 1));
      await settle(t, frames: 60);
    });

    testWidgets('throws a forgotten fast away, with a way back', (t) async {
      await usePhoneSurface(t);
      final store = await pump(t, card, fasts: [_fast(50)]);
      await tapText(t, _en.delete);
      expect(store.runningFast, isNull);
      expect(store.pastFasts, isEmpty);
      expect(find.text(_en.fastStart), findsOneWidget);
      await tapText(t, _en.undo);
      expect(store.runningFast, isNotNull);
      await settle(t, frames: 60);
    });
  });

  group('the sheet', () {
    Future<void> open(WidgetTester t) =>
        tap(t, find.text(_en.fastingTitle).first);

    testWidgets('changes the goal, and starts one that began earlier', (
      t,
    ) async {
      await usePhoneSurface(t);
      final store = await pump(t, card);
      await open(t);
      await tapText(t, _en.fastHours(16));
      expect(store.fasting.goalHours, 16);
      await tapText(t, _en.fastStartedEarlier);
      await pick(t, _ago(3));
      final running = store.runningFast!;
      expect(running.lengthAt(DateTime.now()).inMinutes, closeTo(180, 1));
      expect(running.goalHours, 16);

      // And moves the start.
      await tap(t, find.byType(TimeTile));
      await pick(t, _ago(5));
      expect(
        store.runningFast!.lengthAt(DateTime.now()).inMinutes,
        closeTo(300, 1),
      );

      // The toast comes after the sheet has gone, where it can be seen.
      await tapText(t, _en.fastEnd);
      expect(find.byType(FastGoalPicker), findsNothing);
      expect(find.textContaining('Saved:'), findsOneWidget);
      await settle(t, frames: 60);
    });

    testWidgets('says why a time cannot be', (t) async {
      await usePhoneSurface(t);
      final store = await pump(t, card, fasts: [_fast(3), _fast(20, until: 5)]);
      await open(t);
      await tap(t, find.byType(TimeTile));
      await pick(t, _ago(7));
      expect(find.text(_en.fastOverlap), findsOneWidget);
      await tapText(t, _en.fastEndedEarlier);
      await pick(t, DateTime.now().add(const Duration(hours: 2)));
      expect(find.text(_en.fastNotYet), findsOneWidget);
      expect(store.runningFast!.lengthAt(DateTime.now()).inHours, 3);
      await tapText(t, _en.fastEndedEarlier);
      await pick(t, _ago(1));
      expect(
        store.pastFasts.first.lengthAt(DateTime.now()).inMinutes,
        closeTo(120, 1),
      );
      await settle(t, frames: 60);
    });

    testWidgets('a forgotten fast has to say when it ended', (t) async {
      await usePhoneSurface(t);
      await pump(t, page(const _Opener()), fasts: [_fast(50)]);
      await t.tap(find.text('open'));
      await settle(t, frames: 25);
      expect(find.text(_en.fastEnd), findsNothing);
      expect(find.text(_en.fastEndedEarlier), findsOneWidget);
    });

    testWidgets('the last fasts can be deleted and put back', (t) async {
      await usePhoneSurface(t);
      final store = await pump(
        t,
        card,
        fasts: [_fast(18, until: 3), _fast(42, until: 30)],
      );
      await open(t);
      expect(find.text(_en.fastLength(15, 0)), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(_en.goalHit)), findsOneWidget);
      await tap(t, find.byTooltip(_en.delete).first);
      expect(store.pastFasts, hasLength(1));
      expect(find.text(_en.fastDeleted), findsOneWidget);
      await tapText(t, _en.undo);
      expect(store.pastFasts, hasLength(2));
      expect(find.text(_en.fastLength(15, 0)), findsOneWidget);
    });
  });

  group('the setting', () {
    Finder toggle(int i) => find.byType(Switch).at(i);

    testWidgets('says who should not fast before it turns on', (t) async {
      await usePhoneSurface(t);
      final store = await pump(t, setting, settings: null);
      await tap(t, toggle(0));
      // Also from what age, for who has no profile.
      expect(
        find.text('${_en.fastingForAdults}\n\n${_en.fastingNote}'),
        findsOneWidget,
      );
      await tapText(t, _en.cancel);
      expect(store.fasting.enabled, isFalse);
      await tap(t, toggle(0));
      await tapText(t, _en.fastingTurnOn);
      expect(store.fasting.enabled, isTrue);
      expect(find.byType(FastGoalPicker), findsOneWidget);
      await tap(t, toggle(0));
      expect(store.fasting.enabled, isFalse);
    });

    testWidgets('no permission: no message at the goal', (t) async {
      await usePhoneSurface(t);
      allowed = false;
      final store = await pump(t, setting);
      await tap(t, toggle(1));
      expect(store.fasting.notify, isFalse);
      expect(find.text(_en.reminderPermissionDenied), findsOneWidget);
      allowed = true;
      await tap(t, toggle(1));
      expect(store.fasting.notify, isTrue);
      expect(find.text(_en.reminderPermissionDenied), findsNothing);
    });

    for (final (age, kg, text) in [
      (16, 60.0, _en.fastingForAdults),
      (30, 50.0, _en.fastingUnderweight),
    ]) {
      testWidgets('is not there at $age with $kg kg', (t) async {
        await usePhoneSurface(t);
        final store = await pump(t, setting);
        await store.saveAnswers(
          UserProfile(
            age: age,
            sex: BiologicalSex.female,
            heightCm: 170,
            weightKg: kg,
            activityLevel: ActivityLevel.light,
            weightGoal: WeightGoal.maintain,
          ),
        );
        await settle(t);
        expect(find.text(text), findsOneWidget);
        expect(find.byType(Switch), findsNothing);
      });
    }
  });

  final states = {
    'idle': <Fast>[_fast(40, until: 25)],
    'running': [_fast(9), _fast(40, until: 25), _fast(64, until: 54)],
    'reached': [_fast(15)],
    'forgotten': [_fast(50)],
  };

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits a narrow phone with large text in $locale', (t) async {
      await usePhoneSurface(t);
      t.view.physicalSize = const Size(320, 640) * 3;
      allowed = false;
      for (final fasts in states.values) {
        final store = await pump(
          t,
          page(const Column(children: [FastingCard(), FastingSetting()])),
          fasts: fasts,
          locale: locale,
          textScale: 1.6,
        );
        expect(t.takeException(), isNull);
        await store.logFood(
          _bread,
          80,
          MealType.snack,
          at: _ago(2),
          promptReview: false,
        );
        await settle(t);
        expect(t.takeException(), isNull);
        await tap(t, find.byType(Switch).at(1));
        await tap(t, find.byIcon(Icons.chevron_right_rounded));
        expect(find.byType(FastGoalPicker), findsNWidgets(2));
        expect(t.takeException(), isNull);
        t.state<NavigatorState>(find.byType(Navigator)).pop();
        await settle(t, frames: 25);
      }
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets('looks, ${brightness.name}', (t) async {
      await usePhoneSurface(t);
      for (final MapEntry(key: name, value: fasts) in states.entries) {
        await pump(
          t,
          page(
            const Column(
              children: [FastingCard(), SizedBox(height: 14), FastingSetting()],
            ),
          ),
          fasts: fasts,
          locale: testLocale,
          brightness: brightness,
        );
        await shot(t, 'fasting_${name}_${brightness.name}');
      }
      await tap(t, find.byIcon(Icons.chevron_right_rounded));
      t.state<NavigatorState>(find.byType(Navigator)).pop();
      final store = await pump(
        t,
        card,
        fasts: states['running']!,
        locale: testLocale,
        brightness: brightness,
      );
      await store.logFood(
        _bread,
        80,
        MealType.snack,
        at: _ago(2),
        promptReview: false,
      );
      await settle(t);
      await shot(t, 'fasting_food_${brightness.name}');
      await tap(t, find.byIcon(Icons.chevron_right_rounded));
      await shot(t, 'fasting_sheet_${brightness.name}');
      t.state<NavigatorState>(find.byType(Navigator)).pop();
      await settle(t, frames: 25);
      await pump(
        t,
        const TodayScreen(),
        fasts: states['running']!,
        locale: testLocale,
        brightness: brightness,
      );
      await t.scrollUntilVisible(find.byType(FastingCard), 300);
      await settle(t);
      await shot(t, 'fasting_today_${brightness.name}');
    }, skip: !kWriteShots);
  }
}

class _Opener extends StatelessWidget {
  const _Opener();

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => showFastingSheet(context),
    child: const Text('open'),
  );
}
