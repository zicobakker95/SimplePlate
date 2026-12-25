import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/l10n.dart';
import '../../models/food_entry.dart';
import '../../models/food_item.dart';
import '../../models/nutrient_facts.dart';
import '../../platform_caps.dart';
import '../../services/food_store.dart';
import '../../ui/kit.dart';
import '../../ui/widgets/unsaved_work.dart';
import '../../utils/number_input.dart';
import '../../widgets/nutrient_facts.dart';
import 'food_detail_screen.dart';

/// Screen for creating a custom food item, or for changing [food].
/// After saving a new one, opens FoodDetailScreen so the user can log a
/// serving immediately. A changed one is given back to the screen before.
class CreateCustomFoodScreen extends StatefulWidget {
  const CreateCustomFoodScreen({
    super.key,
    required this.defaultMeal,
    this.initialName,
    this.barcode,
    this.food,
    this.day,
  });
  final MealType defaultMeal;

  /// Pre-fills the name — the search screen passes the query that found
  /// nothing, so "Add as custom food" starts with the typing already done.
  final String? initialName;

  /// The scanned barcode this food is for, when the database didn't know it.
  final String? barcode;

  /// The user's own food to change; null makes a new one.
  final FoodItem? food;

  /// The day to log to; null means today.
  final DateTime? day;

  @override
  State<CreateCustomFoodScreen> createState() => _CreateCustomFoodScreenState();
}

class _CreateCustomFoodScreenState extends State<CreateCustomFoodScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(
    text: widget.food?.name ?? widget.initialName,
  );
  late final _brandCtrl = TextEditingController(text: widget.food?.brand);
  final _calCtrl = TextEditingController();
  final _proteinCtrl = TextEditingController();
  final _carbCtrl = TextEditingController();
  final _fatCtrl = TextEditingController();
  final _servingCtrl = TextEditingController();
  final _factCtrls = {
    for (final n in Nutrient.values) n: TextEditingController(),
  };

  late final _barcode = widget.food?.barcode ?? widget.barcode;

  bool _filled = false;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Once: the numbers start in the way the language writes them.
    if (_filled) return;
    _filled = true;
    final food = widget.food;
    if (food != null) {
      _fill(_calCtrl, food.caloriesPer100);
      _fill(_proteinCtrl, food.proteinPer100);
      _fill(_carbCtrl, food.carbsPer100);
      _fill(_fatCtrl, food.fatPer100);
      _fill(_servingCtrl, food.servingSizeGrams);
      for (final n in Nutrient.values) {
        _fill(_factCtrls[n]!, food.facts?[n]);
      }
    }
    // The macro preview ring follows the typing.
    for (final c in [_proteinCtrl, _carbCtrl, _fatCtrl, _calCtrl]) {
      c.addListener(_refresh);
    }
  }

  void _fill(TextEditingController field, double? value) {
    if (value == null) return;
    field.text = withDecimalSign(
      fieldText(value, decimals: 2),
      dateLocaleOf(context),
    );
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _calCtrl.dispose();
    _proteinCtrl.dispose();
    _carbCtrl.dispose();
    _fatCtrl.dispose();
    _servingCtrl.dispose();
    for (final c in _factCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// The serving size as typed, or null when it is blank or not a usable
  /// positive number.
  double? get _parsedServingSize {
    final v = _parse(_servingCtrl.text);
    return v == null || v <= 0 ? null : v;
  }

  /// A typed value, or null when it is not a number or far too large to be
  /// one of these fields.
  static double? _parse(String text) {
    final v = parseDecimal(text);
    return v == null || v > 10000 ? null : v;
  }

  double _num(TextEditingController c) => _parse(c.text) ?? 0;

  /// What is wrong with what was typed for [n], or null. Blank is fine and
  /// means that the label doesn't say.
  String? _factError(Nutrient n, String? text) {
    if (text == null || text.trim().isEmpty) return null;
    final grams = parseDecimal(text);
    if (grams == null || grams > 100) return context.l10n.enterValidNumber;
    return switch (n) {
      Nutrient.sugar when !NutrientFacts.fits(grams, _num(_carbCtrl)) =>
        context.l10n.sugarAboveCarbs,
      Nutrient.saturatedFat when !NutrientFacts.fits(grams, _num(_fatCtrl)) =>
        context.l10n.saturatedAboveFat,
      _ => null,
    };
  }

  Future<void> _save() async {
    final wrong = _formKey.currentState!.validateGranularly();
    if (wrong.isNotEmpty) {
      // The first field to correct may be far above the button.
      await Scrollable.ensureVisible(
        wrong.first.context,
        alignment: 0.2,
        duration: Pt.base,
        curve: Pt.ease,
      );
      return;
    }
    setState(() => _saving = true);

    double? fact(Nutrient n) => parseDecimal(_factCtrls[n]!.text);
    final old = widget.food;
    final item = FoodItem(
      id: old?.id ?? 'custom-${const Uuid().v4()}',
      name: _nameCtrl.text.trim(),
      brand: _brandCtrl.text.trim(),
      caloriesPer100: _num(_calCtrl),
      proteinPer100: _num(_proteinCtrl),
      carbsPer100: _num(_carbCtrl),
      fatPer100: _num(_fatCtrl),
      isCustom: true,
      // Optional. Blank, unparseable or non-positive all mean "no serving
      // size", which is what null already says -- better than a zero that
      // would divide every amount into infinity servings.
      servingSizeGrams: _parsedServingSize,
      facts: NutrientFacts(
        fiber: fact(Nutrient.fiber),
        sugar: fact(Nutrient.sugar),
        saturatedFat: fact(Nutrient.saturatedFat),
        salt: fact(Nutrient.salt),
      ),
      barcode: _barcode,
    );

    final store = context.read<FoodStore>();
    if (old != null) {
      await store.updateCustomFood(item);
      if (mounted) Navigator.of(context).pop(item);
      return;
    }
    await store.addCustomFood(item);
    if (!mounted) return;
    // On the Mac this is a dialog over the panel that takes it from here.
    if (PlatformCaps.desktop) {
      Navigator.of(context).pop(item);
      return;
    }
    setState(() => _saving = false);

    // Replace this screen with FoodDetailScreen so the user logs a serving
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => FoodDetailScreen(
          item: item,
          defaultMeal: widget.defaultMeal,
          day: widget.day,
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController ctrl, {
    String suffix = '',
    bool required = true,
    int maxLength = 80,
    bool decimal = true,
    IconData? icon,
    Color? iconColor,
    FormFieldValidator<String>? validator,
    bool autofocus = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: ctrl,
        autofocus: autofocus,
        maxLength: maxLength,
        textCapitalization: decimal
            ? TextCapitalization.none
            : TextCapitalization.sentences,
        keyboardType: decimal
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          label: OneLine(label),
          suffixText: suffix.isEmpty ? null : suffix,
          counterText: '',
          errorMaxLines: 4,
          prefixIcon: icon == null ? null : Icon(icon, color: iconColor),
        ),
        validator:
            validator ??
            (required
                ? (v) {
                    final s = v?.trim() ?? '';
                    if (s.isEmpty) return context.l10n.fieldRequired;
                    if (decimal && _parse(s) == null) {
                      return context.l10n.enterValidNumber;
                    }
                    return null;
                  }
                : null),
      ),
    );
  }

  /// One field under the other, or two next to each other on the Mac.
  List<Widget> _pairs(List<Widget> fields) => [
    if (!PlatformCaps.desktop)
      ...fields
    else
      for (var i = 0; i < fields.length; i += 2)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: fields[i]),
            const SizedBox(width: 12),
            Expanded(
              child: i + 1 < fields.length
                  ? fields[i + 1]
                  : const SizedBox.shrink(),
            ),
          ],
        ),
  ];

  @override
  Widget build(BuildContext context) => UnsavedWork(
    work: () => [
      for (final field in [
        _nameCtrl,
        _brandCtrl,
        _calCtrl,
        _proteinCtrl,
        _carbCtrl,
        _fatCtrl,
        _servingCtrl,
        ..._factCtrls.values,
      ])
        field.text,
    ],
    child: _form(context),
  );

  Widget _form(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    return Scaffold(
      appBar: ptPageBar(
        context,
        title: widget.food == null
            ? l10n.createCustomFoodTitle
            : l10n.editFoodTitle,
      ),
      body: Form(
        key: _formKey,
        // Not a ListView: a field that is scrolled away has to stay in the
        // form, or saving would not check it.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            Pt.gutter,
            4,
            Pt.gutter,
            24,
          ).capped(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FadeSlideIn(
                child: PtCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.foodDetailsSection,
                        style: PtText.headline(color: p.text),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.valuesPer100,
                        style: PtText.small(color: p.textMuted),
                      ),
                      const SizedBox(height: 10),
                      ..._pairs([
                        _field(
                          l10n.foodNameLabel,
                          _nameCtrl,
                          decimal: false,
                          icon: Icons.restaurant_rounded,
                          autofocus: PlatformCaps.desktop,
                        ),
                        _field(
                          l10n.brandOptional,
                          _brandCtrl,
                          required: false,
                          decimal: false,
                          icon: Icons.storefront_outlined,
                        ),
                      ]),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                index: 1,
                child: PtCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.nutritionPer100,
                              style: PtText.headline(color: p.text),
                            ),
                          ),
                          // Live split of what has been typed so far.
                          MacroSplitRing(
                            protein: _num(_proteinCtrl),
                            carbs: _num(_carbCtrl),
                            fat: _num(_fatCtrl),
                            size: 40,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ..._pairs([
                        _field(
                          l10n.fieldCalories,
                          _calCtrl,
                          suffix: 'kcal',
                          icon: Icons.local_fire_department_rounded,
                          iconColor: p.fresh,
                        ),
                        _field(
                          l10n.fieldProtein,
                          _proteinCtrl,
                          suffix: 'g',
                          icon: Icons.circle,
                          iconColor: p.protein,
                        ),
                        _field(
                          l10n.fieldCarbohydrates,
                          _carbCtrl,
                          suffix: 'g',
                          icon: Icons.circle,
                          iconColor: p.carbs,
                        ),
                        _field(
                          l10n.fieldFat,
                          _fatCtrl,
                          suffix: 'g',
                          icon: Icons.circle,
                          iconColor: p.fat,
                        ),
                      ]),
                      const SizedBox(height: 6),
                      // Optional, and the only way a custom food can show
                      // servings -- scanned foods get this from Open Food Facts.
                      _field(
                        l10n.gramsPerServingLabel,
                        _servingCtrl,
                        suffix: 'g',
                        required: false,
                        icon: Icons.scale_outlined,
                      ),
                      Text(
                        l10n.gramsPerServingHint,
                        style: PtText.small(color: p.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                index: 2,
                child: PtCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.moreFromLabel,
                        style: PtText.headline(color: p.text),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.moreFromLabelHint,
                        style: PtText.small(color: p.textMuted),
                      ),
                      const SizedBox(height: 8),
                      ..._pairs([
                        for (final n in Nutrient.values)
                          _field(
                            n.label(l10n),
                            _factCtrls[n]!,
                            suffix: 'g',
                            validator: (v) => _factError(n, v),
                          ),
                      ]),
                    ],
                  ),
                ),
              ),
              if (_barcode case final code?) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(Icons.qr_code_rounded, size: 20, color: p.textMuted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        PlatformCaps.desktop
                            ? l10n.macBarcodeKept(code)
                            : l10n.barcodeKept(code),
                        style: PtText.small(color: p.textMuted),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: PtPageFooter(
        child: PtButton(
          label: widget.food == null ? l10n.saveAndLog : l10n.save,
          icon: Icons.check_rounded,
          expand: true,
          loading: _saving,
          onPressed: _saving ? null : _save,
        ),
      ),
    );
  }
}
