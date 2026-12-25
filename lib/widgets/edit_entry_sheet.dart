import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/food_entry.dart';
import '../models/serving_unit.dart';
import '../platform_caps.dart';
import '../services/food_store.dart';
import '../ui/kit.dart';
import 'amount_editor.dart';
import 'nutrient_facts.dart';

/// Bottom sheet for correcting an existing [FoodEntry]: how much it was, and
/// which meal it belongs to.
///
/// Shared by the Today screen and the history day sheet so editing behaves
/// identically wherever the user finds the entry.
Future<void> showEditEntrySheet(BuildContext context, FoodEntry entry) {
  return showPtSheet<void>(
    context,
    width: 520,
    builder: (_) => _EditEntrySheet(entry: entry),
  );
}

/// Confirmation dialog shown before an entry is removed.
Future<bool?> confirmDeleteEntry(BuildContext context, FoodEntry entry) {
  final l10n = context.l10n;
  return showPtConfirm(
    context,
    title: l10n.deleteEntryTitle,
    body: l10n.deleteEntryBody(entry.foodName, entry.meal.localizedLabel(l10n)),
    confirmLabel: l10n.delete,
    cancelLabel: l10n.cancel,
    icon: Icons.delete_outline_rounded,
    destructive: true,
  );
}

class _EditEntrySheet extends StatefulWidget {
  const _EditEntrySheet({required this.entry});
  final FoodEntry entry;

  @override
  State<_EditEntrySheet> createState() => _EditEntrySheetState();
}

class _EditEntrySheetState extends State<_EditEntrySheet> {
  late FoodAmount? _amount = widget.entry.amount;
  late MealType _meal = widget.entry.meal;

  /// Grams, servings when the food has them, and whatever unit the entry was
  /// logged in. The full list belongs on the log screen.
  List<ServingUnit> get _units => [
    for (final u in ServingUnitData.forServingSize(
      widget.entry.servingSizeGrams,
    ))
      if (u == ServingUnit.serving ||
          u == ServingUnit.grams ||
          u == widget.entry.unit)
        u,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final e = widget.entry;
    final amount = _amount;
    final grams = amount?.gramsFor(e.servingSizeGrams) ?? e.servingGrams;
    final factor = grams / 100;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: Pt.desk(46, 40),
              height: Pt.desk(46, 40),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.sunken,
                shape: BoxShape.circle,
              ),
              child: Text(_meal.emoji, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.foodName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: PtText.headline(color: p.text),
                  ),
                  if (e.foodBrand.isNotEmpty)
                    Text(e.foodBrand, style: PtText.small(color: p.textMuted)),
                ],
              ),
            ),
            // The cross of the dialog.
            if (PlatformCaps.desktop) const SizedBox(width: 40),
          ],
        ),
        const SizedBox(height: 18),
        // The size snapshotted on the entry, not the food's, so an old entry
        // keeps its own meaning.
        AmountEditor(
          initial: e.amount,
          servingSizeGrams: e.servingSizeGrams,
          units: _units,
          autofocus: true,
          onChanged: (a) => setState(() => _amount = a),
        ),
        const SizedBox(height: 16),
        // Live preview of what this serving works out to.
        NutrientRow(
          calories: e.caloriesPer100 * factor,
          protein: e.proteinPer100 * factor,
          carbs: e.carbsPer100 * factor,
          fat: e.fatPer100 * factor,
        ),
        FoodFactsCard(facts: e.facts, grams: grams, onSheet: true),
        const SizedBox(height: 16),
        // Logged to the wrong meal: one tap moves it.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in MealType.values)
              PtChoiceChip(
                label: m.localizedLabel(l10n),
                leading: m.emoji,
                selected: _meal == m,
                onTap: () => setState(() => _meal = m),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: PtButton(
                label: l10n.cancel,
                tone: PtButtonTone.outline,
                expand: true,
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PtButton(
                label: l10n.update,
                expand: true,
                haptic: true,
                onPressed: amount == null
                    ? null
                    : () {
                        context.read<FoodStore>().updateEntryServing(
                          e.id,
                          grams,
                          unit: amount.unit,
                          meal: _meal,
                        );
                        Navigator.pop(context);
                      },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Calories + the three macros as four soft tiles; numbers count as they
/// change. Used wherever a serving is previewed.
class NutrientRow extends StatelessWidget {
  const NutrientRow({
    super.key,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  final double calories, protein, carbs, fat;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final l10n = context.l10n;
    final locale = dateLocaleOf(context);
    Widget tile(
      String label,
      double v,
      String unit,
      Color color,
      Color ink, {
      bool decimals = true,
    }) {
      String text(double x) =>
          decimals ? oneDecimal(x, locale) : x.round().toString();
      return Expanded(
        child: Semantics(
          label: '$label, ${text(v)} $unit',
          excludeSemantics: true,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: p.isDark ? 0.16 : 0.12),
              borderRadius: BorderRadius.circular(Pt.rSm),
            ),
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedCount(
                    value: v,
                    duration: const Duration(milliseconds: 350),
                    format: text,
                    style: PtText.number(18, color: ink),
                  ),
                ),
                Text(unit, style: PtText.tiny(color: p.textMuted)),
                const SizedBox(height: 2),
                WholeWords(
                  label,
                  maxLines: 1,
                  style: PtText.tiny(color: p.text, weight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        tile(
          l10n.macroCalories,
          calories,
          'kcal',
          p.fresh,
          p.primary,
          decimals: false,
        ),
        tile(l10n.macroProtein, protein, 'g', p.protein, p.proteinInk),
        tile(l10n.macroCarbs, carbs, 'g', p.carbs, p.carbsInk),
        tile(l10n.macroFat, fat, 'g', p.fat, p.fatInk),
      ],
    );
  }
}
