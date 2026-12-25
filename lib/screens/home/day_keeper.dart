import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/food_entry.dart';
import '../../models/meal_reminders.dart';
import '../../services/food_store.dart';
import '../../services/notification_service.dart';
import '../../services/widget_service.dart';
import '../../utils/meal_time.dart';
import '../../utils/reminder_plan.dart';

/// What the screen around the sections does unseen, on a phone and on the Mac
/// alike: it notices a new day, keeps the reminders planned and answers the
/// home screen widget and the reminders with [openLog].
mixin DayKeeper<T extends StatefulWidget> on State<T> {
  /// The app often stays open overnight: coming back to it must show the new
  /// day, not yesterday's food as today's.
  late final AppLifecycleListener _lifecycle;

  /// The same for an app that is open at midnight.
  Timer? _midnight;

  /// The home screen widget's "log food" button and the meal reminders.
  late final VoidCallback _stopWidgetTaps;
  late final VoidCallback _stopReminderTaps;

  /// What the reminders are planned from, and in which language.
  late final FoodStore _store;
  String? _language;

  /// Opens the food list for [meal], on [day] or today.
  void openLog(MealType meal, {DateTime? day});

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _checkDay);
    _awaitMidnight();
    _stopWidgetTaps = WidgetService.instance.listen(
      () => openLog(mealForTime(DateTime.now())),
    );
    _stopReminderTaps = NotificationService.instance.listen(
      (r) => openLog(r.meal, day: r.at),
    );
    _store = context.read<FoodStore>()..addListener(_planReminders);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = context.l10n.localeName;
    if (language == _language) return;
    _language = language;
    _planReminders();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _lifecycle.dispose();
    _stopWidgetTaps();
    _stopReminderTaps();
    _store.removeListener(_planReminders);
    super.dispose();
  }

  void _checkDay() {
    _store.checkNewDay();
    _planReminders();
    _awaitMidnight();
  }

  /// After every change to the diary: a meal that is in it needs no reminder.
  void _planReminders() {
    if (!_store.plansReminders || !mounted) return;
    final fast = _store.runningFast;
    final now = DateTime.now();
    unawaited(
      NotificationService.instance.plan(
        context.l10n,
        meals: planMealReminders(
          _store.mealReminders ?? MealReminders(),
          now: now,
          logged: _store.todayEntries,
          fast: fast,
        ),
        daily: [
          if (_store.reminderEnabled)
            ...planDailyReminder(
              (hour: _store.reminderHour, minute: _store.reminderMinute),
              now: now,
              logged: _store.todayEntries,
            ),
        ],
        fast: _store.fasting.notify ? fast : null,
      ),
    );
  }

  void _awaitMidnight() {
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1, 0, 0, 1);
    _midnight?.cancel();
    _midnight = Timer(next.difference(now), _checkDay);
  }
}
