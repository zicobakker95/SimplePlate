import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/food_entry.dart';
import '../models/meal_reminders.dart';
import '../services/food_store.dart';
import '../services/notification_service.dart';
import '../ui/kit.dart';
import 'time_tile.dart';

/// Opens the sheet with a switch and a time for every meal.
Future<void> showMealRemindersSheet(BuildContext context) => showPtSheet<void>(
  context,
  title: context.l10n.mealRemindersTitle,
  subtitle: context.l10n.mealRemindersSub,
  builder: (_) => const _MealReminders(),
);

/// The row in the settings that opens it, with the reminders that are on.
class MealRemindersTile extends StatelessWidget {
  const MealRemindersTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final reminders = context.select((FoodStore s) => s.mealReminders);
    final on = reminders?.on ?? const <MealType>[];
    return PtTile(
      leading: IconBadge(Icons.restaurant_rounded, color: p.fresh, size: 40),
      title: l10n.mealRemindersTitle,
      subtitle: on.isEmpty
          ? l10n.mealRemindersSub
          : [
              for (final meal in on)
                '${meal.localizedLabel(l10n)} '
                    '${reminders![meal].time.format(context)}',
            ].join(' · '),
      subtitleMaxLines: 4,
      trailing: Icon(Icons.chevron_right_rounded, color: p.textFaint),
      onTap: () => showMealRemindersSheet(context),
    );
  }
}

extension on MealReminder {
  TimeOfDay get time => TimeOfDay(hour: hour, minute: minute);
}

class _MealReminders extends StatefulWidget {
  const _MealReminders();

  @override
  State<_MealReminders> createState() => _MealRemindersState();
}

class _MealRemindersState extends State<_MealReminders> {
  /// The phone doesn't let the app show notifications.
  bool _refused = false;

  Future<void> _switch(MealType meal, bool enabled) async {
    final store = context.read<FoodStore>();
    if (enabled) {
      final granted = await NotificationService.instance.requestPermissions(
        context,
      );
      if (!mounted) return;
      setState(() => _refused = !granted);
      if (!granted) return;
    }
    await store.setMealReminders(
      (store.mealReminders ?? MealReminders()).change(meal, enabled: enabled),
    );
  }

  Future<void> _pickTime(MealType meal, TimeOfDay from) async {
    final store = context.read<FoodStore>();
    final picked = await showTimePicker(context: context, initialTime: from);
    if (picked == null) return;
    await store.setMealReminders(
      (store.mealReminders ?? MealReminders()).change(
        meal,
        time: (hour: picked.hour, minute: picked.minute),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final reminders =
        context.watch<FoodStore>().mealReminders ?? MealReminders();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final meal in MealReminders.meals) ...[
          PtCard(
            color: p.surfaceAlt,
            shadow: false,
            padding: EdgeInsets.zero,
            child: AnimatedSize(
              duration: context.reduceMotion ? Duration.zero : Pt.base,
              curve: Pt.ease,
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  PtSwitchTile(
                    title: meal.localizedLabel(l10n),
                    value: reminders[meal].enabled,
                    onChanged: (v) => _switch(meal, v),
                  ),
                  if (reminders[meal].enabled) ...[
                    const PtDivider(indent: 0),
                    TimeTile(
                      title: l10n.reminderTimeLabel,
                      semanticLabel: l10n.mealReminderTime(
                        meal.localizedLabel(l10n),
                      ),
                      time: reminders[meal].time,
                      onTap: () => _pickTime(meal, reminders[meal].time),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 4),
        if (_refused) ...[
          Text(
            l10n.reminderPermissionDenied,
            style: PtText.small(color: p.dangerInk),
          ),
          const SizedBox(height: 10),
          PtButton(
            label: l10n.openSettings,
            icon: Icons.settings_rounded,
            tone: PtButtonTone.soft,
            onPressed: () =>
                AppSettings.openAppSettings(type: AppSettingsType.notification),
          ),
        ] else
          Text(l10n.mealRemindersNote, style: PtText.small(color: p.textMuted)),
      ],
    );
  }
}
