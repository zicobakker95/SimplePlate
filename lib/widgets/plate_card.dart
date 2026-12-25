import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../ui/kit.dart';

/// The hero card: the plate ring with the day's calories, then the three
/// macro rings. Sprout sits on the rim and reacts to the day.
class PlateCard extends StatelessWidget {
  const PlateCard({
    super.key,
    required this.consumed,
    required this.burned,
    required this.goal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.proteinGoal,
    required this.carbsGoal,
    required this.fatGoal,
    required this.entryCount,
  });

  final double consumed, burned, protein, carbs, fat;
  final int goal, proteinGoal, carbsGoal, fatGoal, entryCount;

  /// Inside the window of a good day: neither far under the goal nor over it.
  static bool onTarget(double net, int goal) =>
      goal > 0 && net >= goal * 0.85 && net <= goal * 1.1;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final l10n = context.l10n;
    // Clamp net to zero so a big burn day never shows a negative count.
    final net = (consumed - burned).clamp(0.0, double.infinity);
    final pct = goal > 0 ? net / goal : 0.0;
    final remaining = (goal - net).clamp(0, double.infinity);
    final over = net > goal;
    final reached = onTarget(net, goal);
    final width = MediaQuery.sizeOf(context).width;
    final ringSize = (width * 0.56).clamp(180.0, 240.0);
    // On a wide window (the unfolded Duo, an iPad) the macros sit beside the
    // ring instead of under it. A Flex either way, so folding never rebuilds
    // the rings or replays their counts.
    final wide = widthBandOf(context) != WidthBand.phone;

    final mood = entryCount == 0
        ? SproutMood.sleepy
        : reached
        ? SproutMood.celebrate
        : SproutMood.happy;

    return PtCard(
      radius: Pt.rLg,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      child: Flex(
        direction: wide ? Axis.horizontal : Axis.vertical,
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Semantics(
                label:
                    '${net.round()} ${burned > 0 ? l10n.netKcal : l10n.kcalEaten}, '
                    '${over ? l10n.kcalOver((net - goal).round()) : l10n.kcalLeft(remaining.round())}',
                excludeSemantics: true,
                child: PlateRing(
                  value: pct,
                  over: over,
                  size: ringSize,
                  stroke: ringSize * 0.075,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedCount(
                        value: net,
                        style: PtText.number(ringSize * 0.19, color: p.text),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        burned > 0 ? l10n.netKcal : l10n.kcalEaten,
                        style: PtText.tiny(color: p.textMuted),
                      ),
                      const SizedBox(height: 6),
                      AnimatedSwitcher(
                        duration: Pt.base,
                        child: Container(
                          key: ValueKey(over),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: over ? p.dangerSoft : p.freshSoft,
                            borderRadius: BorderRadius.circular(Pt.rPill),
                          ),
                          child: Text(
                            over
                                ? l10n.kcalOver((net - goal).round())
                                : l10n.kcalLeft(remaining.round()),
                            style: PtText.tiny(
                              color: over ? p.dangerInk : p.primary,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      if (burned > 0) ...[
                        const SizedBox(height: 4),
                        Text(
                          l10n.kcalBurnedLine(burned.round()),
                          style: PtText.tiny(color: p.carbsInk),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              // Asleep in the empty state below instead.
              if (entryCount > 0)
                Positioned(
                  right: -4,
                  top: -6,
                  child: Sprout(mood: mood, size: 52, pulse: entryCount),
                ),
            ],
          ),
          SizedBox(width: wide ? 20 : 0, height: wide ? 0 : 20),
          Flexible(
            flex: wide ? 1 : 0,
            child: Row(
              children: [
                Expanded(
                  child: MacroBowl(
                    label: l10n.macroProtein,
                    value: protein,
                    goal: proteinGoal,
                    color: p.protein,
                    ink: p.proteinInk,
                  ),
                ),
                Expanded(
                  child: MacroBowl(
                    label: l10n.macroCarbs,
                    value: carbs,
                    goal: carbsGoal,
                    color: p.carbs,
                    ink: p.carbsInk,
                  ),
                ),
                Expanded(
                  child: MacroBowl(
                    label: l10n.macroFat,
                    value: fat,
                    goal: fatGoal,
                    color: p.fat,
                    ink: p.fatInk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One macro of the day: how much of its goal is eaten, as a small ring.
class MacroBowl extends StatelessWidget {
  const MacroBowl({
    super.key,
    required this.label,
    required this.value,
    required this.goal,
    required this.color,
    required this.ink,
  });

  final String label;
  final double value;
  final int goal;
  final Color color;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
      label: '$label ${value.round()} / ${goal}g',
      excludeSemantics: true,
      child: Column(
        children: [
          MacroRing(
            value: goal > 0 ? value / goal : 0,
            color: color,
            size: 62,
            stroke: 7,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AnimatedCount(
                  value: value,
                  format: (v) => '${v.round()}g',
                  style: PtText.number(14, color: p.text),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PtText.small(color: ink, weight: FontWeight.w700),
          ),
          Text('/ ${goal}g', style: PtText.tiny(color: p.textMuted)),
        ],
      ),
    );
  }
}
