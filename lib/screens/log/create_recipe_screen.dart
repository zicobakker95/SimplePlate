import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/l10n.dart';
import '../../models/food_item.dart';
import '../../models/recipe.dart';
import '../../services/food_store.dart';
import '../../services/ingredient_list.dart';
import '../../ui/kit.dart';
import '../../utils/number_input.dart';
import 'add_food_screen.dart';

class CreateRecipeScreen extends StatefulWidget {
  const CreateRecipeScreen({super.key, this.existing});

  final Recipe? existing;

  static Route<void> route({Recipe? existing}) =>
      MaterialPageRoute(builder: (_) => CreateRecipeScreen(existing: existing));

  @override
  State<CreateRecipeScreen> createState() => _CreateRecipeScreenState();
}

class _CreateRecipeScreenState extends State<CreateRecipeScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _servingsCtrl = TextEditingController(text: '1');

  final List<_EditableIngredient> _ingredients = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    if (r != null) {
      _nameCtrl.text = r.name;
      _descCtrl.text = r.description;
      _servingsCtrl.text = r.servings.toString();
      _ingredients.addAll(
        r.ingredients.map(
          (i) => _EditableIngredient(
            item: i.item,
            gramsCtrl: TextEditingController(
              text: fieldText(i.grams, decimals: 2),
            ),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _servingsCtrl.dispose();
    for (final i in _ingredients) {
      i.gramsCtrl.dispose();
    }
    super.dispose();
  }

  double _sum(double Function(FoodItem) per100) => _ingredients.fold(
    0,
    (s, i) => i.item == null ? s : s + per100(i.item!) * (i.grams ?? 0) / 100,
  );

  double get _totalCalories => _sum((f) => f.caloriesPer100);
  double get _totalProtein => _sum((f) => f.proteinPer100);
  double get _totalCarbs => _sum((f) => f.carbsPer100);
  double get _totalFat => _sum((f) => f.fatPer100);

  int get _servings => parseWhole(_servingsCtrl.text) ?? 1;

  void _stepServings(int delta) {
    final next = (_servings + delta).clamp(1, 99);
    setState(() => _servingsCtrl.text = '$next');
  }

  Future<FoodItem?> _pickFood() => Navigator.push<FoodItem>(
    context,
    MaterialPageRoute(builder: (_) => const AddFoodScreen(pickMode: true)),
  );

  Future<void> _pickIngredient() async {
    final item = await _pickFood();
    if (item == null || !mounted) return;
    setState(() {
      _ingredients.add(
        _EditableIngredient(
          item: item,
          gramsCtrl: TextEditingController(text: '100'),
          isNew: true,
        ),
      );
    });
  }

  /// Adds the ingredients of a recipe somebody copied, one on every line.
  Future<void> _pasteIngredients() async {
    final l10n = context.l10n;
    final store = context.read<FoodStore>();
    final language = Localizations.localeOf(context).languageCode;
    final text = await showPtSheet<String>(
      context,
      title: l10n.pasteIngredients,
      subtitle: l10n.pasteIngredientsBody,
      builder: (_) => const _PasteSheet(),
    );
    if (text == null || !mounted) return;
    final lines = IngredientList.read(
      text,
      language,
      own: [...store.customFoods, ...store.favourites],
    );
    setState(() {
      for (final line in lines) {
        _ingredients.add(
          _EditableIngredient(
            item: line.food,
            line: line,
            gramsCtrl: TextEditingController(text: _gramsText(line.grams)),
            isNew: true,
          ),
        );
      }
    });
  }

  /// Another food for a pasted line, with the amount the line gives unless
  /// somebody typed one.
  Future<void> _chooseFood(_EditableIngredient ing) async {
    final item = await _pickFood();
    if (item == null || !mounted || !_ingredients.contains(ing)) return;
    String given(FoodItem? food) =>
        _gramsText(food == null ? null : ing.line?.gramsOf(food));
    setState(() {
      if (ing.gramsCtrl.text == given(ing.item)) {
        ing.gramsCtrl.text = given(item);
      }
      ing.item = item;
    });
  }

  String _gramsText(double? grams) => grams == null
      ? ''
      : withDecimalSign(fieldText(grams), dateLocaleOf(context));

  void _warn(String message) => showPtToast(
    context,
    message,
    icon: Icons.error_outline_rounded,
    tone: PtToastTone.warning,
  );

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _warn(context.l10n.recipeNameRequired);
      return;
    }
    final chosen = _ingredients.where((i) => i.item != null).toList();
    if (chosen.isEmpty) {
      _warn(context.l10n.addAtLeastOne);
      return;
    }
    final unclear = chosen.where((i) => i.grams == null).firstOrNull;
    if (unclear != null) {
      final number = context.l10n.enterValidNumber;
      // Which one, when the app left it empty itself.
      _warn(unclear.line == null ? number : '${unclear.item!.name}: $number');
      return;
    }
    final open = _ingredients.length - chosen.length;
    if (open > 0) {
      final l10n = context.l10n;
      final go = await showPtConfirm(
        context,
        title: l10n.recipeOpenTitle(open),
        body: l10n.recipeOpenBody,
        confirmLabel: l10n.save,
        cancelLabel: l10n.cancel,
        icon: Icons.help_outline_rounded,
      );
      if (go != true || !mounted) return;
    }

    final recipe = Recipe(
      id: widget.existing?.id ?? const Uuid().v4(),
      name: name,
      description: _descCtrl.text.trim(),
      servings: _servings.clamp(1, 99),
      ingredients: chosen
          .map((i) => RecipeIngredient(item: i.item!, grams: i.grams!))
          .toList(),
    );

    setState(() => _saving = true);
    await context.read<FoodStore>().saveRecipe(recipe);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final s = _servings.clamp(1, 99);
    final add = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_ingredients.isNotEmpty)
          PtIconButton(
            icon: Icons.content_paste_rounded,
            tooltip: l10n.pasteIngredients,
            color: p.primary,
            background: Colors.transparent,
            onPressed: _pasteIngredients,
          ),
        PtButton(
          label: l10n.add,
          icon: Icons.add_rounded,
          tone: PtButtonTone.soft,
          compact: true,
          onPressed: _pickIngredient,
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: OneLine(
          widget.existing == null
              ? l10n.createRecipeTitle
              : l10n.editRecipeTitle,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          Pt.gutter,
          4,
          Pt.gutter,
          24,
        ).capped(context),
        children: [
          FadeSlideIn(
            child: PtCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      label: OneLine(l10n.recipeNameLabel),
                      prefixIcon: const Icon(Icons.restaurant_menu_rounded),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descCtrl,
                    decoration: InputDecoration(
                      label: OneLine(l10n.recipeDescLabel),
                      prefixIcon: const Icon(Icons.notes_rounded),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _servingsCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: l10n.servingsLabel,
                            prefixIcon: const Icon(
                              Icons.people_outline_rounded,
                            ),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 6),
                      PtIconButton(
                        icon: Icons.remove_rounded,
                        tooltip: '−1',
                        background: p.sunken,
                        onPressed: s > 1 ? () => _stepServings(-1) : null,
                      ),
                      PtIconButton(
                        icon: Icons.add_rounded,
                        tooltip: '+1',
                        background: p.primarySoft,
                        color: p.primary,
                        onPressed: s < 99 ? () => _stepServings(1) : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_isLargeText(context)) ...[
            PtSectionHeader(
              l10n.ingredients,
              padding: const EdgeInsets.fromLTRB(4, 20, 4, 6),
            ),
            Align(alignment: AlignmentDirectional.centerEnd, child: add),
            const SizedBox(height: 10),
          ] else
            PtSectionHeader(l10n.ingredients, trailing: add),
          if (_ingredients.isEmpty)
            PtCard(
              child: PtEmptyState(
                mood: SproutMood.hungry,
                mascotSize: 72,
                padding: const EdgeInsets.symmetric(vertical: 8),
                title: l10n.noIngredientsYet,
                action: PtButton(
                  label: l10n.pasteIngredients,
                  icon: Icons.content_paste_rounded,
                  tone: PtButtonTone.outline,
                  compact: true,
                  onPressed: _pasteIngredients,
                ),
              ),
            ),
          for (var idx = 0; idx < _ingredients.length; idx++)
            PopIn(
              key: ObjectKey(_ingredients[idx]),
              enabled: _ingredients[idx].isNew,
              child: _IngredientRow(
                ing: _ingredients[idx],
                onChanged: () => setState(() {}),
                onChoose: _ingredients[idx].line == null
                    ? null
                    : () => _chooseFood(_ingredients[idx]),
                onRemove: () {
                  setState(() {
                    final ing = _ingredients.removeAt(idx);
                    ing.gramsCtrl.dispose();
                  });
                },
              ),
            ),
          if (_ingredients.any((i) => i.item != null)) ...[
            PtSectionHeader(l10n.nutritionSummary),
            PtCard(
              child: Row(
                children: [
                  MacroSplitRing(
                    protein: _totalProtein,
                    carbs: _totalCarbs,
                    fat: _totalFat,
                    size: 86,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedCount(
                          value: _totalCalories / s,
                          duration: const Duration(milliseconds: 350),
                          style: PtText.number(18, color: p.text),
                        ),
                        Text('kcal', style: PtText.tiny(color: p.textMuted)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SummaryRow(
                          l10n.total,
                          _totalCalories,
                          _totalProtein,
                          _totalCarbs,
                          _totalFat,
                        ),
                        const SizedBox(height: 10),
                        _SummaryRow(
                          s > 1 ? l10n.perServingCount(s) : l10n.perServing,
                          _totalCalories / s,
                          _totalProtein / s,
                          _totalCarbs / s,
                          _totalFat / s,
                          isPerServing: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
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
            label: l10n.save,
            icon: Icons.check_rounded,
            expand: true,
            loading: _saving,
            onPressed: _saving ? null : _save,
          ),
        ),
      ),
    );
  }
}

/// Whether what stands side by side needs the whole width for itself.
bool _isLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.3;

class _EditableIngredient {
  _EditableIngredient({
    required this.item,
    required this.gramsCtrl,
    this.line,
    this.isNew = false,
  });

  /// Null while nobody chose a food for a pasted [line].
  FoodItem? item;
  final TextEditingController gramsCtrl;

  /// What it said in the recipe this came from.
  final IngredientLine? line;

  /// The grams as typed, or null while the field holds no usable number. Both
  /// the totals on screen and what Save stores come from here.
  double? get grams {
    final g = parseDecimal(gramsCtrl.text);
    return g == null || g > 100000 ? null : g;
  }

  /// Added during this edit, so it pops in.
  final bool isNew;
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({
    required this.ing,
    required this.onChanged,
    required this.onChoose,
    required this.onRemove,
  });

  final _EditableIngredient ing;
  final VoidCallback onChanged;

  /// Picks another food, for a line that was pasted.
  final VoidCallback? onChoose;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final l10n = context.l10n;
    final item = ing.item;
    final line = ing.line;
    final remove = PtIconButton(
      icon: Icons.close_rounded,
      tooltip: l10n.remove,
      background: Colors.transparent,
      color: p.textMuted,
      size: 36,
      iconSize: 20,
      onPressed: onRemove,
    );
    if (item == null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: PtCard(
          padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
          borderColor: p.honey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconBadge(
                    Icons.question_mark_rounded,
                    color: p.honeyInk,
                    size: 34,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: WholeWords(
                      line?.text ?? '',
                      maxLines: 3,
                      style: PtText.tile(
                        color: p.text,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  remove,
                ],
              ),
              Padding(
                // Under the name; with large text the label needs the width.
                padding: EdgeInsetsDirectional.only(
                  start: _isLargeText(context) ? 0 : 46,
                  end: 10,
                ),
                child: PtButton(
                  label: l10n.chooseFood,
                  icon: Icons.search_rounded,
                  tone: PtButtonTone.soft,
                  compact: true,
                  onPressed: onChoose,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WholeWords(
          item.name,
          maxLines: 2,
          style: PtText.tile(
            color: p.text,
          ).copyWith(fontWeight: FontWeight.w600),
        ),
        if (item.brand.isNotEmpty)
          Text(item.brand, style: PtText.tiny(color: p.textMuted)),
        if (line != null)
          Text(
            line.text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: PtText.tiny(color: p.textMuted),
          ),
      ],
    );
    final food = Row(
      children: [
        MacroSplitRing(
          protein: item.proteinPer100,
          carbs: item.carbsPer100,
          fat: item.fatPer100,
          size: 34,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: onChoose == null
              ? name
              : Pressable(
                  onTap: onChoose,
                  semanticLabel:
                      '${item.name}, ${line?.text}, ${l10n.chooseFood}',
                  child: Row(
                    children: [
                      Expanded(child: name),
                      Icon(
                        Icons.swap_horiz_rounded,
                        size: 18,
                        color: p.textFaint,
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
    final grams = Semantics(
      label: item.name,
      child: TextField(
        controller: ing.gramsCtrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.end,
        style: PtText.number(15, color: p.text),
        decoration: const InputDecoration(
          suffixText: 'g',
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        ),
        onChanged: (_) => onChanged(),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PtCard(
        padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
        // A pasted line nobody knows the weight of.
        borderColor: line != null && ing.grams == null ? p.honey : null,
        child: _isLargeText(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Expanded(child: food),
                      remove,
                    ],
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 10),
                    child: SizedBox(width: 140, child: grams),
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(child: food),
                  const SizedBox(width: 8),
                  SizedBox(width: 84, child: grams),
                  remove,
                ],
              ),
      ),
    );
  }
}

/// Room for the ingredients of a recipe from a website or a message.
class _PasteSheet extends StatefulWidget {
  const _PasteSheet();

  @override
  State<_PasteSheet> createState() => _PasteSheetState();
}

class _PasteSheetState extends State<_PasteSheet> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ready = _text.text.trim().isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _text,
          autofocus: true,
          minLines: 5,
          maxLines: 9,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.none,
          decoration: InputDecoration(hintText: l10n.pasteIngredientsExample),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 14),
        PtButton(
          label: l10n.add,
          icon: Icons.add_rounded,
          expand: true,
          onPressed: ready ? () => Navigator.pop(context, _text.text) : null,
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(
    this.label,
    this.cal,
    this.pro,
    this.carb,
    this.fat, {
    this.isPerServing = false,
  });

  final String label;
  final double cal, pro, carb, fat;
  final bool isPerServing;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: PtText.small(
            color: isPerServing ? p.text : p.textMuted,
            weight: isPerServing ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            PtTag(label: '${cal.round()} kcal', color: p.primary),
            PtTag(label: 'P ${pro.round()}g', color: p.proteinInk),
            PtTag(label: 'C ${carb.round()}g', color: p.carbsInk),
            PtTag(label: 'F ${fat.round()}g', color: p.fatInk),
          ],
        ),
      ],
    );
  }
}
