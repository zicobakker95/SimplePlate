import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/fast.dart';
import '../services/food_store.dart';
import '../ui/kit.dart';
import 'fasting_sheet.dart';

/// The fasting timer on the home screen. A tap opens the times and the last
/// fasts.
class FastingCard extends StatefulWidget {
  const FastingCard({super.key});

  @override
  State<FastingCard> createState() => _FastingCardState();
}

class _FastingCardState extends State<FastingCard> {
  /// Only the minutes are shown, so this is often enough.
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(
      const Duration(seconds: 15),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  Future<void> _endEarlier(Fast fast) async {
    final end = await pickFastEnd(
      context,
      fast,
      onProblem: (text) {
        if (!mounted) return;
        showPtToast(
          context,
          text,
          icon: Icons.error_outline_rounded,
          tone: PtToastTone.warning,
        );
      },
    );
    if (end != null && mounted) await endFast(context, end);
  }

  /// For somebody who no longer knows when it ended.
  Future<void> _throwAway(Fast fast) async {
    final store = context.read<FoodStore>();
    final l10n = context.l10n;
    await store.deleteFast(fast);
    if (!mounted) return;
    showPtToast(
      context,
      l10n.fastDeleted,
      icon: Icons.delete_outline_rounded,
      actionLabel: l10n.undo,
      onAction: () => store.resumeFast(fast),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FoodStore>();
    final l10n = context.l10n;
    final p = context.pal;
    final now = DateTime.now();
    final fast = store.runningFast;
    final eaten = store.eatenDuringFast;
    final forgotten = fast != null && fast.isForgottenAt(now);
    final reached = fast != null && fast.reachedGoalAt(now);
    final note = PtText.small(color: p.textMuted);

    return PtCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      onTap: () => showFastingSheet(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(Icons.timelapse_rounded, color: p.protein, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.fastingTitle,
                  style: PtText.headline(color: p.text).copyWith(fontSize: 16),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: p.textFaint),
            ],
          ),
          const SizedBox(height: 10),
          if (fast == null) ...[
            Text(switch (store.pastFasts.firstOrNull) {
              final last? => l10n.fastLast(l10n.lengthOf(last.lengthAt(now))),
              null => l10n.fastingSub,
            }, style: note),
            const SizedBox(height: 12),
            PtButton(
              label: l10n.fastStart,
              icon: Icons.play_arrow_rounded,
              tone: PtButtonTone.soft,
              haptic: true,
              onPressed: () => store.startFast(now),
            ),
          ] else if (forgotten) ...[
            Text(
              l10n.fastForgotten(
                '${weekdayAndDate(dateLocaleOf(context)).format(fast.start)}, '
                '${clockTime(context, fast.start)}',
              ),
              style: PtText.body(color: p.text),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                PtButton(
                  label: l10n.fastEnd,
                  icon: Icons.restaurant_rounded,
                  tone: PtButtonTone.soft,
                  onPressed: () => _endEarlier(fast),
                ),
                PtButton(
                  label: l10n.delete,
                  tone: PtButtonTone.ghost,
                  onPressed: () => _throwAway(fast),
                ),
              ],
            ),
          ] else ...[
            Text(
              l10n.lengthOf(fast.lengthAt(now)),
              style: PtText.number(26, color: p.text),
            ),
            const SizedBox(height: 8),
            FillBar(
              value: fast.lengthAt(now).inMinutes / (fast.goalHours * 60),
              color: reached ? p.fresh : p.protein,
            ),
            const SizedBox(height: 8),
            Text(
              reached
                  ? l10n.fastReached(l10n.fastHours(fast.goalHours))
                  : l10n.fastUntil(
                      l10n.fastHours(fast.goalHours),
                      clockTime(context, fast.goalAt),
                    ),
              style: note,
            ),
            const SizedBox(height: 12),
            if (eaten == null)
              PtButton(
                label: l10n.fastEnd,
                icon: Icons.restaurant_rounded,
                tone: PtButtonTone.soft,
                haptic: true,
                onPressed: () => endFast(context, DateTime.now()),
              )
            else ...[
              Text(
                l10n.fastFood(clockTime(context, eaten)),
                style: PtText.body(color: p.text),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  PtButton(
                    label: l10n.fastEndAt(clockTime(context, eaten)),
                    icon: Icons.restaurant_rounded,
                    tone: PtButtonTone.soft,
                    onPressed: () => endFast(context, eaten),
                  ),
                  PtButton(
                    label: l10n.fastGoOn,
                    tone: PtButtonTone.ghost,
                    onPressed: store.goOnFasting,
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
