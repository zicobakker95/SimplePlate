import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/user_profile.dart';
import '../models/weight_plan.dart';
import '../platform_caps.dart';
import '../screens/goals/tdee_calculator_sheet.dart';
import '../services/food_store.dart';
import '../services/subscription_service.dart';
import '../ui/kit.dart';
import '../utils/energy_math.dart';
import '../utils/number_input.dart';
import '../utils/weight_math.dart';

/// Opens the sheet for the target weight. Without a height and an age there is
/// no telling what is safe, so those come first. [startOver] leaves the old
/// target out of it, for somebody who reached it.
Future<void> editWeightPlan(
  BuildContext context, {
  bool startOver = false,
}) async {
  final store = context.read<FoodStore>();
  if (store.userProfile == null) {
    final profile = await TdeeCalculatorSheet.askProfile(context);
    if (profile == null) return;
    await store.saveAnswers(profile);
  }
  if (!context.mounted) return;
  await showPtSheet<void>(
    context,
    title: context.l10n.targetWeight,
    subtitle: context.l10n.targetWeightSub,
    builder: (_) => _PlanForm(startOver: startOver),
  );
}

/// What is wrong with the weights on the sheet.
enum _Problem { minor, tooLow }

/// Everything the sheet works out from two weights and a pace.
class _Draft {
  _Draft({
    required this.nowKg,
    required this.targetKg,
    required double weeklyKg,
    required UserProfile profile,
    required double? measured,
    required WeightUnit unit,
    required DateTime now,
  }) : direction = WeightPlan.directionBetween(nowKg, targetKg) {
    final person = profile.copyWith(weightKg: nowKg, weightGoal: direction);
    paces = WeightPlan.paces(direction, nowKg, unit);
    pace = paces.reduce(
      (a, b) => (b - weeklyKg).abs() < (a - weeklyKg).abs() ? b : a,
    );
    problem = direction != WeightGoal.lose
        ? null
        : person.isMinor
        ? _Problem.minor
        : targetKg < lowestHealthyKg(person.heightCm)
        ? _Problem.tooLow
        : null;
    calories = planCalories(
      person,
      maintenance: measured ?? person.tdee,
      kgPerWeek: switch (direction) {
        WeightGoal.lose => -pace,
        WeightGoal.maintain => 0,
        WeightGoal.gain => pace,
      },
    );
    arrival = dayOfArrival(
      fromKg: nowKg,
      toKg: targetKg,
      kgPerWeek: calories.kgPerWeek,
      from: now,
    );
  }

  final double nowKg, targetKg;
  final WeightGoal direction;
  late final List<double> paces;
  late final double pace;
  late final _Problem? problem;
  late final PlanCalories calories;
  late final DateTime? arrival;
}

class _PlanForm extends StatefulWidget {
  const _PlanForm({required this.startOver});
  final bool startOver;

  @override
  State<_PlanForm> createState() => _PlanFormState();
}

class _PlanFormState extends State<_PlanForm> {
  final _nowCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();

  late final FoodStore _store = context.read<FoodStore>();
  late final WeightUnit _unit = _store.weightUnit;

  /// The plan being changed.
  late final WeightPlan? _old = widget.startOver ? null : _store.weightPlan;

  /// What the weight field started with. Anything else is a new weigh-in.
  String _knownWeight = '';
  late double _weeklyKg = _old?.weeklyKg ?? 0.5;
  bool _useGoal = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Once: this comes back when the language or the text size changes.
    if (_knownWeight.isNotEmpty) return;
    final locale = dateLocaleOf(context);
    String typed(double kg) =>
        withDecimalSign(fieldText(_unit.fromKg(kg)), locale);
    _knownWeight = typed(_store.profileNow!.weightKg);
    _nowCtrl.text = _knownWeight;
    if (_old case final old?) {
      _targetCtrl.text = typed(old.targetKg);
    }
  }

  @override
  void dispose() {
    _nowCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  double? _kgIn(TextEditingController ctrl) {
    final typed = parseDecimal(ctrl.text);
    final kg = typed == null ? null : _unit.toKg(typed);
    return kg == null || kg < 20 || kg > 500 ? null : kg;
  }

  _Draft? _draft() {
    final nowKg = _kgIn(_nowCtrl), targetKg = _kgIn(_targetCtrl);
    if (nowKg == null || targetKg == null) return null;
    final now = DateTime.now();
    return _Draft(
      nowKg: nowKg,
      targetKg: targetKg,
      weeklyKg: _weeklyKg,
      profile: _store.userProfile!,
      measured: SubscriptionService.instance.isPremium
          ? _store.energyCheckAt(now)?.maintenance
          : null,
      unit: _unit,
      now: now,
    );
  }

  Future<void> _save(_Draft draft) async {
    final now = DateTime.now();
    final old = _old;
    // Changing a target on the way keeps the way already behind.
    final goesOn =
        old != null &&
        old.direction == draft.direction &&
        WeightPlan.directionBetween(old.startKg, draft.targetKg) ==
            draft.direction;
    final navigator = Navigator.of(context);
    final outer = navigator.context;
    final saved = context.l10n.goalsSavedSnack;
    if (_store.latestWeight == null || _nowCtrl.text != _knownWeight) {
      await _store.logWeight(draft.nowKg);
    }
    await _store.setWeightPlan(
      WeightPlan(
        targetKg: draft.targetKg,
        startKg: goesOn ? old.startKg : draft.nowKg,
        startedAt: goesOn ? old.startedAt : now,
        weeklyKg: draft.pace,
        checkedAt: now,
      ),
      calories: _useGoal ? draft.calories.kcal : null,
    );
    if (!mounted) return;
    navigator.pop();
    if (outer.mounted) {
      showPtToast(
        outer,
        saved,
        icon: Icons.check_circle_rounded,
        tone: PtToastTone.success,
      );
    }
  }

  void _remove(WeightPlan old) {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    unawaited(_store.removeWeightPlan());
    navigator.pop();
    showPtToast(
      navigator.context,
      l10n.targetWeightRemoved,
      icon: Icons.flag_outlined,
      actionLabel: l10n.undo,
      onAction: () => _store.setWeightPlan(old),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    bool autofocus = false,
  }) => TextField(
    controller: ctrl,
    autofocus: autofocus,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(
      labelText: label,
      suffixText: _unit.symbol,
      prefixIcon: Icon(icon),
    ),
    onChanged: (_) => setState(() {}),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final locale = dateLocaleOf(context);
    final draft = _draft();
    final problem = draft?.problem;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(_nowCtrl, l10n.targetWeightNow, Icons.monitor_weight_outlined),
        const SizedBox(height: 12),
        _field(
          _targetCtrl,
          l10n.targetWeight,
          Icons.flag_outlined,
          autofocus: PlatformCaps.desktop && _old == null,
        ),
        AnimatedSize(
          duration: Pt.base,
          curve: Pt.ease,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (draft != null && problem != null) ...[
                const SizedBox(height: 14),
                _Note(switch (problem) {
                  _Problem.minor => l10n.targetWeightMinor,
                  // Rounded up, so that the weight it names is allowed.
                  _Problem.tooLow => l10n.targetWeightTooLow(
                    _unit.format(
                      _unit.toKg(
                        (_unit.fromKg(
                                      lowestHealthyKg(
                                        _store.userProfile!.heightCm,
                                      ),
                                    ) *
                                    10)
                                .ceil() /
                            10,
                      ),
                      locale: locale,
                    ),
                  ),
                }),
              ],
              if (draft != null && problem == null) ...[
                if (draft.paces.length > 1 &&
                    draft.direction != WeightGoal.maintain) ...[
                  const SizedBox(height: 18),
                  Text(
                    l10n.targetWeightPace.upperFor(context),
                    style: PtText.label(color: p.textMuted),
                  ),
                  const SizedBox(height: 8),
                  PtSegmented<double>(
                    segments: [
                      for (final pace in draft.paces)
                        PtSegment(pace, _paceLabel(pace, locale)),
                    ],
                    selected: draft.pace,
                    onChanged: (pace) => setState(() => _weeklyKg = pace),
                  ),
                ],
                const SizedBox(height: 18),
                _Outcome(draft: draft),
                if (draft.calories.limited) ...[
                  const SizedBox(height: 10),
                  _Note(l10n.targetWeightLimited),
                ],
                if (draft.calories.kcal != _store.goals.dailyCalories) ...[
                  const SizedBox(height: 10),
                  PtCard(
                    padding: EdgeInsets.zero,
                    shadow: false,
                    child: PtSwitchTile(
                      title: l10n.targetWeightUseGoal,
                      subtitle: l10n.targetWeightGoalNow(
                        _store.goals.dailyCalories,
                      ),
                      value: _useGoal,
                      onChanged: (on) => setState(() => _useGoal = on),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        PtButton(
          key: const Key('weight_plan_save'),
          label: l10n.save,
          icon: Icons.check_rounded,
          expand: true,
          haptic: true,
          onPressed: draft == null || problem != null
              ? null
              : () => _save(draft),
        ),
        if (_old case final old?) ...[
          const SizedBox(height: 6),
          PtButton(
            key: const Key('weight_plan_remove'),
            label: l10n.remove,
            tone: PtButtonTone.ghost,
            expand: true,
            onPressed: () => _remove(old),
          ),
        ],
      ],
    );
  }

  /// "0.25 kg": a quarter needs the second decimal.
  String _paceLabel(double kg, String locale) {
    final format = NumberFormat.decimalPattern(locale)
      ..maximumFractionDigits = 2;
    return '${format.format(_unit.fromKg(kg))} ${_unit.symbol}';
  }
}

/// The two answers the sheet is there for: how much to eat and how long.
class _Outcome extends StatelessWidget {
  const _Outcome({required this.draft});
  final _Draft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final arrival = draft.arrival;
    return PtCard(
      color: p.freshSoft,
      shadow: false,
      child: Row(
        children: [
          IconBadge(switch (draft.direction) {
            WeightGoal.lose => Icons.trending_down_rounded,
            WeightGoal.maintain => Icons.trending_flat_rounded,
            WeightGoal.gain => Icons.trending_up_rounded,
          }, color: p.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.kcalADay(draft.calories.kcal),
                  style: PtText.headline(color: p.text),
                ),
                if (draft.direction == WeightGoal.maintain)
                  Text(
                    l10n.targetWeightSteady,
                    style: PtText.small(color: p.textMuted),
                  )
                else if (arrival != null)
                  Text(
                    l10n.targetWeightAround(
                      comingDay(
                        arrival,
                        dateLocaleOf(context),
                        now: DateTime.now(),
                      ),
                    ),
                    style: PtText.small(color: p.textMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, size: 18, color: p.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: PtText.small(color: p.textMuted)),
        ),
      ],
    );
  }
}
