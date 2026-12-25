import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../cross_promo.dart';
import '../../debug/debug_menu_screen.dart';
import '../../l10n/l10n.dart';
import '../../models/nutrition_goals.dart';
import '../../platform_caps.dart';
import '../../screens/goals/tdee_calculator_sheet.dart';
import '../../screens/premium/premium_screen.dart';
import '../../services/export_service.dart';
import '../../services/food_store.dart';
import '../../services/subscription_service.dart';
import '../../ui/kit.dart';
import '../../utils/number_input.dart';
import '../../widgets/backup_sheet.dart';
import '../../widgets/fasting_setting.dart';
import '../../widgets/health_sync_setting.dart';
import '../../widgets/reminder_setting.dart';
import '../../widgets/restore_sheet.dart';
import '../../widgets/water_setting.dart';
import '../../widgets/weight_card.dart';
import '../../widgets/weight_plan_card.dart';
import '../../widgets/weight_unit_setting.dart';
import 'settings_cards.dart';

enum _GoalMode { manual, percentages, macrosToCalories }

/// The daily goals, typed in one of three ways, with a preview of what Save
/// would store.
class DailyTargets extends StatefulWidget {
  const DailyTargets({super.key});

  @override
  State<DailyTargets> createState() => _DailyTargetsState();
}

class _DailyTargetsState extends State<DailyTargets>
    with AutomaticKeepAliveClientMixin {
  // Manual mode controllers
  final _calCtrl = TextEditingController();
  final _proCtrl = TextEditingController();
  final _carbCtrl = TextEditingController();
  final _fatCtrl = TextEditingController();

  // Percentage mode controllers
  final _calPctCtrl = TextEditingController();
  final _proPctCtrl = TextEditingController();
  final _carbPctCtrl = TextEditingController();
  final _fatPctCtrl = TextEditingController();

  // Macros → calories mode controllers
  final _proGCtrl = TextEditingController();
  final _carbGCtrl = TextEditingController();
  final _fatGCtrl = TextEditingController();

  _GoalMode _mode = _GoalMode.manual;
  bool _saving = false;
  bool _initialised = false;

  late final FoodStore _store;

  /// The goals the fields were last filled with, or saved from.
  NutritionGoals? _shownGoals;

  /// What was typed survives scrolling away.
  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;

    final store = _store = context.read<FoodStore>();
    _fillFields(store.goals);
    store.addListener(_showNewGoals);

    // Rebuild when any field changes so live calculations (and the preview
    // ring) update.
    for (final c in [
      _calCtrl,
      _proCtrl,
      _carbCtrl,
      _fatCtrl,
      _calPctCtrl,
      _proPctCtrl,
      _carbPctCtrl,
      _fatPctCtrl,
      _proGCtrl,
      _carbGCtrl,
      _fatGCtrl,
    ]) {
      c.addListener(() => setState(() {}));
    }
  }

  /// Puts [g] in the fields, except those of [keep]: the mode somebody just
  /// saved from still shows what they typed.
  void _fillFields(NutritionGoals g, {_GoalMode? keep}) {
    _shownGoals = g;

    if (keep != _GoalMode.manual) {
      _calCtrl.text = g.dailyCalories.toString();
      _proCtrl.text = g.proteinGrams.toString();
      _carbCtrl.text = g.carbsGrams.toString();
      _fatCtrl.text = g.fatGrams.toString();
    }

    // Percentage mode — derive starting percentages from current goals
    if (keep != _GoalMode.percentages) {
      final totalKcal = g.dailyCalories > 0 ? g.dailyCalories : 2000;
      final proPct = ((g.proteinGrams * 4 / totalKcal) * 100).round();
      final carbPct = ((g.carbsGrams * 4 / totalKcal) * 100).round();
      final fatPct = ((g.fatGrams * 9 / totalKcal) * 100).round();
      _calPctCtrl.text = g.dailyCalories.toString();
      _proPctCtrl.text = proPct.toString();
      _carbPctCtrl.text = carbPct.toString();
      _fatPctCtrl.text = fatPct.toString();
    }

    // Macros → calories
    if (keep != _GoalMode.macrosToCalories) {
      _proGCtrl.text = g.proteinGrams.toString();
      _carbGCtrl.text = g.carbsGrams.toString();
      _fatGCtrl.text = g.fatGrams.toString();
    }
  }

  /// The goals can change without this form: the calculator sets them. The
  /// fields have to follow, or the next Save puts the old ones back.
  void _showNewGoals() {
    if (identical(_store.goals, _shownGoals)) return;
    _fillFields(_store.goals);
  }

  @override
  void dispose() {
    _store.removeListener(_showNewGoals);
    for (final c in [
      _calCtrl,
      _proCtrl,
      _carbCtrl,
      _fatCtrl,
      _calPctCtrl,
      _proPctCtrl,
      _carbPctCtrl,
      _fatPctCtrl,
      _proGCtrl,
      _carbGCtrl,
      _fatGCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ── Derived values ──────────────────────────────────────────────────────

  /// Calories entered in percentage mode.
  int get _pctCalories => parseWhole(_calPctCtrl.text) ?? 0;
  double get _proPct => parseDecimal(_proPctCtrl.text) ?? 0;
  double get _carbPct => parseDecimal(_carbPctCtrl.text) ?? 0;
  double get _fatPct => parseDecimal(_fatPctCtrl.text) ?? 0;
  double get _pctSum => _proPct + _carbPct + _fatPct;

  int get _calcProteinG => ((_pctCalories * _proPct / 100) / 4).round();
  int get _calcCarbsG => ((_pctCalories * _carbPct / 100) / 4).round();
  int get _calcFatG => ((_pctCalories * _fatPct / 100) / 9).round();

  int get _macroProteinG => parseWhole(_proGCtrl.text) ?? 0;
  int get _macroCarbsG => parseWhole(_carbGCtrl.text) ?? 0;
  int get _macroFatG => parseWhole(_fatGCtrl.text) ?? 0;
  int get _calcCalories =>
      _macroProteinG * 4 + _macroCarbsG * 4 + _macroFatG * 9;

  /// The fields the current mode reads.
  List<TextEditingController> get _usedFields => switch (_mode) {
    _GoalMode.manual => [_calCtrl, _proCtrl, _carbCtrl, _fatCtrl],
    _GoalMode.percentages => [
      _calPctCtrl,
      _proPctCtrl,
      _carbPctCtrl,
      _fatPctCtrl,
    ],
    _GoalMode.macrosToCalories => [_proGCtrl, _carbGCtrl, _fatGCtrl],
  };

  /// What Save would store right now, for the preview ring.
  NutritionGoals get _pending => switch (_mode) {
    _GoalMode.manual => NutritionGoals(
      dailyCalories: parseWhole(_calCtrl.text) ?? 0,
      proteinGrams: parseWhole(_proCtrl.text) ?? 0,
      carbsGrams: parseWhole(_carbCtrl.text) ?? 0,
      fatGrams: parseWhole(_fatCtrl.text) ?? 0,
    ),
    _GoalMode.percentages => NutritionGoals(
      dailyCalories: _pctCalories,
      proteinGrams: _calcProteinG,
      carbsGrams: _calcCarbsG,
      fatGrams: _calcFatG,
    ),
    _GoalMode.macrosToCalories => NutritionGoals(
      dailyCalories: _calcCalories,
      proteinGrams: _macroProteinG,
      carbsGrams: _macroCarbsG,
      fatGrams: _macroFatG,
    ),
  };

  // ── Save ────────────────────────────────────────────────────────────────

  Future<void> _save() async {
    final goals = _pending;
    if (_usedFields.any((c) => parseWhole(c.text) == null) ||
        !goals.isPlausible) {
      showPtToast(
        context,
        context.l10n.tdeeInvalid,
        icon: Icons.error_outline_rounded,
        tone: PtToastTone.warning,
      );
      return;
    }
    _fillFields(goals, keep: _mode);
    setState(() => _saving = true);
    await context.read<FoodStore>().saveGoals(goals);
    if (!mounted) return;
    setState(() => _saving = false);
    showPtToast(
      context,
      context.l10n.goalsSavedSnack,
      icon: Icons.check_circle_rounded,
      tone: PtToastTone.success,
    );
  }

  // ── Widgets ─────────────────────────────────────────────────────────────

  Widget _field(
    String label,
    TextEditingController ctrl,
    Color accent,
    String suffix,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onSubmitted: PlatformCaps.desktop ? (_) => _save() : null,
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          prefixIcon: Icon(Icons.circle, size: 12, color: accent),
          prefixIconConstraints: const BoxConstraints(minWidth: 36),
        ),
      ),
    );
  }

  Widget _readonlyCard(String label, String value, Color accent) {
    final p = context.pal;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: p.freshSoft,
        borderRadius: BorderRadius.circular(Pt.rSm + 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: PtText.small(color: p.text, weight: FontWeight.w600),
            ),
          ),
          Text(value, style: PtText.number(18, color: accent)),
        ],
      ),
    );
  }

  Widget _pctSumIndicator() {
    final l10n = context.l10n;
    final p = context.pal;
    final sum = _pctSum.round();
    final ok = sum == 100;
    final color = ok ? p.primary : p.dangerInk;
    return AnimatedContainer(
      duration: Pt.base,
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: ok ? p.freshSoft : p.dangerSoft,
        borderRadius: BorderRadius.circular(Pt.rSm),
      ),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
            color: color,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              ok ? l10n.pctTotalOk : l10n.pctTotalOff(sum),
              style: PtText.small(color: color, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  /// Two fields next to each other leave no room for the whole word.
  String get _carbsLabel => PlatformCaps.desktop
      ? context.l10n.macroCarbs
      : context.l10n.fieldCarbohydrates;

  /// The fields under each other, or in pairs where there is room on the Mac.
  Widget _fields(List<Widget> fields) => LayoutBuilder(
    builder: (context, box) {
      if (!PlatformCaps.desktop || box.maxWidth < 270) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: fields,
        );
      }
      return Column(
        children: [
          for (var i = 0; i < fields.length; i += 2)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: fields[i]),
                const SizedBox(width: 12),
                Expanded(child: fields[i + 1]),
              ],
            ),
        ],
      );
    },
  );

  /// A field of the percentage mode with what it comes to below it.
  Widget _pctField(
    String label,
    TextEditingController ctrl,
    Color accent,
    String hint,
    Color ink,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _field(label, ctrl, accent, '%'),
      Padding(
        padding: const EdgeInsets.only(left: 12, bottom: 4),
        child: Text(hint, style: PtText.tiny(color: ink)),
      ),
    ],
  );

  Widget _manualMode() {
    final l10n = context.l10n;
    final p = context.pal;
    return _fields([
      _field(l10n.fieldCalories, _calCtrl, p.fresh, 'kcal'),
      _field(l10n.fieldProtein, _proCtrl, p.protein, 'g'),
      _field(_carbsLabel, _carbCtrl, p.carbs, 'g'),
      _field(l10n.fieldFat, _fatCtrl, p.fat, 'g'),
    ]);
  }

  Widget _percentagesMode() {
    final l10n = context.l10n;
    final p = context.pal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _fields([
          _field(l10n.fieldDailyCalories, _calPctCtrl, p.fresh, 'kcal'),
          _pctField(
            l10n.fieldProteinPct,
            _proPctCtrl,
            p.protein,
            l10n.pctHintProtein(_calcProteinG),
            p.proteinInk,
          ),
          _pctField(
            l10n.fieldCarbsPct,
            _carbPctCtrl,
            p.carbs,
            l10n.pctHintCarbs(_calcCarbsG),
            p.carbsInk,
          ),
          _pctField(
            l10n.fieldFatPct,
            _fatPctCtrl,
            p.fat,
            l10n.pctHintFat(_calcFatG),
            p.fatInk,
          ),
        ]),
        _pctSumIndicator(),
      ],
    );
  }

  Widget _macrosToCaloriesMode() {
    final l10n = context.l10n;
    final p = context.pal;
    return _fields([
      _field(l10n.fieldProtein, _proGCtrl, p.protein, 'g'),
      _field(_carbsLabel, _carbGCtrl, p.carbs, 'g'),
      _field(l10n.fieldFat, _fatGCtrl, p.fat, 'g'),
      _readonlyCard(l10n.calculatedCalories, '$_calcCalories kcal', p.primary),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final p = context.pal;
    final calculator = PtButton(
      label: l10n.goalsCalcTdee,
      icon: Icons.calculate_outlined,
      tone: PtButtonTone.soft,
      expand: !PlatformCaps.desktop,
      onPressed: () => TdeeCalculatorSheet.show(context),
    );
    final save = PtButton(
      label: l10n.goalsSaveBtn,
      icon: Icons.check_rounded,
      expand: !PlatformCaps.desktop,
      haptic: true,
      loading: _saving,
      onPressed: _saving ? null : _save,
    );
    return PtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Preview(_pending),
          const SizedBox(height: 14),
          if (!PlatformCaps.desktop) ...[
            calculator,
            const SizedBox(height: 14),
          ],
          // ── Mode toggle ────────────────────────────────────────
          PtSegmented<_GoalMode>(
            segments: [
              PtSegment(_GoalMode.manual, l10n.goalModeManual),
              PtSegment(_GoalMode.percentages, l10n.goalModePercent),
              PtSegment(
                _GoalMode.macrosToCalories,
                l10n.goalModeMacros,
              ),
            ],
            selected: _mode,
            onChanged: (m) => setState(() => _mode = m),
          ),
          // ── Mode description ───────────────────────────────────
          AnimatedSwitcher(
            duration: Pt.base,
            child: Padding(
              key: ValueKey(_mode),
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(switch (_mode) {
                _GoalMode.manual => l10n.goalModeManualDesc,
                _GoalMode.percentages => l10n.goalModePercentDesc,
                _GoalMode.macrosToCalories => l10n.goalModeMacrosDesc,
              }, style: PtText.small(color: p.textMuted)),
            ),
          ),
          // ── Mode content ───────────────────────────────────────
          AnimatedSize(
            duration: Pt.base,
            curve: Pt.ease,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: Pt.base,
              transitionBuilder: (child, anim) =>
                  FadeTransition(opacity: anim, child: child),
              child: KeyedSubtree(
                key: ValueKey(_mode),
                child: switch (_mode) {
                  _GoalMode.manual => _manualMode(),
                  _GoalMode.percentages => _percentagesMode(),
                  _GoalMode.macrosToCalories => _macrosToCaloriesMode(),
                },
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (PlatformCaps.desktop)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 10,
              children: [calculator, save],
            )
          else
            save,
        ],
      ),
    );
  }
}

/// What Save would store: the calories, and how they are divided.
class _Preview extends StatelessWidget {
  const _Preview(this.goals);

  final NutritionGoals goals;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final (protein, carbs, fat) = (
      goals.proteinGrams,
      goals.carbsGrams,
      goals.fatGrams,
    );
    Widget ring(double size) => MacroSplitRing(
      protein: protein.toDouble(),
      carbs: carbs.toDouble(),
      fat: fat.toDouble(),
      size: size,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            child: Text(
              '${goals.dailyCalories}',
              style: PtText.number(Pt.desk(16, 22), color: p.text),
            ),
          ),
          Text('kcal', style: PtText.tiny(color: p.textMuted)),
        ],
      ),
    );
    if (!PlatformCaps.desktop) {
      return Row(
        children: [
          ring(72),
          const SizedBox(width: 14),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                PtTag(label: 'P ${protein}g', color: p.proteinInk),
                PtTag(label: 'C ${carbs}g', color: p.carbsInk),
                PtTag(label: 'F ${fat}g', color: p.fatInk),
              ],
            ),
          ),
        ],
      );
    }
    final kcal = protein * 4 + carbs * 4 + fat * 9;
    final percent = NumberFormat.percentPattern(dateLocaleOf(context));
    return LayoutBuilder(
      builder: (context, box) => Row(
        children: [
          ring(box.maxWidth < 340 ? 96 : 112),
          SizedBox(width: box.maxWidth < 340 ? 14 : 20),
          Expanded(
            child: Column(
              children: [
                for (final (label, grams, perGram, color) in [
                  (l10n.macroProtein, protein, 4, p.protein),
                  (l10n.macroCarbs, carbs, 4, p.carbs),
                  (l10n.macroFat, fat, 9, p.fat),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Icon(Icons.circle, size: 10, color: color),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OneLine(
                            label,
                            style: PtText.body(color: p.text),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$grams g',
                          style: PtText.number(14, color: p.text),
                        ),
                        SizedBox(
                          width: 42,
                          child: Text(
                            kcal == 0
                                ? ''
                                : percent.format(grams * perGram / kcal),
                            textAlign: TextAlign.end,
                            style: PtText.small(color: p.textMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The debug entry, or null in release. Spread with `...?` so a release build
/// inserts literally nothing.
List<Widget>? debugSection(BuildContext context) {
  final tile = debugToolsTile(context);
  if (tile == null) return null;
  return [const SizedBox(height: 24), tile];
}

/// The goals and settings of the phone. The Mac lays the same parts out over
/// two sections.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;

    var i = 0;
    Widget enter(Widget child) => FadeSlideIn(index: i++, child: child);

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32).capped(context),
        children: [
          SafeArea(
            left: false,
            right: false,
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 12),
              child: Text(l10n.navGoals, style: PtText.title(color: p.text)),
            ),
          ),

          // ── Premium banner ──────────────────────────────────────────────
          enter(
            ListenableBuilder(
              listenable: SubscriptionService.instance,
              builder: (context, _) => _PremiumBanner(
                isPremium: SubscriptionService.instance.isPremium,
              ),
            ),
          ),

          // ── Daily targets ───────────────────────────────────────────────
          PtSectionHeader(
            l10n.goalsDailyTargets,
            subtitle: l10n.goalsChooseHow,
          ),
          enter(const DailyTargets()),

          // ── Water tracking ──────────────────────────────────────────────
          PtSectionHeader(
            l10n.waterTrackingTitle,
            subtitle: l10n.waterTrackingSubtitle,
          ),
          enter(const WaterSetting()),

          // ── Fasting ─────────────────────────────────────────────────────
          PtSectionHeader(l10n.fastingTitle, subtitle: l10n.fastingSub),
          enter(const FastingSetting()),

          // ── Body weight ─────────────────────────────────────────────────
          PtSectionHeader(l10n.bodyWeight, subtitle: l10n.goalsWeightSubtitle),
          enter(const WeightUnitSetting()),
          const SizedBox(height: 10),
          enter(const WeightCard()),
          const SizedBox(height: 10),
          enter(const WeightPlanCard()),

          // ── Health sync (Premium) ───────────────────────────────────────
          PtSectionHeader(
            l10n.healthSync,
            subtitle: l10n.healthSyncSettingSubtitle,
          ),
          enter(const HealthSyncSetting()),

          // ── Reminders ───────────────────────────────────────────────────
          PtSectionHeader(l10n.reminderTitle, subtitle: l10n.reminderSubtitle),
          enter(const ReminderSetting()),

          // ── Appearance ──────────────────────────────────────────────────
          PtSectionHeader(
            l10n.appearanceTitle,
            subtitle: l10n.appearanceSubtitle,
          ),
          enter(const AppearanceSetting()),

          // ── Feedback ────────────────────────────────────────────────────
          PtSectionHeader(l10n.feedbackTitle, subtitle: l10n.feedbackBody),
          enter(const FeedbackSetting()),

          // ── Backup and export ───────────────────────────────────────────
          PtSectionHeader(
            l10n.dataExportTitle,
            subtitle: l10n.dataExportSubtitle,
          ),
          enter(
            BackupSetting(
              onBackUp: _backUp,
              onRestore: _restore,
              onExport: _exportCsv,
            ),
          ),
          // Debug tools — null in release, so this collapses to nothing in a
          // shipped build.
          ...?debugSection(context),

          // ── More from ZiBa ──────────────────────────────────────────────
          const SizedBox(height: 28),
          MoreFromZiba(
            selfId: 'platesimple',
            title: l10n.moreFromZiba,
            textColor: p.text,
            mutedColor: p.textMuted,
            cardColor: p.surface,
            borderColor: p.isDark ? p.border : p.surface,
          ),

          // ── About ───────────────────────────────────────────────────────
          const SizedBox(height: 24),
          const AboutPlate(),
        ],
      ),
    );
  }

  Future<void> _restore() async {
    final restored = await restoreBackup(context);
    if (restored == null || !mounted) return;
    if (remindersRefused(restored, context.read<FoodStore>())) {
      showNotificationsOffHint(context);
    }
  }

  /// Runs an export, anchored to the tapped row for the iPad popover, and
  /// reports a failure instead of letting it vanish.
  Future<void> _export(
    BuildContext tileContext,
    Future<void> Function(Rect? origin) run,
  ) async {
    final origin = ExportService.shareOriginOf(tileContext);
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.shareFailed;
    try {
      await run(origin);
    } catch (e) {
      debugPrint('[export] failed: $e');
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  /// Android's share menu can't simply keep a file on the phone, so there the
  /// app first asks where the backup should go. The iPhone's has "Save to
  /// Files".
  Future<void> _backUp(BuildContext tileContext) async {
    final l10n = context.l10n;
    final store = context.read<FoodStore>();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final here = await showBackupSheet(context);
      if (here == null || !tileContext.mounted) return;
      if (here) return _saveBackup(store);
    }
    await _export(
      tileContext,
      (origin) => ExportService.shareBackup(
        store.backup(),
        subject: l10n.backupSubject,
        sharePositionOrigin: origin,
      ),
    );
  }

  Future<void> _saveBackup(FoodStore store) async {
    final l10n = context.l10n;
    bool? saved;
    try {
      saved = await ExportService.saveBackup(store.backup());
    } catch (e) {
      debugPrint('[backup] cannot be saved: $e');
    }
    // Closing the window without saving needs no message.
    if (saved == false || !mounted) return;
    showPtToast(
      context,
      saved == null ? l10n.backupNotSaved : l10n.backupSaved,
      icon: saved == null
          ? Icons.error_outline_rounded
          : Icons.check_circle_rounded,
      tone: saved == null ? PtToastTone.warning : PtToastTone.success,
    );
  }

  Future<void> _exportCsv(BuildContext tileContext) {
    final store = context.read<FoodStore>();
    return _export(
      tileContext,
      (origin) => ExportService.exportCsv(
        entries: store.allEntries,
        weightLog: store.weightLog,
        activities: store.activities,
        sharePositionOrigin: origin,
      ),
    );
  }
}

/// Upgrade card for free users (opens the paywall), a quiet "member" card
/// for subscribers.
class _PremiumBanner extends StatelessWidget {
  const _PremiumBanner({required this.isPremium});
  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    const ink = Color(0xFF3A2606);
    return PtCard(
      onTap: isPremium
          ? null
          : () => PremiumScreen.show(context, source: 'goals_banner'),
      gradient: isPremium ? null : Pt.premiumGradient(p),
      color: isPremium ? p.freshSoft : null,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isPremium
                  ? p.fresh.withValues(alpha: 0.2)
                  : Colors.white.withValues(alpha: 0.35),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPremium
                  ? Icons.verified_rounded
                  : Icons.workspace_premium_rounded,
              color: isPremium ? p.primary : ink,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPremium
                      ? l10n.premiumBannerMemberTitle
                      : l10n.premiumBannerUpgradeTitle,
                  style: PtText.headline(color: isPremium ? p.text : ink),
                ),
                const SizedBox(height: 2),
                Text(
                  isPremium
                      ? l10n.premiumBannerMemberSub
                      : l10n.premiumBannerUpgradeSub,
                  style: PtText.small(
                    color: isPremium ? p.textMuted : ink.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          if (!isPremium) const Icon(Icons.chevron_right_rounded, color: ink),
        ],
      ),
    );
  }
}
