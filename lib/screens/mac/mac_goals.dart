import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../services/subscription_service.dart';
import '../../widgets/fasting_setting.dart';
import '../../widgets/water_setting.dart';
import '../../widgets/weight_card.dart';
import '../../widgets/weight_plan_card.dart';
import '../../widgets/weight_trend_card.dart';
import '../../widgets/weight_unit_setting.dart';
import '../goals/goals_screen.dart';
import 'mac_pane.dart';

/// What the day is measured against: the daily targets beside the weight, the
/// water and the fasting.
class MacGoals extends StatelessWidget {
  const MacGoals({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final targets = [
      MacGroupTitle(l10n.goalsDailyTargets, subtitle: l10n.goalsChooseHow),
      const DailyTargets(),
    ];
    final weight = [
      MacGroupTitle(l10n.bodyWeight, trailing: const WeightUnitSwitch()),
      const WeightCard(),
      const SizedBox(height: 12),
      const WeightPlanCard(),
    ];
    final habits = [
      MacGroupTitle(l10n.waterTrackingTitle),
      const WaterSetting(),
      const SizedBox(height: 22),
      MacGroupTitle(l10n.fastingTitle, subtitle: l10n.fastingSub),
      const FastingSetting(),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final room = box.maxWidth - 2 * macGutter(box.maxWidth);
        final gap = box.maxWidth < kMacNarrowPane ? 16.0 : 24.0;
        final wide = box.maxWidth >= kMacThreeColumns;
        final total = room.clamp(0.0, wide ? 1320.0 : 960.0);
        final first = wide
            ? (total * 0.36).clamp(400.0, 460.0)
            : (total - gap) / 2;
        final rest = wide ? (total - first - 2 * gap) / 2 : first;
        return MacPane(
          width: total,
          gap: gap,
          title: MacPaneTitle(l10n.navGoals),
          children: [
            ScrollColumn(width: first, gutter: gap / 2, children: targets),
            ScrollColumn(
              width: rest,
              gutter: gap / 2,
              children: [
                ...weight,
                if (wide)
                  const _Trend()
                else ...[
                  const SizedBox(height: 22),
                  ...habits,
                ],
              ],
            ),
            if (wide)
              ScrollColumn(width: rest, gutter: gap / 2, children: habits),
          ],
        );
      },
    );
  }
}

/// The trend behind the target weight, where there is room for it. History
/// is the place that says what Premium adds.
class _Trend extends StatelessWidget {
  const _Trend();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: SubscriptionService.instance,
    builder: (context, _) => SubscriptionService.instance.isPremium
        ? const Padding(
            padding: EdgeInsets.only(top: 12),
            child: WeightTrendCard(),
          )
        : const SizedBox.shrink(),
  );
}
