import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../platform_caps.dart';
import '../services/backup.dart';
import '../services/food_store.dart';
import '../services/notification_service.dart';
import '../ui/kit.dart';
import '../ui/theme/appearance.dart';

/// Stands in for the system's file picker in tests: the text of the chosen
/// file, or null when none was chosen.
@visibleForTesting
Future<String?> Function()? debugPickBackup;

/// Lets the user choose a backup, shows what it would add and restores it
/// when they agree. Returns what was restored, or null when nothing was.
Future<Backup?> restoreBackup(BuildContext context) async {
  final l10n = context.l10n;
  final store = context.read<FoodStore>();
  final appearance = context.read<AppearanceController>();

  final Backup backup;
  try {
    final text = await (debugPickBackup ?? _pickFile)();
    if (text == null) return null;
    backup = Backup.decode(text);
  } catch (e) {
    debugPrint('[backup] cannot be read: $e');
    if (!context.mounted) return null;
    final tooNew = e is BackupException && e.problem == BackupProblem.tooNew;
    showPtToast(
      context,
      tooNew ? l10n.restoreTooNew : l10n.restoreNotABackup,
      icon: Icons.error_outline_rounded,
      tone: PtToastTone.warning,
      duration: const Duration(seconds: 5),
    );
    return null;
  }
  if (!context.mounted) return null;

  final chosen = await showPtSheet<Backup>(
    context,
    title: l10n.restoreTitle,
    subtitle: switch (backup.createdAt) {
      final made? => l10n.restoreMadeOn(
        DateFormat.yMMMMd(dateLocaleOf(context)).format(made),
      ),
      null => null,
    },
    builder: (_) => _RestoreSheet(backup: backup, phone: store.backup()),
  );
  if (chosen == null) return null;

  await store.restore(chosen);
  appearance.reload();
  if (chosen.settings case final settings?
      when (settings.reminder != null ||
              settings.mealReminders != null ||
              settings.fasting != null) &&
          context.mounted) {
    await _applyReminders(context, store);
  }
  if (context.mounted) {
    showPtToast(
      context,
      l10n.restoreDone,
      icon: Icons.check_circle_rounded,
      tone: PtToastTone.success,
    );
  }
  return chosen;
}

/// Whether [restored] had reminders that [store] could not switch on, because
/// notifications are not allowed here.
bool remindersRefused(Backup restored, FoodStore store) {
  final wanted = restored.settings;
  final meals = store.mealReminders?.on ?? const [];
  return (wanted?.reminder?.enabled ?? false) && !store.reminderEnabled ||
      (wanted?.mealReminders?.on.isNotEmpty ?? false) && meals.isEmpty;
}

Future<String?> _pickFile() async {
  final file = await openFile(
    acceptedTypeGroups: const [
      XTypeGroup(
        // A mail or cloud app on Android may not know what a .json file is.
        mimeTypes: [
          'application/json',
          'text/plain',
          'application/octet-stream',
        ],
        uniformTypeIdentifiers: ['public.json'],
      ),
    ],
  );
  return file?.readAsString();
}

/// The home screen plans the reminders that came with the backup. The
/// permission belongs to the phone, so that is asked again.
Future<void> _applyReminders(BuildContext context, FoodStore store) async {
  final (hour, minute) = (store.reminderHour, store.reminderMinute);
  final meals = store.mealReminders;
  final fasting = store.fasting;
  final any =
      store.reminderEnabled ||
      (meals?.on.isNotEmpty ?? false) ||
      fasting.notify;
  try {
    if (any &&
        !await NotificationService.instance.requestPermissions(context)) {
      // A reminder that can never be shown must not look switched on.
      await store.setReminder(enabled: false, hour: hour, minute: minute);
      if (meals != null) await store.setMealReminders(meals.silent);
      if (fasting.notify) {
        await store.setFasting(fasting.copyWith(notify: false));
      }
    }
  } catch (e) {
    debugPrint('[backup] reminder failed: $e');
  }
}

/// What a backup would add to this phone. Pops with what to restore.
class _RestoreSheet extends StatefulWidget {
  const _RestoreSheet({required this.backup, required this.phone});

  final Backup backup;
  final Backup phone;

  @override
  State<_RestoreSheet> createState() => _RestoreSheetState();
}

class _RestoreSheetState extends State<_RestoreSheet> {
  late final Backup _added = widget.backup.newFor(widget.phone);
  bool _withSettings = true;

  double get _badge => Pt.desk(40, 32);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final all = widget.backup;
    final number = NumberFormat.decimalPattern(dateLocaleOf(context));
    final rows = [
      for (final (icon, color, title, total, added) in [
        (
          Icons.restaurant_rounded,
          p.primary,
          l10n.restoreDiary,
          all.entries.length,
          _added.entries.length,
        ),
        (
          Icons.monitor_weight_outlined,
          p.protein,
          l10n.bodyWeight,
          all.weightLog.length,
          _added.weightLog.length,
        ),
        (
          Icons.directions_run_rounded,
          p.carbs,
          l10n.activity,
          all.activities.length,
          _added.activities.length,
        ),
        (
          Icons.egg_alt_outlined,
          p.fresh,
          l10n.tabMyFoods,
          all.customFoods.length,
          _added.customFoods.length,
        ),
        (
          Icons.menu_book_rounded,
          p.fat,
          l10n.tabRecipes,
          all.recipes.length,
          _added.recipes.length,
        ),
        (
          Icons.timelapse_rounded,
          p.water,
          l10n.fastingTitle,
          all.fasts.length,
          _added.fasts.length,
        ),
        (
          Icons.star_rounded,
          p.honey,
          l10n.restoreFavourites,
          all.favourites.length,
          _added.favourites.length,
        ),
      ])
        if (total > 0)
          PtTile(
            leading: IconBadge(icon, color: color, size: _badge),
            title: title,
            titleMaxLines: 3,
            padding: PlatformCaps.desktop
                ? const EdgeInsets.symmetric(horizontal: 16, vertical: 4)
                : null,
            trailing: added > 0
                ? Text(
                    '+${number.format(added)}',
                    style: PtText.headline(color: p.text),
                  )
                : Icon(
                    Icons.check_circle_rounded,
                    color: p.fresh,
                    semanticLabel: l10n.restoreHere,
                  ),
          ),
    ];
    final settings = all.settings != null && _withSettings;
    final useful = !_added.isEmpty || settings;
    final restore = PtButton(
      key: const Key('restore_confirm'),
      label: l10n.restoreButton,
      icon: Icons.settings_backup_restore_rounded,
      expand: true,
      onPressed: useful
          ? () => Navigator.of(
              context,
            ).pop(all.newFor(widget.phone, settings: settings))
          : null,
    );
    final cancel = PtButton(
      label: l10n.cancel,
      tone: PlatformCaps.desktop ? PtButtonTone.outline : PtButtonTone.ghost,
      expand: true,
      onPressed: () => Navigator.of(context).pop(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (rows.isNotEmpty) ...[
          PtCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            color: PlatformCaps.desktop ? p.surfaceAlt : null,
            shadow: !PlatformCaps.desktop,
            child: Column(children: rows),
          ),
          const SizedBox(height: 10),
        ],
        if (all.settings != null) ...[
          PtCard(
            padding: EdgeInsets.zero,
            color: PlatformCaps.desktop ? p.surfaceAlt : null,
            shadow: !PlatformCaps.desktop,
            child: PtSwitchTile(
              value: _withSettings,
              onChanged: (v) => setState(() => _withSettings = v),
              leading: IconBadge(
                Icons.tune_rounded,
                color: p.water,
                size: _badge,
              ),
              title: l10n.restoreSettings,
              subtitle: l10n.restoreSettingsSub,
            ),
          ),
          const SizedBox(height: 10),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
          child: Text(
            _added.isEmpty && rows.isNotEmpty
                ? l10n.restoreAllHere
                : l10n.restoreNote,
            style: PtText.small(color: p.textMuted),
          ),
        ),
        if (all.unreadable > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              l10n.restoreUnreadable(all.unreadable),
              style: PtText.small(color: p.text, weight: FontWeight.w600),
            ),
          ),
        SizedBox(height: Pt.desk(18, 14)),
        if (PlatformCaps.desktop)
          Row(
            children: [
              Expanded(child: cancel),
              const SizedBox(width: 12),
              Expanded(child: restore),
            ],
          )
        else ...[
          restore,
          const SizedBox(height: 6),
          cancel,
        ],
      ],
    );
  }
}
