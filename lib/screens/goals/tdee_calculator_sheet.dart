import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/nutrition_goals.dart';
import '../../models/user_profile.dart';
import '../../services/food_store.dart';
import '../../ui/kit.dart';
import '../../utils/number_input.dart';
import '../../utils/weight_math.dart';

/// Modal bottom sheet that collects biometric info, calculates TDEE via
/// Mifflin-St Jeor, and applies it to the user's nutrition goals.
class TdeeCalculatorSheet extends StatefulWidget {
  const TdeeCalculatorSheet({super.key}) : _asking = false;
  const TdeeCalculatorSheet._ask() : _asking = true;

  /// Only the questions, for a feature that needs the answers.
  final bool _asking;

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const TdeeCalculatorSheet(),
    );
  }

  /// Asks about age, height, weight and activity without touching the daily
  /// goals. Null when the sheet is closed instead.
  static Future<UserProfile?> askProfile(BuildContext context) {
    return showModalBottomSheet<UserProfile>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const TdeeCalculatorSheet._ask(),
    );
  }

  @override
  State<TdeeCalculatorSheet> createState() => _TdeeCalculatorSheetState();
}

class _TdeeCalculatorSheetState extends State<TdeeCalculatorSheet> {
  final _ageCtrl = TextEditingController();

  /// Centimetres, or whole feet when [_imperial].
  final _heightCtrl = TextEditingController();
  final _inchesCtrl = TextEditingController();

  /// In [_unit].
  final _weightCtrl = TextEditingController();

  late final WeightUnit _unit;

  /// Someone who weighs in pounds knows their height in feet and inches.
  bool get _imperial => _unit == WeightUnit.lb;

  BiologicalSex _sex = BiologicalSex.male;
  ActivityLevel _activityLevel = ActivityLevel.moderate;
  WeightGoal _weightGoal = WeightGoal.maintain;

  bool _showResults = false;
  UserProfile? _result;

  @override
  void initState() {
    super.initState();
    final store = context.read<FoodStore>();
    _unit = store.weightUnit;
    final existing = store.userProfile;
    if (existing != null) {
      _ageCtrl.text = existing.age.toString();
      if (_imperial) {
        final inches = (existing.heightCm / _cmPerInch).round();
        _heightCtrl.text = '${inches ~/ 12}';
        _inchesCtrl.text = '${inches % 12}';
      } else {
        _heightCtrl.text = fieldText(existing.heightCm);
      }
      _sex = existing.sex;
      _activityLevel = existing.activityLevel;
      _weightGoal = existing.weightGoal;
    }
    // The last weigh-in is what somebody weighs now; the profile holds what
    // they weighed when they last did this calculation.
    final kg = store.latestWeight?.kg ?? existing?.weightKg;
    if (kg != null) _weightCtrl.text = fieldText(_unit.fromKg(kg));

    // A result that belongs to other numbers than the ones on screen must not
    // stay there, let alone be applied.
    for (final c in [_ageCtrl, _heightCtrl, _inchesCtrl, _weightCtrl]) {
      c.addListener(_hideOutdatedResult);
    }
  }

  static const _cmPerInch = 2.54;

  /// What [_result] was calculated from.
  String _calculatedFrom = '';
  String get _typed => [
    _ageCtrl,
    _heightCtrl,
    _inchesCtrl,
    _weightCtrl,
  ].map((c) => c.text).join('|');

  void _hideOutdatedResult() {
    // Moving the cursor notifies too, so compare the text.
    if (_showResults && _typed != _calculatedFrom) {
      setState(() => _showResults = false);
    }
  }

  /// The height in centimetres, or null when it isn't a number.
  double? get _heightCm {
    final h = parseDecimal(_heightCtrl.text);
    if (h == null) return null;
    if (_imperial) {
      final inches = _inchesCtrl.text.trim().isEmpty
          ? 0.0
          : parseDecimal(_inchesCtrl.text);
      return inches == null ? null : (h * 12 + inches) * _cmPerInch;
    }
    // "1,80" is how many people write their height.
    return h < 3 ? h * 100 : h;
  }

  @override
  void dispose() {
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _inchesCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  /// What the fields say, or null (and a word about it) when they can't be
  /// right.
  UserProfile? _read() {
    final age = parseWhole(_ageCtrl.text);
    final height = _heightCm;
    final typedWeight = parseDecimal(_weightCtrl.text);
    final weight = typedWeight == null ? null : _unit.toKg(typedWeight);

    if (age == null ||
        height == null ||
        weight == null ||
        age < 10 ||
        age > 120 ||
        height < 50 ||
        height > 280 ||
        weight < 20 ||
        weight > 500) {
      showPtToast(
        context,
        context.l10n.tdeeInvalid,
        icon: Icons.error_outline_rounded,
        tone: PtToastTone.warning,
      );
      return null;
    }
    return UserProfile(
      age: age,
      sex: _sex,
      heightCm: height,
      weightKg: weight,
      activityLevel: _activityLevel,
      weightGoal: _weightGoal,
    );
  }

  void _calculate() {
    final profile = _read();
    if (profile == null) return;
    if (widget._asking) {
      Navigator.pop(context, profile);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _result = profile;
      _calculatedFrom = _typed;
      _showResults = true;
    });
  }

  Future<void> _applyGoals() async {
    final profile = _result;
    if (profile == null) return;

    final store = context.read<FoodStore>();
    await store.saveAnswers(profile);
    await store.saveGoals(
      NutritionGoals(
        dailyCalories: profile.suggestedCalories,
        proteinGrams: profile.suggestedProtein,
        carbsGrams: profile.suggestedCarbs,
        fatGrams: profile.suggestedFat,
      ),
    );

    if (!mounted) return;
    // Capture the outer context before pop so the toast lands on the screen
    // underneath.
    final outer = Navigator.of(context).context;
    final msg = context.l10n.tdeeAppliedSnack;
    Navigator.pop(context);
    if (outer.mounted) {
      showPtToast(
        outer,
        msg,
        icon: Icons.check_circle_rounded,
        tone: PtToastTone.success,
      );
    }
  }

  Widget _numField(
    String? label,
    TextEditingController ctrl,
    String suffix,
    IconData? icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          prefixIcon: icon == null ? null : Icon(icon),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final bottomPad = MediaQuery.viewInsetsOf(context).bottom;
    final r = _result;

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, ctrl) => ListView(
        controller: ctrl,
        padding: EdgeInsets.fromLTRB(Pt.gutter, 0, Pt.gutter, 24 + bottomPad),
        children: [
          const PtGrabHandle(),
          Text(
            widget._asking ? l10n.targetWeight : l10n.tdeeTitle,
            style: PtText.title(color: p.text),
          ),
          const SizedBox(height: 4),
          Text(
            widget._asking ? l10n.targetWeightNeeds : l10n.tdeeSubtitle,
            style: PtText.small(color: p.textMuted),
          ),
          const SizedBox(height: 18),

          PtSegmented<BiologicalSex>(
            segments: [
              PtSegment(
                BiologicalSex.male,
                l10n.sexMale,
                icon: Icons.male_rounded,
              ),
              PtSegment(
                BiologicalSex.female,
                l10n.sexFemale,
                icon: Icons.female_rounded,
              ),
            ],
            selected: _sex,
            onChanged: (s) => setState(() {
              _sex = s;
              _showResults = false;
            }),
          ),
          const SizedBox(height: 8),

          _numField(
            l10n.fieldAge,
            _ageCtrl,
            l10n.unitYears,
            Icons.cake_outlined,
          ),
          if (_imperial)
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _numField(
                    l10n.fieldHeight,
                    _heightCtrl,
                    'ft',
                    Icons.height_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: _numField(null, _inchesCtrl, 'in', null),
                ),
              ],
            )
          else
            _numField(
              l10n.fieldHeight,
              _heightCtrl,
              'cm',
              Icons.height_rounded,
            ),
          _numField(
            l10n.fieldWeight,
            _weightCtrl,
            _unit.symbol,
            Icons.monitor_weight_outlined,
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: DropdownButtonFormField<ActivityLevel>(
              initialValue: _activityLevel,
              isExpanded: true,
              // As high as the text: some levels need two lines on a phone.
              isDense: false,
              borderRadius: BorderRadius.circular(Pt.rSm),
              dropdownColor: p.surface,
              decoration: InputDecoration(
                labelText: l10n.activityLevelLabel,
                prefixIcon: const Icon(Icons.directions_run_rounded),
              ),
              selectedItemBuilder: (_) => [
                for (final v in ActivityLevel.values)
                  if (v == _activityLevel)
                    WholeWords(v.localizedLabel(l10n))
                  else
                    const SizedBox.shrink(),
              ],
              items: [
                for (final v in ActivityLevel.values)
                  DropdownMenuItem(
                    value: v,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: WholeWords(v.localizedLabel(l10n)),
                    ),
                  ),
              ],
              onChanged: (v) => setState(() {
                if (v != null) _activityLevel = v;
                _showResults = false;
              }),
            ),
          ),

          if (!widget._asking) ...[
            const SizedBox(height: 8),
            Text(
              l10n.goalLabel.upperFor(context),
              style: PtText.label(color: p.textMuted),
            ),
            const SizedBox(height: 8),
            PtSegmented<WeightGoal>(
              segments: [
                for (final g in WeightGoal.values)
                  PtSegment(g, g.localizedLabel(l10n)),
              ],
              selected: _weightGoal,
              onChanged: (g) => setState(() {
                _weightGoal = g;
                _showResults = false;
              }),
            ),
          ],

          const SizedBox(height: 20),
          PtButton(
            label: widget._asking ? l10n.continueLabel : l10n.calculate,
            icon: widget._asking
                ? Icons.arrow_forward_rounded
                : Icons.calculate_rounded,
            tone: _showResults ? PtButtonTone.soft : PtButtonTone.primary,
            expand: true,
            onPressed: _calculate,
          ),

          AnimatedSize(
            duration: Pt.slow,
            curve: Pt.ease,
            alignment: Alignment.topCenter,
            child: !_showResults || r == null
                ? const SizedBox(width: double.infinity)
                : PopIn(
                    key: ValueKey(r),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.yourResults.upperFor(context),
                            style: PtText.label(color: p.textMuted),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _Metric(
                                l10n.bmrLabel,
                                '${r.bmr.round()}',
                                'kcal',
                                p.textMuted,
                              ),
                              const SizedBox(width: 8),
                              _Metric(
                                l10n.tdeeMaintenance,
                                '${r.tdee.round()}',
                                'kcal',
                                p.primary,
                              ),
                              const SizedBox(width: 8),
                              _Metric(
                                l10n.bmiLabel,
                                oneDecimal(r.bmi, dateLocaleOf(context)),
                                localizedBmiCategory(l10n, r.bmi),
                                p.proteinInk,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          PtCard(
                            color: p.freshSoft,
                            shadow: false,
                            child: Row(
                              children: [
                                MacroSplitRing(
                                  protein: r.suggestedProtein.toDouble(),
                                  carbs: r.suggestedCarbs.toDouble(),
                                  fat: r.suggestedFat.toDouble(),
                                  size: 84,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AnimatedCount(
                                        value: r.suggestedCalories.toDouble(),
                                        style: PtText.number(17, color: p.text),
                                      ),
                                      Text(
                                        'kcal',
                                        style: PtText.tiny(color: p.textMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.suggestedGoals,
                                        style: PtText.headline(
                                          color: p.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: [
                                          PtTag(
                                            label:
                                                '${l10n.macroProtein} ${r.suggestedProtein} g',
                                            color: p.proteinInk,
                                          ),
                                          PtTag(
                                            label:
                                                '${l10n.macroCarbs} ${r.suggestedCarbs} g',
                                            color: p.carbsInk,
                                          ),
                                          PtTag(
                                            label:
                                                '${l10n.macroFat} ${r.suggestedFat} g',
                                            color: p.fatInk,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (r.deficitWithheld) ...[
                            const SizedBox(height: 10),
                            Text(
                              r.isMinor
                                  ? l10n.tdeeNoteMinor
                                  : l10n.tdeeNoteUnderweight,
                              style: PtText.small(color: p.textMuted),
                            ),
                          ],
                          const SizedBox(height: 16),
                          PtButton(
                            label: l10n.applyGoals,
                            icon: Icons.check_rounded,
                            expand: true,
                            haptic: true,
                            onPressed: _applyGoals,
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, this.unit, this.color);
  final String label, value, unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: p.sunken,
          borderRadius: BorderRadius.circular(Pt.rSm),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: PtText.number(19, color: color)),
            ),
            Text(
              unit,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PtText.tiny(color: p.textMuted),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: PtText.tiny(color: p.text, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
