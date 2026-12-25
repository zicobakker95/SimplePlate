import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/fast.dart';
import '../services/food_store.dart';
import '../ui/kit.dart';
import 'time_tile.dart';

/// Opens the sheet with the goal, the times and the last fasts.
Future<void> showFastingSheet(BuildContext context) async {
  final end = await showPtSheet<DateTime>(
    context,
    title: context.l10n.fastingTitle,
    builder: (_) => const _FastingSheet(),
  );
  if (end != null && context.mounted) await endFast(context, end);
}

extension FastText on AppLocalizations {
  /// '14 h 20 min'.
  String lengthOf(Duration d) => fastLength(d.inHours, d.inMinutes % 60);
}

/// [at] as a time on the clock of the phone, with 12 or 24 hours.
String clockTime(BuildContext context, DateTime at) =>
    TimeOfDay.fromDateTime(at).format(context);

/// Ends the fast that is going on at [at], with a way back.
Future<void> endFast(BuildContext context, DateTime at) async {
  final store = context.read<FoodStore>();
  final l10n = context.l10n;
  final running = store.runningFast;
  if (running == null) return;
  final kept = await store.endFast(at);
  if (!context.mounted) return;
  showPtToast(
    context,
    kept == null
        ? l10n.fastTooShort
        : l10n.fastSaved(l10n.lengthOf(kept.lengthAt(at))),
    icon: kept == null ? Icons.timer_off_outlined : Icons.check_circle_rounded,
    tone: kept == null ? PtToastTone.neutral : PtToastTone.success,
    actionLabel: l10n.undo,
    onAction: () => store.resumeFast(running),
  );
}

/// Asks when somebody ate again after [running] began. Null when they don't
/// say, or when it can't be ([onProblem] says why).
Future<DateTime?> pickFastEnd(
  BuildContext context,
  Fast running, {
  required ValueChanged<String> onProblem,
}) async {
  final notYet = context.l10n.fastNotYet;
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.now(),
  );
  if (picked == null) return null;
  final at = Fast.nextTime(picked.hour, picked.minute, running.start);
  if (!at.isAfter(DateTime.now())) return at;
  onProblem(notYet);
  return null;
}

/// The goals to choose from.
class FastGoalPicker extends StatelessWidget {
  const FastGoalPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FoodStore>();
    final goal = store.runningFast?.goalHours ?? store.fasting.goalHours;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final hours in Fast.goals)
          PtChoiceChip(
            label: context.l10n.fastHours(hours),
            selected: hours == goal,
            onTap: () => store.setFastGoal(hours),
          ),
      ],
    );
  }
}

/// Pops with the end of the fast when somebody says it is over.
class _FastingSheet extends StatefulWidget {
  const _FastingSheet();

  @override
  State<_FastingSheet> createState() => _FastingSheetState();
}

class _FastingSheetState extends State<_FastingSheet> {
  /// Older ones are kept, but nobody scrolls through a year of them here.
  static const _shown = 14;

  /// Why the last chosen time can't be.
  String? _problem;

  /// Just deleted, and still easy to put back.
  Fast? _deleted;

  Future<void> _pickStart() async {
    final store = context.read<FoodStore>();
    final overlap = context.l10n.fastOverlap;
    final running = store.runningFast?.start;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(running ?? DateTime.now()),
    );
    if (picked == null) return;
    final now = DateTime.now();
    final started = await store.startFast(
      running == null
          ? Fast.lastTime(picked.hour, picked.minute, now)
          : Fast.closestTime(
              picked.hour,
              picked.minute,
              start: running,
              now: now,
            ),
    );
    if (mounted) setState(() => _problem = started ? null : overlap);
  }

  Future<void> _pickEnd(Fast running) async {
    final end = await pickFastEnd(
      context,
      running,
      onProblem: (text) {
        if (mounted) setState(() => _problem = text);
      },
    );
    if (end != null && mounted) Navigator.of(context).pop(end);
  }

  void _delete(Fast fast) {
    setState(() => _deleted = fast);
    context.read<FoodStore>().deleteFast(fast);
  }

  void _putBack(Fast fast) {
    setState(() => _deleted = null);
    context.read<FoodStore>().addFast(fast);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FoodStore>();
    final l10n = context.l10n;
    final p = context.pal;
    final running = store.runningFast;
    final day = weekdayAndDate(dateLocaleOf(context));
    final deleted = _deleted;
    // A deleted one keeps its place, with a way back.
    final past = [
      ...store.pastFasts,
      if (deleted != null && !store.pastFasts.contains(deleted)) deleted,
    ]..sort((a, b) => b.start.compareTo(a.start));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.goalLabel, style: PtText.label(color: p.textMuted)),
        const SizedBox(height: 8),
        const FastGoalPicker(),
        const SizedBox(height: 16),
        if (running != null) ...[
          PtCard(
            color: p.surfaceAlt,
            shadow: false,
            padding: EdgeInsets.zero,
            child: TimeTile(
              title: '${l10n.fastStarted} · ${day.format(running.start)}',
              time: TimeOfDay.fromDateTime(running.start),
              onTap: _pickStart,
            ),
          ),
          const SizedBox(height: 14),
          if (!running.isForgottenAt(DateTime.now())) ...[
            PtButton(
              label: l10n.fastEnd,
              icon: Icons.restaurant_rounded,
              expand: true,
              haptic: true,
              onPressed: () => Navigator.of(context).pop(DateTime.now()),
            ),
            const SizedBox(height: 6),
          ],
          PtButton(
            label: l10n.fastEndedEarlier,
            tone: PtButtonTone.ghost,
            expand: true,
            onPressed: () => _pickEnd(running),
          ),
        ] else if (store.showFasting) ...[
          PtButton(
            label: l10n.fastStart,
            icon: Icons.play_arrow_rounded,
            expand: true,
            haptic: true,
            onPressed: () {
              setState(() => _problem = null);
              store.startFast(DateTime.now());
            },
          ),
          const SizedBox(height: 6),
          PtButton(
            label: l10n.fastStartedEarlier,
            tone: PtButtonTone.ghost,
            expand: true,
            onPressed: _pickStart,
          ),
        ],
        if (_problem case final problem?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Semantics(
              liveRegion: true,
              child: Text(
                problem,
                textAlign: TextAlign.center,
                style: PtText.small(color: p.dangerInk),
              ),
            ),
          ),
        if (past.isNotEmpty) ...[
          const SizedBox(height: 14),
          PtSectionHeader(l10n.fastRecent),
          PtCard(
            color: p.surfaceAlt,
            shadow: false,
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final fast in past.take(_shown))
                  if (fast == deleted)
                    PtTile(
                      title: l10n.fastDeleted,
                      titleStyle: PtText.body(color: p.textMuted),
                      trailing: PtButton(
                        label: l10n.undo,
                        tone: PtButtonTone.ghost,
                        compact: true,
                        onPressed: () => _putBack(fast),
                      ),
                    )
                  else
                    _PastFast(
                      fast: fast,
                      day: day.format(fast.start),
                      onDelete: () => _delete(fast),
                    ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PastFast extends StatelessWidget {
  const _PastFast({
    required this.fast,
    required this.day,
    required this.onDelete,
  });

  final Fast fast;
  final String day;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final end = fast.end!;
    final reached = fast.reachedGoalAt(end);
    return PtTile(
      leading: Icon(
        reached ? Icons.check_circle_rounded : Icons.timelapse_rounded,
        color: reached ? p.fresh : p.textFaint,
        semanticLabel: reached ? l10n.goalHit : null,
      ),
      title: l10n.lengthOf(fast.lengthAt(end)),
      subtitle:
          '$day, ${clockTime(context, fast.start)} – '
          '${clockTime(context, end)}',
      trailing: PtIconButton(
        icon: Icons.close_rounded,
        tooltip: l10n.delete,
        background: Colors.transparent,
        color: p.textMuted,
        onPressed: onDelete,
      ),
    );
  }
}
