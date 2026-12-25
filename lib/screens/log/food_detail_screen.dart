import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/food_entry.dart';
import '../../models/food_item.dart';
import '../../models/serving_unit.dart';
import '../../services/ad_service.dart';
import '../../services/food_store.dart';
import '../../ui/kit.dart';
import '../../utils/meal_time.dart';
import '../../widgets/amount_editor.dart';
import '../../widgets/edit_entry_sheet.dart';

class FoodDetailScreen extends StatefulWidget {
  const FoodDetailScreen({
    super.key,
    required this.item,
    required this.defaultMeal,
    this.day,
  });
  final FoodItem item;
  final MealType defaultMeal;

  /// The day to log to; null means today.
  final DateTime? day;

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  late MealType _meal = widget.defaultMeal;
  late final FoodAmount _initial;

  /// Null while the field holds something that can't be logged.
  FoodAmount? _amount;
  bool _logging = false;

  @override
  void initState() {
    super.initState();
    _initial = context.read<FoodStore>().amountFor(widget.item);
    _amount = _initial;
  }

  /// The amount resolved to grams (macros always compute from grams).
  double get _grams => _amount?.gramsFor(widget.item.servingSizeGrams) ?? 0;

  double get _calories => widget.item.caloriesPer100 * _grams / 100;
  double get _protein => widget.item.proteinPer100 * _grams / 100;
  double get _carbs => widget.item.carbsPer100 * _grams / 100;
  double get _fat => widget.item.fatPer100 * _grams / 100;

  Future<void> _log() async {
    final amount = _amount;
    if (amount == null) return;
    setState(() => _logging = true);
    final store = context.read<FoodStore>();
    // Never ask for a review on the tap that opens an interstitial.
    await store.logFood(
      widget.item,
      amount.gramsFor(widget.item.servingSizeGrams),
      _meal,
      at: logTimeFor(widget.day, _meal),
      unit: amount.unit,
      promptReview: !AdService.instance.postLogInterstitialDue,
    );
    if (!mounted) return;

    // Pop navigation first, then show interstitial (once per session). The
    // result tells the add food screen that the interstitial is dealt with.
    Navigator.of(context)
      ..pop() // detail
      ..pop(true); // add food

    await AdService.instance.showPostLogInterstitial(onComplete: () {});
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FoodStore>();
    final l10n = context.l10n;
    final p = context.pal;
    final item = widget.item;
    final day = widget.day;
    final isFav = store.isFavourite(item.id);

    var i = 0;
    Widget enter(Widget child) => FadeSlideIn(index: i++, child: child);

    return Scaffold(
      appBar: AppBar(
        title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          Bump(
            trigger: isFav,
            child: PtIconButton(
              icon: isFav ? Icons.star_rounded : Icons.star_border_rounded,
              tooltip: isFav ? l10n.removeFavourite : l10n.addToFavourites,
              background: Colors.transparent,
              color: isFav ? p.honey : p.text,
              onPressed: () => store.toggleFavourite(item),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          Pt.gutter,
          4,
          Pt.gutter,
          24,
        ).capped(context),
        children: [
          // Hero: where the calories come from, and what this amount costs.
          enter(
            PtCard(
              radius: Pt.rLg,
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  MacroSplitRing(
                    protein: item.proteinPer100,
                    carbs: item.carbsPer100,
                    fat: item.fatPer100,
                    size: 104,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedCount(
                          value: _calories,
                          duration: const Duration(milliseconds: 350),
                          style: PtText.number(24, color: p.text),
                        ),
                        Text('kcal', style: PtText.tiny(color: p.textMuted)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: PtText.headline(color: p.text),
                        ),
                        if (item.brand.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            item.brand,
                            style: PtText.small(color: p.textMuted),
                          ),
                        ],
                        const SizedBox(height: 10),
                        PtTag(
                          label: '${item.caloriesPer100.round()} kcal / 100 g',
                          color: p.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // The amount, starting on what was logged last time.
          PtSectionHeader(l10n.servingSizeLabel),
          enter(
            AmountEditor(
              initial: _initial,
              servingSizeGrams: item.servingSizeGrams,
              onChanged: (a) => setState(() => _amount = a),
            ),
          ),
          const SizedBox(height: 16),

          // Live macros for this amount.
          enter(
            NutrientRow(
              calories: _calories,
              protein: _protein,
              carbs: _carbs,
              fat: _fat,
            ),
          ),

          // Meal picker
          PtSectionHeader(
            l10n.addToLabel,
            trailing: day == null || isSameDay(day, DateTime.now())
                ? null
                : PtTag(
                    label: dayLabelOf(context, day),
                    icon: Icons.event_rounded,
                    color: p.primary,
                  ),
          ),
          enter(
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
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        left: false,
        right: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Pt.gutter,
            8,
            Pt.gutter,
            12,
          ).capped(context),
          child: PtButton(
            label: l10n.addToMeal(_meal.localizedLabel(l10n)),
            icon: Icons.add_rounded,
            expand: true,
            haptic: true,
            loading: _logging,
            onPressed: _logging || _amount == null ? null : _log,
          ),
        ),
      ),
    );
  }
}
