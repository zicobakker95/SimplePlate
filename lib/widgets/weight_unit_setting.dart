import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../services/food_store.dart';
import '../ui/kit.dart';
import '../utils/weight_math.dart';

/// Kilograms or pounds.
class WeightUnitSetting extends StatelessWidget {
  const WeightUnitSetting({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    return PtCard(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, box) {
          // On a narrow phone with large text the words need the width; the
          // switch goes under them.
          final beside =
              box.maxWidth >= MediaQuery.textScalerOf(context).scale(300);
          const units = WeightUnitSwitch();
          return PtTile(
            leading: IconBadge(
              Icons.straighten_rounded,
              color: p.primary,
              size: 40,
            ),
            title: l10n.weightUnitTitle,
            titleStyle: PtText.tile(
              color: p.text,
            ).copyWith(fontWeight: FontWeight.w600),
            subtitle: l10n.weightUnitSub,
            subtitleMaxLines: 6,
            trailing: beside ? units : null,
            below: beside ? null : units,
          );
        },
      ),
    );
  }
}

/// Only the switch.
class WeightUnitSwitch extends StatelessWidget {
  const WeightUnitSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FoodStore>();
    return SizedBox(
      width: 112,
      child: PtSegmented<WeightUnit>(
        compact: true,
        segments: [for (final u in WeightUnit.values) PtSegment(u, u.symbol)],
        selected: store.weightUnit,
        onChanged: store.setWeightUnit,
      ),
    );
  }
}
