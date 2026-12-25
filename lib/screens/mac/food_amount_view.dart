import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/food_item.dart';
import '../../models/recipe.dart';
import '../../models/serving_unit.dart';
import '../../services/food_store.dart';
import '../../ui/kit.dart';
import '../../widgets/amount_editor.dart';
import '../../widgets/edit_entry_sheet.dart' show NutrientRow;
import '../../widgets/nutrient_facts.dart';
import 'food_finder.dart';
import 'food_search_panel.dart';

/// How much of a food or a recipe, in the panel where it was found. The
/// amount of last time is there and selected: Return adds it, a number
/// replaces it.
class FoodAmountView extends StatefulWidget {
  const FoodAmountView({
    super.key,
    required this.finder,
    required this.item,
    this.recipe,
  });

  final FoodFinder finder;
  final FoodItem item;

  /// Set when [item] stands for a recipe, which is counted in servings.
  final Recipe? recipe;

  @override
  State<FoodAmountView> createState() => _FoodAmountViewState();
}

class _FoodAmountViewState extends State<FoodAmountView> {
  late FoodAmount _initial;

  /// Null while the field holds something that can't be logged.
  FoodAmount? _amount;

  /// Goes up when the amount has to start anew.
  int _editor = 0;

  FoodFinder get _finder => widget.finder;

  @override
  void initState() {
    super.initState();
    _start();
    if (widget.recipe == null) _learnFacts();
  }

  @override
  void didUpdateWidget(FoodAmountView old) {
    super.didUpdateWidget(old);
    // What was typed stays, unless it was in servings and one serving is
    // another amount now, or gone.
    if (old.item.servingSizeGrams == widget.item.servingSizeGrams) return;
    if (_amount != null && _amount!.unit != ServingUnit.serving) return;
    _start();
    _editor++;
  }

  void _start() {
    final recipe = widget.recipe;
    _initial = recipe == null
        ? context.read<FoodStore>().amountFor(widget.item)
        : FoodAmount(_finder.servingsOf(recipe), ServingUnit.serving);
    _amount = _initial;
  }

  /// A food from before the app knew about fibre and salt gets those now.
  Future<void> _learnFacts() async {
    final food = await context.read<FoodStore>().lookUpFacts(
      widget.item,
      _finder.source,
    );
    if (mounted && food.facts != null && widget.item.facts == null) {
      _finder.replaceFood(food);
    }
  }

  bool get _hasWeight => widget.recipe == null || widget.recipe!.totalGrams > 0;

  void _add() {
    final amount = _amount;
    if (amount == null) return;
    final recipe = widget.recipe;
    recipe == null
        ? _finder.add(widget.item, amount)
        : _finder.addRecipe(recipe, amount.quantity);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final l10n = context.l10n;
    final store = context.watch<FoodStore>();
    final item = widget.item;
    final recipe = widget.recipe;
    final grams = _amount?.gramsFor(item.servingSizeGrams) ?? 0.0;
    double part(double per100) => per100 * grams / 100;
    final favourite = store.isFavourite(item.id);
    final hero = _Hero(
      item: item,
      kcal: part(item.caloriesPer100),
      tag: recipe == null
          ? '${item.caloriesPer100.round()} kcal / 100 g'
          : l10n.recipeKcalPerServing(recipe.caloriesPerServing.round()),
    );

    return DefaultActionScope(
      child: LayoutBuilder(
        builder: (context, room) {
          // In the smallest window the name moves up between the buttons, so
          // that what the amount adds up to is still there without scrolling.
          final low = room.maxHeight < 440;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                child: Row(
                  children: [
                    _HeadButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: l10n.macBack,
                      onPressed: _finder.back,
                    ),
                    Expanded(
                      child: low
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: hero.name(context, lines: 2),
                            )
                          : const SizedBox.shrink(),
                    ),
                    if (recipe == null)
                      Bump(
                        trigger: favourite,
                        child: _HeadButton(
                          icon: favourite
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          tooltip: favourite
                              ? l10n.removeFavourite
                              : l10n.addToFavourites,
                          color: favourite ? p.honey : null,
                          onPressed: () => store.toggleFavourite(item),
                        ),
                      ),
                    if (recipe != null || store.isCustomFood(item.id)) ...[
                      _HeadButton(
                        icon: Icons.edit_outlined,
                        tooltip: l10n.edit,
                        onPressed: () => recipe == null
                            ? editFood(context, _finder, item)
                            : _editRecipe(recipe),
                      ),
                      _HeadButton(
                        icon: Icons.delete_outline_rounded,
                        tooltip: l10n.delete,
                        onPressed: () => recipe == null
                            ? deleteFood(context, _finder, item)
                            : deleteRecipe(context, _finder, recipe),
                      ),
                    ],
                  ],
                ),
              ),
              // The button follows what is there, and stays when that scrolls.
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.fromLTRB(16, low ? 10 : 2, 16, 8),
                  children: [
                    if (!low) ...[hero, const SizedBox(height: 16)],
                    if (_hasWeight) ...[
                      AmountEditor(
                        key: ValueKey(_editor),
                        initial: _initial,
                        servingSizeGrams: item.servingSizeGrams,
                        units: recipe == null
                            ? null
                            : const [ServingUnit.serving],
                        autofocus: true,
                        onChanged: (a) => setState(() => _amount = a),
                      ),
                      const SizedBox(height: 14),
                      NutrientRow(
                        calories: part(item.caloriesPer100),
                        protein: part(item.proteinPer100),
                        carbs: part(item.carbsPer100),
                        fat: part(item.fatPer100),
                      ),
                      FoodFactsCard(
                        facts: item.facts,
                        grams: grams,
                        onSheet: true,
                      ),
                    ] else
                      Text(
                        l10n.recipeWithoutWeight,
                        style: PtText.body(color: p.dangerInk),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: PtButton(
                  label: l10n.addToMeal(_finder.meal.localizedLabel(l10n)),
                  icon: Icons.add_rounded,
                  expand: true,
                  onPressed: _amount == null || !_hasWeight ? null : _add,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editRecipe(Recipe recipe) async {
    await openRecipe(context, _finder, recipe);
    if (!mounted) return;
    final saved = context.read<FoodStore>().recipes.where(
      (r) => r.id == recipe.id,
    );
    saved.isEmpty ? _finder.back() : _finder.choose(RecipePick(saved.first));
  }
}

class _HeadButton extends StatelessWidget {
  const _HeadButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) => PtIconButton(
    icon: icon,
    tooltip: tooltip,
    onPressed: onPressed,
    background: Colors.transparent,
    color: color ?? context.pal.textMuted,
    size: 40,
  );
}

/// The name, and what this amount of it costs.
class _Hero extends StatelessWidget {
  const _Hero({required this.item, required this.kcal, required this.tag});

  final FoodItem item;
  final double kcal;
  final String tag;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Row(
      children: [
        MacroSplitRing(
          protein: item.proteinPer100,
          carbs: item.carbsPer100,
          fat: item.fatPer100,
          size: 84,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedCount(
                value: kcal,
                duration: const Duration(milliseconds: 350),
                style: PtText.number(20, color: p.text),
              ),
              Text('kcal', style: PtText.tiny(color: p.textMuted)),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(child: name(context)),
      ],
    );
  }

  /// The words alone. With [lines] the brand makes room as well.
  Widget name(BuildContext context, {int? lines}) {
    final p = context.pal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.name,
          maxLines: lines ?? 3,
          overflow: TextOverflow.ellipsis,
          style: PtText.headline(color: p.text),
        ),
        if (item.brand.isNotEmpty && lines == null) ...[
          const SizedBox(height: 2),
          Text(
            item.brand,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: PtText.small(color: p.textMuted),
          ),
        ],
        const SizedBox(height: 4),
        Text(tag, style: PtText.small(color: p.textMuted)),
      ],
    );
  }
}
