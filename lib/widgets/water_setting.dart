import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../services/food_store.dart';
import '../ui/kit.dart';

/// Turns the water card on Today on and off, with its goal.
class WaterSetting extends StatefulWidget {
  const WaterSetting({super.key});

  @override
  State<WaterSetting> createState() => _WaterSettingState();
}

class _WaterSettingState extends State<WaterSetting> {
  late final FoodStore _store = context.read<FoodStore>();
  late final _goal = TextEditingController(text: '$_shownGoal');

  /// The goal the field was filled with, or saved.
  late int _shownGoal = _store.waterGoal;

  @override
  void initState() {
    super.initState();
    _store.addListener(_showNewGoal);
  }

  @override
  void dispose() {
    _store.removeListener(_showNewGoal);
    _goal.dispose();
    super.dispose();
  }

  /// A restored backup brings its own goal.
  void _showNewGoal() {
    if (_store.waterGoal == _shownGoal) return;
    _shownGoal = _store.waterGoal;
    _goal.text = '$_shownGoal';
  }

  Future<void> _saveGoal(String typed) async {
    _shownGoal = (int.tryParse(typed) ?? 8).clamp(1, 30);
    await _store.setWaterSettings(
      enabled: _store.waterEnabled,
      goal: _shownGoal,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final enabled = context.select((FoodStore s) => s.waterEnabled);
    return PtCard(
      padding: EdgeInsets.zero,
      child: AnimatedSize(
        duration: Pt.base,
        curve: Pt.ease,
        alignment: Alignment.topCenter,
        child: Column(
          children: [
            PtSwitchTile(
              value: enabled,
              leading: IconBadge(
                Icons.water_drop_rounded,
                color: p.water,
                size: 40,
              ),
              onChanged: (v) =>
                  _store.setWaterSettings(enabled: v, goal: _store.waterGoal),
              title: l10n.waterShowTracker,
              subtitle: l10n.waterShowTrackerSub,
            ),
            if (enabled) ...[
              const PtDivider(indent: 0),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: TextField(
                  controller: _goal,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.waterDailyGoal,
                    suffixText: l10n.waterGlassesUnit,
                    prefixIcon: Icon(Icons.local_drink_rounded, color: p.water),
                  ),
                  onChanged: _saveGoal,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
