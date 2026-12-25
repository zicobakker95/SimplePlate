import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/l10n.dart';
import '../models/fast.dart';
import '../models/food_entry.dart';
import '../platform_caps.dart';
import '../utils/reminder_plan.dart';

/// The daily "time to log your meals" reminder, those for a meal that isn't
/// in the diary yet, and the end of a fast.
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();

  static const _channelId = 'sp_reminders';

  /// The daily reminder of 2.4.0 and before, which came every day.
  static const _reminderId = 1001;
  static const _fastId = 1002;

  /// Opens the meal of a tapped reminder. See [listen].
  void Function(PlannedReminder reminder)? _onMeal;

  /// Tapped before anybody listened, because the tap started the app.
  PlannedReminder? _tapped;

  /// What to plan next, when the phone is still busy with the plan before.
  ({
    AppLocalizations l10n,
    List<PlannedReminder> meals,
    List<DailyReminder> daily,
    Fast? fast,
  })?
  _nextPlan;
  bool _planning = false;

  Future<void> init() async {
    tz.initializeTimeZones();
    await _useZoneOfPhone();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const apple = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: android,
        iOS: apple,
        macOS: apple,
      ),
      onDidReceiveNotificationResponse: (r) => _tap(r.payload),
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _tap(launch?.notificationResponse?.payload);
    }
  }

  Future<void> _useZoneOfPhone() async {
    try {
      final tzName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzName));
    } catch (_) {
      // A zone name the bundled database does not know: stay on UTC rather
      // than fail start-up.
    }
  }

  void _tap(String? payload) {
    final reminder = PlannedReminder.parse(payload);
    if (reminder == null) return;
    final open = _onMeal;
    if (open == null) {
      _tapped = reminder;
    } else {
      open(reminder);
    }
  }

  /// Runs [onMeal] when a meal reminder is tapped, also for the tap that
  /// started the app. Call the result to stop.
  VoidCallback listen(void Function(PlannedReminder reminder) onMeal) {
    _onMeal = onMeal;
    if (_tapped != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final reminder = _tapped;
        _tapped = null;
        if (reminder != null) _onMeal?.call(reminder);
      });
    }
    return () => _onMeal = null;
  }

  /// Asks for notification permission and returns whether reminders can
  /// actually be shown. False when the user declined now or earlier (the
  /// system no longer asks after a refusal), so the caller can keep the
  /// reminder switch off and point to the system settings instead of
  /// promising a reminder that will never arrive.
  ///
  /// A platform error counts as granted: it says nothing about the user's
  /// choice, and blocking the switch on it would break reminders outright.
  Future<bool> requestPermissions(BuildContext context) async {
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        final granted = await android.requestNotificationsPermission();
        if (granted != null) return granted;
        // Below Android 13 there is no runtime prompt; the app-level switch
        // in the system settings is what counts.
        return await android.areNotificationsEnabled() ?? true;
      }

      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        return await ios.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            true;
      }

      final mac = _plugin.resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin>();
      if (mac != null) {
        return await mac.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            true;
      }
    } catch (e) {
      debugPrint('[notifications] permission request failed: $e');
    }
    return true;
  }

  /// A notification at a time of choice, for the debug menu. The next [plan]
  /// takes it away.
  Future<void> scheduleDaily({
    required int hour,
    required int minute,
    String? title,
    String? body,
    String? channelName,
    String? channelDescription,
  }) async {
    await _plugin.cancel(id: _reminderId);

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id: _reminderId,
      title: title ?? 'Time to log your meals 🥗',
      body: body ?? 'Keep your streak going — log what you ate today!',
      scheduledDate: scheduled,
      notificationDetails: _details(
        channelName ?? 'Daily Reminders',
        channelDescription ?? 'Reminds you to log your meals each day',
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelReminder() async {
    for (final id in [_reminderId, ...DailyReminder.ids]) {
      await _plugin.cancel(id: id);
    }
  }

  /// Makes the notifications waiting on the phone the ones of [meals] and
  /// [daily], and the one that says the goal of [fast] is reached, in the
  /// language of [l10n].
  /// What is right already is left alone, so this can run after every change.
  Future<void> plan(
    AppLocalizations l10n, {
    List<PlannedReminder> meals = const [],
    List<DailyReminder> daily = const [],
    Fast? fast,
  }) async {
    _nextPlan = (l10n: l10n, meals: meals, daily: daily, fast: fast);
    if (_planning) return;
    _planning = true;
    for (var next = _nextPlan; next != null; next = _nextPlan) {
      _nextPlan = null;
      try {
        await _plan(next.l10n, next.meals, next.daily, next.fast);
      } catch (e) {
        debugPrint('[notifications] planning failed: $e');
      }
    }
    _planning = false;
  }

  Future<void> _plan(
    AppLocalizations l10n,
    List<PlannedReminder> meals,
    List<DailyReminder> daily,
    Fast? fast,
  ) async {
    // Somebody who travels wants breakfast at nine over there as well.
    await _useZoneOfPhone();
    final zone = tz.local.name;
    tz.TZDateTime here(DateTime at) => tz.TZDateTime(
        tz.local, at.year, at.month, at.day, at.hour, at.minute);
    final wanted = {
      for (final r in meals)
        r.id: (
          at: here(r.at),
          weekly: false,
          title: switch (r.meal) {
            MealType.breakfast => l10n.mealReminderBreakfast,
            MealType.lunch => l10n.mealReminderLunch,
            _ => l10n.mealReminderDinner,
          },
          body: PlatformCaps.desktop
              ? l10n.macReminderBody
              : l10n.mealReminderBody,
          payload: r.payload(zone),
        ),
      for (final r in daily)
        r.id: (
          at: here(r.at),
          weekly: r.weekly,
          title: l10n.notifTitle,
          body: l10n.notifBody,
          payload: r.payload(zone),
        ),
      if (fast != null)
        _fastId: (
          at: tz.TZDateTime.from(fast.goalAt, tz.local),
          weekly: false,
          title: l10n.fastNotifTitle(l10n.fastHours(fast.goalHours)),
          body: l10n.fastNotifBody,
          payload: 'fast ${fast.goalAt.toUtc().toIso8601String()} $zone',
        ),
    };
    // The plugin throws on a time that passed just now, and the others would
    // not be planned.
    final now = tz.TZDateTime.now(tz.local);
    wanted.removeWhere((_, want) => !want.at.isAfter(now));
    for (final there in await _plugin.pendingNotificationRequests()) {
      if (there.id != _fastId &&
          there.id != _reminderId &&
          !PlannedReminder.owns(there.id) &&
          !DailyReminder.owns(there.id)) {
        continue;
      }
      final want = wanted[there.id];
      if (want?.payload == there.payload && want?.title == there.title) {
        wanted.remove(there.id);
      } else if (want == null) {
        await _plugin.cancel(id: there.id);
      }
    }
    for (final MapEntry(key: id, value: want) in wanted.entries) {
      await _plugin.zonedSchedule(
        id: id,
        title: want.title,
        body: want.body,
        payload: want.payload,
        scheduledDate: want.at,
        notificationDetails: _details(
          l10n.notifChannelName,
          l10n.notifChannelDesc,
        ),
        // Inexact on purpose: a reminder does not need to the minute, and
        // inexact alarms need no SCHEDULE_EXACT_ALARM permission.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents:
            want.weekly ? DateTimeComponents.dayOfWeekAndTime : null,
      );
    }
  }

  static NotificationDetails _details(String name, String description) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          name,
          channelDescription: description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
        macOS: const DarwinNotificationDetails(),
      );
}
