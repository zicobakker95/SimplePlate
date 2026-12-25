import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/fast.dart';
import '../services/food_store.dart';
import '../services/notification_service.dart';
import '../ui/kit.dart';
import 'fasting_sheet.dart';

/// Turns the fasting timer on and off, with its goal.
class FastingSetting extends StatefulWidget {
  const FastingSetting({super.key});

  @override
  State<FastingSetting> createState() => _FastingSettingState();
}

class _FastingSettingState extends State<FastingSetting> {
  /// The phone doesn't let the app show notifications.
  bool _refused = false;

  Future<void> _show(bool enabled) async {
    final store = context.read<FoodStore>();
    if (enabled) {
      final l10n = context.l10n;
      final sure = await showPtConfirm(
        context,
        title: l10n.fastingNoteTitle,
        // The age as well: without a profile nothing else says it.
        body: '${l10n.fastingForAdults}\n\n${l10n.fastingNote}',
        confirmLabel: l10n.fastingTurnOn,
        cancelLabel: l10n.cancel,
        icon: Icons.health_and_safety_outlined,
      );
      if (sure != true) return;
    }
    await store.setFasting(store.fasting.copyWith(enabled: enabled));
  }

  Future<void> _notify(bool notify) async {
    final store = context.read<FoodStore>();
    if (notify) {
      final granted = await NotificationService.instance.requestPermissions(
        context,
      );
      if (!mounted) return;
      setState(() => _refused = !granted);
      if (!granted) return;
    }
    await store.setFasting(store.fasting.copyWith(notify: notify));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FoodStore>();
    final l10n = context.l10n;
    final p = context.pal;
    final fasting = store.fasting;
    final badge = IconBadge(
      Icons.timelapse_rounded,
      color: p.protein,
      size: 40,
    );
    final block = store.fastingBlock;
    if (block != null) {
      return PtCard(
        child: Row(
          children: [
            badge,
            const SizedBox(width: 12),
            Expanded(
              child: Text(switch (block) {
                FastingBlock.minor => l10n.fastingForAdults,
                FastingBlock.underweight => l10n.fastingUnderweight,
              }, style: PtText.body(color: p.textMuted)),
            ),
          ],
        ),
      );
    }
    return PtCard(
      padding: EdgeInsets.zero,
      child: AnimatedSize(
        duration: context.reduceMotion ? Duration.zero : Pt.base,
        curve: Pt.ease,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PtSwitchTile(
              value: fasting.enabled,
              leading: badge,
              onChanged: _show,
              title: l10n.fastingShow,
              subtitle: l10n.fastingShowSub,
            ),
            if (fasting.enabled) ...[
              const PtDivider(indent: 0),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.goalLabel,
                      style: PtText.label(color: p.textMuted),
                    ),
                    const SizedBox(height: 8),
                    const FastGoalPicker(),
                  ],
                ),
              ),
              const PtDivider(indent: 0),
              PtSwitchTile(
                value: fasting.notify,
                onChanged: _notify,
                title: l10n.fastingNotify,
              ),
              if (_refused)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.reminderPermissionDenied,
                        style: PtText.small(color: p.dangerInk),
                      ),
                      const SizedBox(height: 10),
                      PtButton(
                        label: l10n.openSettings,
                        icon: Icons.settings_rounded,
                        tone: PtButtonTone.soft,
                        onPressed: () => AppSettings.openAppSettings(
                          type: AppSettingsType.notification,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
