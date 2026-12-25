import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../services/food_store.dart';
import '../services/notification_service.dart';
import '../ui/kit.dart';
import '../utils/system_settings.dart';
import 'meal_reminders_sheet.dart';
import 'time_tile.dart';

/// Notification permission is denied: say so, and offer the system settings,
/// the only place it can be turned back on.
void showNotificationsOffHint(BuildContext context) {
  final l10n = context.l10n;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.notificationsOff),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: l10n.openNotifications,
          onPressed: openNotificationSettings,
        ),
      ),
    );
}

/// The daily reminder with its time, and the way to those for a meal.
class ReminderSetting extends StatelessWidget {
  const ReminderSetting({super.key});

  Future<void> _switch(BuildContext context, bool enabled) async {
    final store = context.read<FoodStore>();
    if (enabled) {
      final granted = await NotificationService.instance.requestPermissions(
        context,
      );
      if (!granted) {
        // A reminder that can never be shown must not look switched on.
        if (context.mounted) showNotificationsOffHint(context);
        return;
      }
    }
    // The home screen plans it.
    await store.setReminder(
      enabled: enabled,
      hour: store.reminderHour,
      minute: store.reminderMinute,
    );
  }

  Future<void> _pickTime(BuildContext context, TimeOfDay from) async {
    final store = context.read<FoodStore>();
    final picked = await pickTime(context, from);
    if (picked == null) return;
    await store.setReminder(
      enabled: store.reminderEnabled,
      hour: picked.hour,
      minute: picked.minute,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FoodStore>();
    final l10n = context.l10n;
    final p = context.pal;
    final time = TimeOfDay(
      hour: store.reminderHour,
      minute: store.reminderMinute,
    );
    return PtCard(
      padding: EdgeInsets.zero,
      child: AnimatedSize(
        duration: Pt.base,
        curve: Pt.ease,
        alignment: Alignment.topCenter,
        child: Column(
          children: [
            PtSwitchTile(
              value: store.reminderEnabled,
              onChanged: (v) => _switch(context, v),
              leading: IconBadge(
                Icons.notifications_active_rounded,
                color: p.honey,
                size: 40,
              ),
              title: l10n.reminderEnable,
              subtitle: l10n.reminderEnableSub,
            ),
            if (store.reminderEnabled) ...[
              const PtDivider(indent: 0),
              TimeTile(
                title: l10n.reminderTimeLabel,
                time: time,
                onTap: () => _pickTime(context, time),
              ),
            ],
            const PtDivider(indent: 0),
            const MealRemindersTile(),
          ],
        ),
      ),
    );
  }
}
