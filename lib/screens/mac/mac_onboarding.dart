import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../models/nutrition_goals.dart';
import '../../ui/kit.dart';
import 'mac_pane.dart';

/// The first start in a window: a picture on the left, the words, the fields
/// and the buttons beside it. Return goes on, Escape goes back.
class MacOnboarding extends StatelessWidget {
  const MacOnboarding({
    super.key,
    required this.step,
    required this.steps,
    required this.onBack,
    required this.picture,
    required this.title,
    required this.body,
    required this.actions,
    required this.child,
  });

  final int step;
  final int steps;
  final VoidCallback? onBack;
  final Widget picture;
  final String title;
  final String body;
  final List<Widget> actions;

  /// What the step asks, between the words and the buttons.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final motion = context.reduceMotion ? Duration.zero : Pt.slow;
    final left = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.freshSoft, p.bgDeep],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: AnimatedSwitcher(
            duration: motion,
            child: FittedBox(
              key: ValueKey(step),
              fit: BoxFit.scaleDown,
              child: picture,
            ),
          ),
        ),
      ),
    );
    final right = Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(32, 40, 32, 8),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (box.maxHeight - 48).clamp(0, double.infinity),
                ),
                child: Center(
                  child: SizedBox(
                    width: 400,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(title, style: PtText.display(color: p.text)),
                        const SizedBox(height: 8),
                        Text(
                          body,
                          style: PtText.body(
                            color: p.textMuted,
                          ).copyWith(height: 1.5),
                        ),
                        const SizedBox(height: 24),
                        child,
                        const SizedBox(height: 20),
                        for (final action in actions) ...[
                          action,
                          const SizedBox(height: 6),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: SizedBox(
            height: 36,
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: onBack == null
                        ? null
                        : PtButton(
                            label: context.l10n.macBack,
                            icon: Icons.arrow_back_rounded,
                            tone: PtButtonTone.ghost,
                            compact: true,
                            color: p.textMuted,
                            onPressed: onBack,
                          ),
                  ),
                ),
                for (var i = 0; i < steps; i++)
                  AnimatedContainer(
                    duration: Pt.base,
                    curve: Pt.ease,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == step ? 22 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: i == step ? p.primary : p.border,
                      borderRadius: BorderRadius.circular(Pt.rPill),
                    ),
                  ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ],
    );
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): ?onBack},
      child: Focus(
        autofocus: true,
        skipTraversal: true,
        child: DefaultActionScope(
          child: MacScaffold(
            body: LayoutBuilder(
              builder: (context, box) => Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: (box.maxWidth * 0.42).clamp(290, 640),
                    child: left,
                  ),
                  Expanded(child: right),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The plate as the goals divide it, growing along with what is typed.
class MacGoalsPlate extends StatelessWidget {
  const MacGoalsPlate(this.goals, {super.key});
  final NutritionGoals goals;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    return Column(
      children: [
        MacroSplitRing(
          protein: goals.proteinGrams.toDouble(),
          carbs: goals.carbsGrams.toDouble(),
          fat: goals.fatGrams.toDouble(),
          size: 220,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${goals.dailyCalories}',
                style: PtText.number(38, color: p.text),
              ),
              Text('kcal', style: PtText.body(color: p.textMuted)),
            ],
          ),
        ),
        const SizedBox(height: 26),
        SizedBox(
          width: 220,
          child: Column(
            children: [
              for (final (label, grams, color) in [
                (l10n.macroProtein, goals.proteinGrams, p.protein),
                (l10n.macroCarbs, goals.carbsGrams, p.carbs),
                (l10n.macroFat, goals.fatGrams, p.fat),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 10, color: color),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OneLine(
                          label,
                          style: PtText.body(color: p.text),
                        ),
                      ),
                      Text('$grams g', style: PtText.number(14, color: p.text)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
