// The meal reminders: what is waiting on the phone, the sheet in the settings
// and what a tap opens.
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
import 'package:simple_plate/models/meal_reminders.dart';
import 'package:simple_plate/screens/home/home_shell.dart';
import 'package:simple_plate/screens/log/add_food_screen.dart';
import 'package:simple_plate/screens/log/food_detail_screen.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/notification_service.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/services/subscription_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/ui/theme/appearance.dart';
import 'package:simple_plate/utils/reminder_plan.dart';
import 'package:simple_plate/widgets/meal_reminders_sheet.dart';
import 'package:simple_plate/widgets/time_tile.dart';
import 'package:timezone/timezone.dart' as tz;

import '../helpers/ui_harness.dart';

const _bread = FoodItem(
  id: 'bread',
  name: 'Bread',
  caloriesPer100: 240,
  proteinPer100: 11,
  carbsPer100: 40,
  fatPer100: 3,
);

final _en = lookupAppLocalizations(const Locale('en'));

/// The notifications of a phone.
class _Phone {
  final waiting = <int, Map<Object?, Object?>>{};
  final calls = <String>[];
  bool allowed = true;
  bool broken = false;
  String zone = 'Europe/Amsterdam';
  String? launchedWith;

  Future<Object?> handle(MethodCall call) async {
    calls.add(call.method);
    if (broken) throw PlatformException(code: 'broken');
    final args = call.arguments;
    switch (call.method) {
      case 'initialize' || 'areNotificationsEnabled':
        return true;
      case 'requestNotificationsPermission':
        return allowed;
      case 'zonedSchedule':
        waiting[args['id'] as int] = args as Map;
      case 'cancel':
        waiting.remove(args['id']);
      case 'pendingNotificationRequests':
        return [
          for (final n in waiting.values)
            {
              'id': n['id'],
              'title': n['title'],
              'body': n['body'],
              'payload': n['payload'],
            },
        ];
      case 'getNotificationAppLaunchDetails':
        return {
          'notificationLaunchedApp': launchedWith != null,
          if (launchedWith != null)
            'notificationResponse': {
              'notificationId': 2001,
              'notificationResponseType': 0,
              'payload': launchedWith,
            },
        };
    }
    return null;
  }

  List<PlannedReminder> get meals => [
    for (final n in waiting.values)
      if (PlannedReminder.owns(n['id']! as int))
        PlannedReminder.parse(n['payload'] as String?)!,
  ];

  Iterable<Object?> get titles => waiting.values.map((n) => n['title']);
}

/// A time zone with the clock that `DateTime.now` has here.
String _zoneOfThisComputer() => tz.timeZoneDatabase.locations.values
    .firstWhere(
      (zone) =>
          tz.TZDateTime.now(zone).timeZoneOffset ==
          DateTime.now().timeZoneOffset,
    )
    .name;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Phone phone;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const notifications = MethodChannel(
    'dexterous.com/flutter/local_notifications',
  );
  final service = NotificationService.instance;

  setUpAll(loadUiFonts);
  setUp(() async {
    mockPlugins();
    phone = _Phone();
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    messenger.setMockMethodCallHandler(notifications, phone.handle);
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_timezone'),
      (call) async => phone.zone,
    );
    await service.init();
    phone.calls.clear();
  });

  final lunchOn = MealReminders().change(MealType.lunch, enabled: true);
  final now = DateTime.now();
  final tomorrow = DateTime(now.year, now.month, now.day + 1);

  group('on the phone', () {
    List<PlannedReminder> plan(MealReminders r) =>
        planMealReminders(r, now: tomorrow, logged: const []);

    test('one that passed just now does not stop the others', () async {
      phone.zone = _zoneOfThisComputer();
      final old = planMealReminders(
        lunchOn.change(MealType.dinner, enabled: true),
        now: DateTime(now.year, now.month, now.day - 1),
        logged: const [],
      );
      await service.plan(_en, meals: old);
      expect(
        phone.meals.map((r) => r.at),
        old.map((r) => r.at).where((at) => at.isAfter(DateTime.now())),
      );
    });

    test('is exactly the plan, in the time zone of the phone', () async {
      await service.plan(_en, meals: plan(lunchOn));
      expect(phone.waiting, hasLength(14));
      expect(phone.titles.toSet(), {_en.mealReminderLunch});
      final first = phone.waiting.values.first;
      expect(first['body'], _en.mealReminderBody);
      expect(first['timeZoneName'], 'Europe/Amsterdam');
      expect(first['scheduledDateTime'], contains('T13:00:00'));
      // Each of them fires once; the next ones are planned by themselves.
      expect(first['matchDateTimeComponents'], isNull);
    });

    test('the same plan again changes nothing', () async {
      await service.plan(_en, meals: plan(lunchOn));
      phone.calls.clear();
      await service.plan(_en, meals: plan(lunchOn));
      expect(phone.calls, ['pendingNotificationRequests']);
    });

    test('only the difference is changed', () async {
      await service.plan(_en, meals: plan(lunchOn));
      phone.calls.clear();
      await service.plan(_en, meals: plan(lunchOn).skip(1).toList());
      expect(phone.calls, ['pendingNotificationRequests', 'cancel']);
      expect(phone.meals, hasLength(13));

      final later = lunchOn.change(
        MealType.lunch,
        time: (hour: 14, minute: 20),
      );
      await service.plan(_en, meals: plan(later));
      expect(phone.meals, hasLength(14));
      expect(phone.meals.map((r) => (r.at.hour, r.at.minute)).toSet(), {
        (14, 20),
      });
    });

    test('another language and another time zone plan them anew', () async {
      await service.plan(_en, meals: plan(lunchOn));
      final nl = lookupAppLocalizations(const Locale('nl'));
      await service.plan(nl, meals: plan(lunchOn));
      expect(phone.titles.toSet(), {nl.mealReminderLunch});

      phone.zone = 'Asia/Tokyo';
      await service.plan(nl, meals: plan(lunchOn));
      expect(phone.waiting.values.map((n) => n['timeZoneName']).toSet(), {
        'Asia/Tokyo',
      });
      expect(phone.waiting, hasLength(14));
    });

    test('the daily reminder is one for each day of the week', () async {
      final daily = planDailyReminder(
        (hour: 20, minute: 0),
        now: tomorrow,
        logged: const [],
      );
      // The one that came every day, of an earlier version.
      await service.scheduleDaily(hour: 20, minute: 0);
      expect(phone.waiting, hasLength(1));

      await service.plan(_en, meals: plan(lunchOn), daily: daily);
      expect(phone.meals, hasLength(14));
      expect(phone.waiting, hasLength(21));
      final evening = [
        for (final n in phone.waiting.values)
          if (n['title'] == _en.notifTitle) n,
      ];
      expect(evening.map((n) => n['id']), DailyReminder.ids.toSet());
      for (final n in evening) {
        expect(n['body'], _en.notifBody);
        expect(n['scheduledDateTime'], contains('T20:00:00'));
        expect(
          n['matchDateTimeComponents'],
          DateTimeComponents.dayOfWeekAndTime.index,
        );
      }

      phone.calls.clear();
      await service.plan(_en, meals: plan(lunchOn), daily: daily);
      expect(phone.calls, ['pendingNotificationRequests']);

      await service.plan(_en, daily: daily);
      expect(phone.waiting, hasLength(7));
      await service.plan(_en, meals: plan(lunchOn));
      expect(phone.meals, hasLength(14));
      expect(phone.waiting, hasLength(14));
    });

    test('the goal of a fast is one more, that moves along', () async {
      Fast fast(DateTime start) => Fast(start: start, goalHours: 14);
      final start = DateTime.now().subtract(const Duration(hours: 2));
      await service.plan(_en, meals: plan(lunchOn), fast: fast(start));
      expect(phone.waiting, hasLength(15));
      final title = _en.fastNotifTitle(_en.fastHours(14));
      expect(phone.titles, contains(title));

      phone.calls.clear();
      await service.plan(_en, meals: plan(lunchOn), fast: fast(start));
      expect(phone.calls, ['pendingNotificationRequests']);

      final earlier = start.subtract(const Duration(hours: 1));
      await service.plan(_en, meals: plan(lunchOn), fast: fast(earlier));
      expect(phone.waiting, hasLength(15));
      final goal = phone.waiting.values.firstWhere((n) => n['title'] == title);
      expect(
        goal['scheduledDateTime'],
        startsWith(
          tz.TZDateTime.from(
            fast(earlier).goalAt,
            tz.getLocation(phone.zone),
          ).toIso8601String().substring(0, 16),
        ),
      );

      // Reached already: the phone refuses a time that has passed.
      await service.plan(
        _en,
        meals: plan(lunchOn),
        fast: fast(start.subtract(const Duration(hours: 13))),
      );
      expect(phone.waiting, hasLength(14));

      await service.plan(_en, fast: fast(start));
      expect(phone.titles, [title]);
      await service.plan(_en);
      expect(phone.waiting, isEmpty);
    });

    test('two changes in a row end with the last one', () async {
      final both = lunchOn.change(MealType.dinner, enabled: true);
      final first = service.plan(_en, meals: plan(both));
      final second = service.plan(_en, meals: plan(lunchOn));
      await Future.wait([first, second]);
      expect(phone.meals.map((r) => r.meal).toSet(), {MealType.lunch});
    });

    test('an error does not stop the next change', () async {
      phone.broken = true;
      await service.plan(_en, meals: plan(lunchOn));
      phone.broken = false;
      await service.plan(_en, meals: plan(lunchOn));
      expect(phone.meals, hasLength(14));
    });
  });

  Future<FoodStore> pump(
    WidgetTester t,
    Widget home, {
    MealReminders? reminders,
    Locale? locale,
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) async {
    SharedPreferences.setMockInitialValues(seededPrefs(emptyToday: true));
    final storage = (await t.runAsync(StorageService.init))!;
    if (reminders != null) await storage.saveMealReminders(reminders);
    final store = FoodStore(storage);
    await t.pumpWidget(
      RepaintBoundary(
        key: shotKey,
        child: MultiProvider(
          key: UniqueKey(),
          providers: [
            ChangeNotifierProvider.value(value: store),
            ChangeNotifierProvider(
              create: (_) => AppearanceController(storage),
            ),
            ChangeNotifierProvider.value(value: SubscriptionService.instance),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildPlateTheme(brightness),
            locale: locale ?? testLocale,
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

  group('the home screen', () {
    testWidgets('leaves the phone alone when nobody chose any', (t) async {
      await usePhoneSurface(t);
      final store = await pump(t, const HomeShell());
      await store.logFood(_bread, 80, MealType.lunch, promptReview: false);
      await settle(t);
      expect(phone.calls, isEmpty);
    });

    testWidgets('a logged meal takes its reminder of today away', (t) async {
      await usePhoneSurface(t);
      phone.zone = _zoneOfThisComputer();
      // Late, so that it has not passed whenever this test runs.
      final late = MealReminders().change(
        MealType.dinner,
        enabled: true,
        time: (hour: 23, minute: 59),
      );
      final store = await pump(t, const HomeShell(), reminders: late);
      bool today() => phone.meals.any((r) => r.at.day == DateTime.now().day);
      expect(today(), isTrue);
      expect(phone.meals, hasLength(14));

      await store.logFood(_bread, 80, MealType.lunch, promptReview: false);
      await settle(t);
      expect(today(), isTrue, reason: 'lunch is not dinner');
      await store.logFood(_bread, 80, MealType.dinner, promptReview: false);
      await settle(t);
      expect(today(), isFalse);
      expect(phone.meals, hasLength(13));

      await store.deleteEntry(store.todayEntries.last.id);
      await settle(t);
      expect(today(), isTrue, reason: 'deleted again');

      await store.setMealReminders(late.silent);
      await settle(t);
      expect(phone.meals, isEmpty);
    });

    testWidgets('the daily reminder leaves out a day that is done', (t) async {
      await usePhoneSurface(t);
      phone.zone = _zoneOfThisComputer();
      final store = await pump(t, const HomeShell());
      bool today() => phone.waiting.values.any(
        (n) => (n['scheduledDateTime']! as String).startsWith(
          DateTime.now().toIso8601String().substring(0, 10),
        ),
      );
      // Late, so that it has not passed whenever this test runs.
      await store.setReminder(enabled: true, hour: 23, minute: 59);
      await settle(t);
      expect(phone.waiting, hasLength(7));
      expect(today(), isTrue);

      await store.logFood(_bread, 80, MealType.lunch, promptReview: false);
      await settle(t);
      expect(today(), isTrue, reason: 'dinner is still missing');
      await store.logFood(_bread, 80, MealType.dinner, promptReview: false);
      await settle(t);
      expect(phone.waiting, hasLength(7));
      expect(today(), isFalse);

      await store.deleteEntry(store.todayEntries.last.id);
      await settle(t);
      expect(today(), isTrue, reason: 'deleted again');

      await store.setReminder(enabled: false, hour: 23, minute: 59);
      await settle(t);
      expect(phone.waiting, isEmpty);
    });

    Future<void> tap(WidgetTester t, String payload) async {
      await messenger.handlePlatformMessage(
        notifications.name,
        notifications.codec.encodeMethodCall(
          MethodCall('didReceiveNotificationResponse', {
            'notificationId': 2001,
            'notificationResponseType': 0,
            'payload': payload,
          }),
        ),
        (_) {},
      );
      await settle(t);
    }

    AddFoodScreen screen(WidgetTester t) =>
        t.widget(find.byType(AddFoodScreen));

    testWidgets('a tap opens the meal, of that day', (t) async {
      await usePhoneSurface(t);
      await pump(t, const HomeShell(), reminders: lunchOn);
      final today = PlannedReminder(MealType.breakfast, now);
      await tap(t, today.payload('Europe/Amsterdam'));
      expect(screen(t).defaultMeal, MealType.breakfast);
      expect(screen(t).day, isNull);

      Navigator.of(t.element(find.byType(AddFoodScreen))).pop();
      await settle(t);
      final yesterday = PlannedReminder(
        MealType.dinner,
        DateTime(now.year, now.month, now.day - 1, 19),
      );
      await tap(t, yesterday.payload('Europe/Amsterdam'));
      expect(screen(t).defaultMeal, MealType.dinner);
      expect(screen(t).day, yesterday.at);
    });

    testWidgets('the tap that starts the app opens the meal once', (t) async {
      await usePhoneSurface(t);
      phone.launchedWith = PlannedReminder(MealType.lunch, now).payload('UTC');
      await service.init();
      await pump(t, const HomeShell(), reminders: lunchOn);
      expect(screen(t).defaultMeal, MealType.lunch);
      await pump(t, const HomeShell(), reminders: lunchOn);
      expect(find.byType(AddFoodScreen), findsNothing);
    });

    group('with the screen of the last tap still open', () {
      final yesterday = PlannedReminder(
        MealType.dinner,
        DateTime(now.year, now.month, now.day - 1, 19),
      );
      final screens = find.byType(AddFoodScreen, skipOffstage: false);

      testWidgets('shows the meal and the day that were tapped', (t) async {
        await usePhoneSurface(t);
        await pump(t, const HomeShell(), reminders: lunchOn);
        for (final (reminder, day) in [
          (PlannedReminder(MealType.lunch, now), null),
          (PlannedReminder(MealType.dinner, now), null),
          (yesterday, yesterday.at),
          (PlannedReminder(MealType.breakfast, now), null),
          (PlannedReminder(MealType.breakfast, now), null),
        ]) {
          await tap(t, reminder.payload('UTC'));
          expect(screens, findsOneWidget);
          expect(screen(t).defaultMeal, reminder.meal);
          expect(screen(t).day, day);
        }
        // They are not piled up: one step back is the home screen.
        Navigator.of(t.element(screens)).pop();
        await settle(t);
        expect(screens, findsNothing);
      });

      testWidgets('keeps a food that is being filled in', (t) async {
        await usePhoneSurface(t);
        final store = await pump(t, const HomeShell(), reminders: lunchOn);
        await store.logFood(_bread, 80, MealType.lunch, promptReview: false);
        final lunch = PlannedReminder(MealType.lunch, now).payload('UTC');
        await tap(t, lunch);
        await t.tap(find.text('Bread').last);
        await settle(t);
        final food = find.byType(FoodDetailScreen, skipOffstage: false);
        expect(food, findsOneWidget);

        // The same meal: it is what they were doing.
        await tap(t, lunch);
        expect(screens, findsOneWidget);
        expect(find.byType(FoodDetailScreen), findsOneWidget);

        // Another one comes on top, and the food is still there after it.
        await tap(t, PlannedReminder(MealType.dinner, now).payload('UTC'));
        expect(screen(t).defaultMeal, MealType.dinner);
        Navigator.of(t.element(find.byType(AddFoodScreen))).pop();
        await settle(t);
        expect(find.byType(FoodDetailScreen), findsOneWidget);
      });
    });

    testWidgets('the daily reminder just opens the app', (t) async {
      await usePhoneSurface(t);
      await pump(t, const HomeShell(), reminders: lunchOn);
      await tap(t, DailyReminder(now).payload('Europe/Amsterdam'));
      expect(find.byType(AddFoodScreen), findsNothing);
    });
  });

  group('the sheet', () {
    const row = Scaffold(
      body: SafeArea(child: PtCard(child: MealRemindersTile())),
    );
    Finder toggle(int i) => find.byType(Switch).at(i);

    Future<void> open(WidgetTester t) async {
      await t.tap(find.byType(MealRemindersTile));
      await settle(t, frames: 25);
    }

    testWidgets('a switch shows its time, and the row what is on', (t) async {
      await usePhoneSurface(t);
      final store = await pump(t, row, locale: const Locale('en'));
      expect(find.text(_en.mealRemindersSub), findsOneWidget);
      await open(t);
      expect(find.byType(TimeTile), findsNothing);
      await t.tap(toggle(2));
      await settle(t, frames: 25);
      expect(store.mealReminders!.on, [MealType.dinner]);
      expect(find.byType(TimeTile), findsOneWidget);
      expect(find.text('7:00 PM'), findsOneWidget);
      expect(
        t.getSemantics(find.byType(TimeTile)),
        isSemantics(
          label: _en.mealReminderTime(_en.mealDinner),
          value: '7:00 PM',
          isButton: true,
        ),
      );
      t.state<NavigatorState>(find.byType(Navigator)).pop();
      await settle(t, frames: 25);
      expect(find.textContaining('7:00 PM'), findsOneWidget);
    });

    testWidgets('another time is kept', (t) async {
      await usePhoneSurface(t);
      final store = await pump(
        t,
        row,
        reminders: lunchOn,
        locale: const Locale('en'),
      );
      await open(t);
      await t.tap(find.byType(TimeTile));
      await settle(t, frames: 25);
      // Straight to the keyboard form of the picker.
      await t.tap(find.byIcon(Icons.keyboard_outlined));
      await settle(t);
      await t.enterText(find.byType(TextField).at(0), '2');
      await t.enterText(find.byType(TextField).at(1), '25');
      await t.tap(find.text('OK'));
      await settle(t, frames: 25);
      expect(store.mealReminders![MealType.lunch], (
        enabled: true,
        hour: 14,
        minute: 25,
      ));
      expect(find.text('2:25 PM'), findsOneWidget);
    });

    testWidgets('no permission: stays off and says where to turn it on', (
      t,
    ) async {
      await usePhoneSurface(t);
      phone.allowed = false;
      final store = await pump(t, row, locale: const Locale('en'));
      await open(t);
      await t.tap(toggle(0));
      await settle(t, frames: 25);
      expect(store.mealReminders, isNull);
      expect(t.widget<Switch>(toggle(0)).value, isFalse);
      expect(find.text(_en.reminderPermissionDenied), findsOneWidget);
      expect(find.text(_en.openSettings), findsOneWidget);

      phone.allowed = true;
      await t.tap(toggle(0));
      await settle(t, frames: 25);
      expect(find.text(_en.reminderPermissionDenied), findsNothing);
      expect(store.mealReminders!.on, [MealType.breakfast]);
    });

    final all = MealReminders.meals.fold(
      MealReminders(),
      (r, meal) => r.change(meal, enabled: true),
    );
    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('fits a narrow phone with large text in $locale', (t) async {
        await usePhoneSurface(t);
        t.view.physicalSize = const Size(320, 640) * 3;
        phone.allowed = false;
        await pump(t, row, reminders: all, locale: locale, textScale: 1.6);
        await open(t);
        expect(t.takeException(), isNull);
        await t.ensureVisible(toggle(0));
        await t.tap(toggle(0));
        await settle(t);
        await t.tap(toggle(0));
        await settle(t);
        expect(t.takeException(), isNull);
      });
    }

    for (final brightness in Brightness.values) {
      testWidgets('looks, ${brightness.name}', (t) async {
        await usePhoneSurface(t);
        await pump(t, row, reminders: all, brightness: brightness);
        await shot(t, 'meal_reminders_row_${brightness.name}');
        await open(t);
        await shot(t, 'meal_reminders_${brightness.name}');
      }, skip: !kWriteShots);
    }
  });
}
