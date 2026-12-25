import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/nutrition_goals.dart';
import '../../platform_caps.dart';
import '../../services/food_store.dart';
import '../../ui/kit.dart';
import '../../utils/number_input.dart';
import '../../widgets/field_pairs.dart';
import '../../widgets/restore_sheet.dart';
import '../home/app_home.dart';
import '../mac/mac_onboarding.dart';

enum _GoalMode { manual, percentages, macrosToCalories }

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _page = 0;

  /// The Mac's two steps share one frame, and the goals stay filled in when
  /// somebody goes back.
  final _goalsPage = GlobalKey<_GoalsPageState>();

  // Goal inputs — updated by _GoalsPage via callback
  int _calories = 2000;
  int _protein = 150;
  int _carbs = 200;
  int _fat = 65;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 2) {
      // With animations off, jump: nextPage() with Duration.zero finishes
      // inside DrivenScrollActivity's constructor and throws a
      // LateInitializationError on '_controller' (crashed on OnePlus phones
      // with "Remove animations" on).
      if (context.reduceMotion) {
        _pageController.jumpToPage(_page + 1);
      } else {
        _pageController.nextPage(duration: Pt.slow, curve: Pt.ease);
      }
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    final store = context.read<FoodStore>();
    await store.saveGoals(
      NutritionGoals(
        dailyCalories: _calories,
        proteinGrams: _protein,
        carbsGrams: _carbs,
        fatGrams: _fat,
      ),
    );
    await _openApp();
  }

  /// Somebody who comes from another phone. With their goals back there is
  /// nothing left to set up; an export of an older version has no goals.
  Future<void> _restore() async {
    final restored = await restoreBackup(context);
    if (restored == null || !mounted) return;
    if (restored.settings?.goals == null) {
      _next();
    } else {
      await _openApp();
    }
  }

  Future<void> _openApp() async {
    await context.read<FoodStore>().markOnboardingDone();
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(
      PlatformCaps.desktop
          ? PageRouteBuilder(
              transitionDuration: context.reduceMotion ? Duration.zero : Pt.slow,
              pageBuilder: (_, _, _) => appHome(),
              transitionsBuilder: (_, fade, _, child) =>
                  FadeTransition(opacity: fade, child: child),
            )
          : MaterialPageRoute(builder: (_) => appHome()),
    );
  }

  /// A Mac asks for notifications when a reminder is turned on, so there is
  /// no page about them.
  Widget _window() {
    final l10n = context.l10n;
    void goTo(int page) => setState(() => _page = page);
    return MacOnboarding(
      step: _page,
      steps: 2,
      onBack: _page == 0 ? null : () => goTo(0),
      picture: _page == 0
          ? const _PlatingHero()
          : MacGoalsPlate(
              NutritionGoals(
                dailyCalories: _calories,
                proteinGrams: _protein,
                carbsGrams: _carbs,
                fatGrams: _fat,
              ),
            ),
      title: _page == 0 ? l10n.welcomeTitle : l10n.onbSetGoalsTitle,
      body: _page == 0 ? l10n.macWelcome : l10n.onbSetGoalsSubtitle,
      actions: _page == 0
          ? [
              PtButton(
                label: l10n.getStarted,
                icon: Icons.arrow_forward_rounded,
                expand: true,
                onPressed: () => goTo(1),
              ),
              PtButton(
                key: const Key('onboarding_restore'),
                label: l10n.backupRestore,
                tone: PtButtonTone.ghost,
                expand: true,
                onPressed: () async {
                  final restored = await restoreBackup(context);
                  if (restored == null || !mounted) return;
                  restored.settings?.goals == null ? goTo(1) : _openApp();
                },
              ),
            ]
          : [
              PtButton(
                label: l10n.letsGo,
                icon: Icons.restaurant_rounded,
                expand: true,
                onPressed: () => _goalsPage.currentState?._continue(),
              ),
            ],
      child: Visibility(
        visible: _page == 1,
        maintainState: true,
        child: _GoalsPage(
          key: _goalsPage,
          onChanged: (c, p, carbs, f) => setState(() {
            _calories = c;
            _protein = p;
            _carbs = carbs;
            _fat = f;
          }),
          onNext: _finish,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (PlatformCaps.desktop) return _window();
    final p = context.pal;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  _WelcomePage(onNext: _next, onRestore: _restore),
                  _GoalsPage(
                    onChanged: (c, p, carbs, f) => setState(() {
                      _calories = c;
                      _protein = p;
                      _carbs = carbs;
                      _fat = f;
                    }),
                    onNext: _next,
                  ),
                  _PermissionsPage(onFinish: _finish),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 20, top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (i) => AnimatedContainer(
                    duration: Pt.base,
                    curve: Pt.spring,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _page == i ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _page == i ? p.primary : p.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.onNext, required this.onRestore});
  final VoidCallback onNext;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28).capped(context),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              const _PlatingHero(),
              const SizedBox(height: 28),
              FadeSlideIn(
                index: 3,
                child: WholeWords(
                  l10n.welcomeTitle,
                  style: PtText.display(color: p.text),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 12),
              FadeSlideIn(
                index: 4,
                child: Text(
                  l10n.welcomeSubtitle,
                  style: PtText.body(color: p.textMuted).copyWith(height: 1.55),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 36),
              FadeSlideIn(
                index: 5,
                child: PtButton(
                  label: l10n.getStarted,
                  icon: Icons.arrow_forward_rounded,
                  expand: true,
                  haptic: true,
                  onPressed: onNext,
                ),
              ),
              const SizedBox(height: 6),
              FadeSlideIn(
                index: 6,
                child: PtButton(
                  key: const Key('onboarding_restore'),
                  label: l10n.backupRestore,
                  tone: PtButtonTone.ghost,
                  expand: true,
                  onPressed: onRestore,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

/// The welcome picture: the plate fills like the Today ring, Sprout pops up
/// in the middle and a few ingredients hop in around it.
class _PlatingHero extends StatelessWidget {
  const _PlatingHero();

  static const _foods = ['🥑', '🍓', '🥕', '🍞', '🥚', '🫐'];

  @override
  Widget build(BuildContext context) {
    const size = 220.0;
    return ExcludeSemantics(
      child: SizedBox(
        width: size + 70,
        height: size + 50,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const PlateRing(
              value: 0.72,
              size: size,
              stroke: 16,
              child: PopIn(
                delay: Duration(milliseconds: 300),
                child: Sprout(mood: SproutMood.happy, size: 96),
              ),
            ),
            for (var i = 0; i < _foods.length; i++)
              Align(
                alignment: Alignment(
                  math.cos(-math.pi / 2 + i * math.pi / 3 + 0.5) * 1.0,
                  math.sin(-math.pi / 2 + i * math.pi / 3 + 0.5) * 1.0,
                ),
                child: PopIn(
                  delay: Duration(milliseconds: 450 + i * 110),
                  child: Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: context.pal.surface,
                      shape: BoxShape.circle,
                      boxShadow: Pt.shadow(context.pal, 0.6),
                    ),
                    child: Text(
                      _foods[i],
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GoalsPage extends StatefulWidget {
  const _GoalsPage({super.key, required this.onChanged, required this.onNext});
  final void Function(int c, int p, int carbs, int f) onChanged;
  final VoidCallback onNext;

  @override
  State<_GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<_GoalsPage> {
  _GoalMode _mode = _GoalMode.manual;

  // Manual
  final _calCtrl = TextEditingController(text: '2000');
  final _proCtrl = TextEditingController(text: '150');
  final _carbCtrl = TextEditingController(text: '200');
  final _fatCtrl = TextEditingController(text: '65');

  // Percentage mode
  final _calPctCtrl = TextEditingController(text: '2000');
  final _proPctCtrl = TextEditingController(text: '30');
  final _carbPctCtrl = TextEditingController(text: '40');
  final _fatPctCtrl = TextEditingController(text: '30');

  // Macros → calories
  final _proGCtrl = TextEditingController(text: '150');
  final _carbGCtrl = TextEditingController(text: '200');
  final _fatGCtrl = TextEditingController(text: '65');

  @override
  void initState() {
    super.initState();
    for (final c in [
      _calPctCtrl,
      _proPctCtrl,
      _carbPctCtrl,
      _fatPctCtrl,
      _proGCtrl,
      _carbGCtrl,
      _fatGCtrl,
      _calCtrl,
      _proCtrl,
      _carbCtrl,
      _fatCtrl,
    ]) {
      c.addListener(() => setState(() => _notify()));
    }
    // _notify() calls widget.onChanged, which is the parent's setState. This
    // runs inside initState — i.e. during the parent's build — and a
    // descendant marking an ancestor dirty mid-build throws
    // "setState() or markNeedsBuild() called during build". The assert is
    // compiled out of release, so users never saw the red screen, but
    // onboarding was unusable in a debug build. Push the first notify to
    // after the frame; the listeners above are fine, they fire on input.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _notify();
    });
  }

  @override
  void dispose() {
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

  // ── Derived ─────────────────────────────────────────────────────────────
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

  /// The four numbers the current mode resolves to.
  (int, int, int, int) get _values => switch (_mode) {
    _GoalMode.manual => (
      parseWhole(_calCtrl.text) ?? 0,
      parseWhole(_proCtrl.text) ?? 0,
      parseWhole(_carbCtrl.text) ?? 0,
      parseWhole(_fatCtrl.text) ?? 0,
    ),
    _GoalMode.percentages => (
      _pctCalories,
      _calcProteinG,
      _calcCarbsG,
      _calcFatG,
    ),
    _GoalMode.macrosToCalories => (
      _calcCalories,
      _macroProteinG,
      _macroCarbsG,
      _macroFatG,
    ),
  };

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

  void _continue() {
    final (c, p, carbs, f) = _values;
    final goals = NutritionGoals(
      dailyCalories: c,
      proteinGrams: p,
      carbsGrams: carbs,
      fatGrams: f,
    );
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
    widget.onNext();
  }

  void _notify() {
    final (c, p, carbs, f) = _values;
    widget.onChanged(c, p, carbs, f);
  }

  // ── Widgets ─────────────────────────────────────────────────────────────
  Widget _field(
    String label,
    TextEditingController ctrl,
    Color accent, [
    String suffix = '',
  ]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: TextField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix.isEmpty ? null : suffix,
          isDense: true,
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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

  /// A field of the percentage mode with what it comes to below it.
  Widget _pctField(Widget field, String hint, Color ink) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      field,
      Padding(
        padding: const EdgeInsets.only(left: 12, bottom: 2),
        child: Text(hint, style: PtText.tiny(color: ink)),
      ),
    ],
  );

  /// Two fields next to each other leave no room for the whole word.
  String get _carbsLabel => PlatformCaps.desktop
      ? context.l10n.macroCarbs
      : context.l10n.fieldCarbohydrates;

  Widget _pctSumIndicator() {
    final l10n = context.l10n;
    final p = context.pal;
    final sum = _pctSum.round();
    final ok = sum == 100;
    final color = ok ? p.primary : p.dangerInk;
    return AnimatedContainer(
      duration: Pt.base,
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: ok ? p.freshSoft : p.dangerSoft,
        borderRadius: BorderRadius.circular(Pt.rSm),
      ),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
            color: color,
            size: 16,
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

  /// How the goals are given, and the fields for it.
  List<Widget> _inputs() {
    final l10n = context.l10n;
    final p = context.pal;
    return [
      // Mode toggle
      PtSegmented<_GoalMode>(
        segments: [
          PtSegment(_GoalMode.manual, l10n.goalModeManual),
          PtSegment(_GoalMode.percentages, l10n.goalModePercent),
          PtSegment(_GoalMode.macrosToCalories, l10n.goalModeMacros),
        ],
        selected: _mode,
        onChanged: (m) => setState(() {
          _mode = m;
          _notify();
        }),
      ),
      const SizedBox(height: 8),
      AnimatedSwitcher(
        duration: Pt.base,
        layoutBuilder: PlatformCaps.desktop
            ? (child, old) => Stack(
                alignment: AlignmentDirectional.topStart,
                children: [...old, ?child],
              )
            : AnimatedSwitcher.defaultLayoutBuilder,
        child: Text(
          switch (_mode) {
            _GoalMode.manual => l10n.goalModeManualDesc,
            _GoalMode.percentages => l10n.goalModePercentDesc,
            _GoalMode.macrosToCalories => l10n.goalModeMacrosDesc,
          },
          key: ValueKey(_mode),
          style: PtText.small(color: p.textMuted),
        ),
      ),
      const SizedBox(height: 10),

      // Mode content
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
              _GoalMode.manual => FieldPairs([
                _field(l10n.fieldCalories, _calCtrl, p.fresh, 'kcal'),
                _field(l10n.fieldProtein, _proCtrl, p.protein, 'g'),
                _field(_carbsLabel, _carbCtrl, p.carbs, 'g'),
                _field(l10n.fieldFat, _fatCtrl, p.fat, 'g'),
              ]),
              _GoalMode.percentages => Column(
                children: [
                  FieldPairs([
                    _field(
                      l10n.fieldDailyCalories,
                      _calPctCtrl,
                      p.fresh,
                      'kcal',
                    ),
                    _pctField(
                      _field(l10n.fieldProteinPct, _proPctCtrl, p.protein, '%'),
                      l10n.pctHintProtein(_calcProteinG),
                      p.proteinInk,
                    ),
                    _pctField(
                      _field(l10n.fieldCarbsPct, _carbPctCtrl, p.carbs, '%'),
                      l10n.pctHintCarbs(_calcCarbsG),
                      p.carbsInk,
                    ),
                    _pctField(
                      _field(l10n.fieldFatPct, _fatPctCtrl, p.fat, '%'),
                      l10n.pctHintFat(_calcFatG),
                      p.fatInk,
                    ),
                  ]),
                  _pctSumIndicator(),
                ],
              ),
              _GoalMode.macrosToCalories => FieldPairs([
                _field(l10n.fieldProtein, _proGCtrl, p.protein, 'g'),
                _field(_carbsLabel, _carbGCtrl, p.carbs, 'g'),
                _field(l10n.fieldFat, _fatGCtrl, p.fat, 'g'),
                _readonlyCard(
                  l10n.calculatedCalories,
                  '$_calcCalories kcal',
                  p.primary,
                ),
              ]),
            },
          ),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (PlatformCaps.desktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _inputs(),
      );
    }
    final l10n = context.l10n;
    final p = context.pal;
    final (cal, pro, carb, fat) = _values;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 16,
      ).capped(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.onbSetGoalsTitle,
                      style: PtText.title(color: p.text),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.onbSetGoalsSubtitle,
                      style: PtText.small(color: p.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Live preview of the plate being set.
              MacroSplitRing(
                protein: pro.toDouble(),
                carbs: carb.toDouble(),
                fat: fat.toDouble(),
                size: 76,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      child: Text(
                        '$cal',
                        style: PtText.number(16, color: p.text),
                      ),
                    ),
                    Text('kcal', style: PtText.tiny(color: p.textMuted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          ..._inputs(),

          const SizedBox(height: 22),
          PtButton(
            label: l10n.continueLabel,
            icon: Icons.arrow_forward_rounded,
            expand: true,
            onPressed: _continue,
          ),
        ],
      ),
    );
  }
}

class _PermissionsPage extends StatelessWidget {
  const _PermissionsPage({required this.onFinish});
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28).capped(context),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: p.honeySoft,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Sprout(mood: SproutMood.happy, size: 96),
                  ),
                  Positioned(
                    right: -4,
                    top: 4,
                    child: PopIn(
                      delay: const Duration(milliseconds: 200),
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: p.honey,
                          shape: BoxShape.circle,
                          border: Border.all(color: p.bg, width: 4),
                        ),
                        child: const Icon(
                          Icons.notifications_active_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Text(
                l10n.onbStayOnTrackTitle,
                textAlign: TextAlign.center,
                style: PtText.display(color: p.text).copyWith(fontSize: 26),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.onbStayOnTrackBody,
                style: PtText.body(color: p.textMuted).copyWith(height: 1.55),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 36),
              PtButton(
                label: l10n.letsGo,
                icon: Icons.restaurant_rounded,
                expand: true,
                haptic: true,
                onPressed: onFinish,
              ),
              const SizedBox(height: 6),
              PtButton(
                label: l10n.skipForNow,
                tone: PtButtonTone.ghost,
                color: p.textMuted,
                onPressed: onFinish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
