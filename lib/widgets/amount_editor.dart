import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/serving_unit.dart';
import '../ui/kit.dart';
import '../utils/serving_format.dart';

/// "How much?": a number with minus and plus buttons, and the units this food
/// can be counted in. Shared by the log screen and the edit sheet, so an
/// amount is entered the same way in both.
///
/// Reports every change through [onChanged], with null for an amount that
/// can't be logged (empty, zero, not a number, far too much).
class AmountEditor extends StatefulWidget {
  const AmountEditor({
    super.key,
    required this.initial,
    required this.servingSizeGrams,
    required this.onChanged,
    this.units,
    this.autofocus = false,
  });

  final FoodAmount initial;

  /// The serving the food declares, if any.
  final double? servingSizeGrams;
  final ValueChanged<FoodAmount?> onChanged;

  /// Defaults to every unit that works for this food.
  final List<ServingUnit>? units;
  final bool autofocus;

  @override
  State<AmountEditor> createState() => _AmountEditorState();
}

class _AmountEditorState extends State<AmountEditor> {
  late ServingUnit _unit = widget.initial.unit;
  late final _ctrl = TextEditingController(text: _written(widget.initial));

  /// The number in the field came from the keyboard, and belongs to the unit
  /// that is chosen now.
  bool _typed = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  FoodAmount? get _amount =>
      FoodAmount.tryParse(_ctrl.text, _unit, widget.servingSizeGrams);

  double get _step => _unit == ServingUnit.grams ? 10 : 0.5;

  void _changed() {
    setState(() {});
    widget.onChanged(_amount);
  }

  String _written(FoodAmount amount) =>
      withDecimalSign(amount.text, context.l10n.localeName);

  void _set(FoodAmount amount) {
    _typed = false;
    _unit = amount.unit;
    final text = _written(amount);
    _ctrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _changed();
  }

  void _pickUnit(ServingUnit unit) {
    if (unit == _unit) return;
    var grams = _amount?.gramsFor(widget.servingSizeGrams);
    // Someone who typed 250 with "Serving" still chosen meant grams. The same
    // goes for a number that is far too much in any other unit.
    if (_typed && (_unit == ServingUnit.serving || grams == null)) {
      final typed = FoodAmount.tryParse(_ctrl.text, ServingUnit.grams, null);
      if (typed != null && typed.quantity > 20) grams = typed.quantity;
    }
    // Going to grams keeps the amount; it is the same food on the plate. Any
    // other unit starts at one, which is what people mean by "a cup".
    _set(
      unit == ServingUnit.grams && grams != null
          ? FoodAmount(grams, unit)
          : FoodAmount(unit.defaultQuantity, unit),
    );
  }

  /// The amount one step up or down, or null when that is not possible.
  FoodAmount? _stepped(int direction) {
    final now = _amount?.quantity ?? 0;
    return FoodAmount.tryParse(
      FoodAmount(now + direction * _step, _unit).text,
      _unit,
      widget.servingSizeGrams,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final amount = _amount;
    final grams = amount?.gramsFor(widget.servingSizeGrams);
    final units =
        widget.units ?? ServingUnitData.forServingSize(widget.servingSizeGrams);

    Widget stepButton(IconData icon, String sign, int direction) {
      final next = _stepped(direction);
      return PtIconButton(
        icon: icon,
        tooltip: '$sign${_written(FoodAmount(_step, _unit))}',
        color: next == null ? p.textFaint : p.primary,
        background: next == null ? p.sunken : p.primarySoft,
        onPressed: next == null ? null : () => _set(next),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: stepButton(Icons.remove_rounded, '−', -1),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                label: l10n.servingSizeLabel,
                child: TextField(
                  controller: _ctrl,
                  autofocus: widget.autofocus,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: PtText.number(22, color: p.text),
                  decoration: InputDecoration(
                    suffix: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 110),
                      child: Text(
                        _unit == ServingUnit.grams
                            ? 'g'
                            : _unit.localizedLabel(l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PtText.small(color: p.textMuted),
                      ),
                    ),
                    errorText: amount == null && _ctrl.text.trim().isNotEmpty
                        ? l10n.enterValidNumber
                        : null,
                  ),
                  onChanged: (_) {
                    _typed = true;
                    _changed();
                  },
                ),
              ),
            ),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: stepButton(Icons.add_rounded, '+', 1),
            ),
          ],
        ),
        if (units.length > 1) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final u in units)
                PtChoiceChip(
                  label: u.localizedLabel(l10n),
                  selected: _unit == u,
                  onTap: () => _pickUnit(u),
                ),
            ],
          ),
        ],
        // What the amount works out to: in grams and servings for a food that
        // declares a serving size, otherwise the rough weight of a cup or a
        // spoon. Never both, so there is no second gram figure right beneath
        // the first.
        if (grams != null &&
            servingLabel(l10n, grams, widget.servingSizeGrams) != null) ...[
          const SizedBox(height: 8),
          Text(
            gramsWithServings(l10n, grams, widget.servingSizeGrams),
            style: PtText.small(color: p.textMuted),
          ),
        ] else if (grams != null && _unit.isApproximate) ...[
          const SizedBox(height: 8),
          Text(
            l10n.approxGrams(grams.round()),
            style: PtText.small(color: p.textMuted),
          ),
        ],
      ],
    );
  }
}
