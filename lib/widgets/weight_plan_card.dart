import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/user_profile.dart';
import '../models/weight_plan.dart';
import '../screens/premium/premium_screen.dart';
import '../services/food_store.dart';
import '../services/subscription_service.dart';
import '../ui/kit.dart';
import '../utils/energy_math.dart';
import 'weight_plan_sheet.dart';

/// The target weight on the Goals tab: how far it is, about when it is
/// reached, and for Premium members the daily goal that follows from what
/// they really burn.
class WeightPlanCard extends StatelessWidget {
  const WeightPlanCard({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FoodStore>();
    final l10n = context.l10n;
    final p = context.pal;
    final plan = store.weightPlan;
    final profile = store.profileNow;
    if (plan == null || profile == null) {
      return PtCard(
        padding: EdgeInsets.zero,
        child: PtTile(
          key: const Key('weight_plan_start'),
          leading: IconBadge(Icons.flag_outlined, color: p.fresh, size: 40),
          title: l10n.targetWeight,
          subtitle: l10n.targetWeightSub,
          subtitleMaxLines: 6,
          trailing: Icon(Icons.chevron_right_rounded, color: p.textFaint),
          onTap: () => editWeightPlan(context),
        ),
      );
    }

    return ListenableBuilder(
      listenable: SubscriptionService.instance,
      builder: (context, _) {
        final now = DateTime.now();
        final premium = SubscriptionService.instance.isPremium;
        final advice = premium ? store.goalAdviceAt(now) : null;
        return PtCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
                child: _Target(
                  plan: plan,
                  profile: profile,
                  reached: store.targetReached,
                  check: advice?.check,
                  now: now,
                ),
              ),
              if (!store.targetReached) ...[
                const PtDivider(),
                if (advice == null)
                  const _AdaptiveTeaser()
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    child: _Adaptive(plan: plan, advice: advice),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Target extends StatelessWidget {
  const _Target({
    required this.plan,
    required this.profile,
    required this.reached,
    required this.check,
    required this.now,
  });

  final WeightPlan plan;
  final UserProfile profile;
  final bool reached;
  final EnergyCheck? check;
  final DateTime now;

  /// The day the target is reached: at the pace of the last weeks when that is
  /// known, else at the pace of the plan.
  DateTime? get _arrival => dayOfArrival(
    fromKg: profile.weightKg,
    toKg: plan.targetKg,
    kgPerWeek:
        check?.kgPerWeek ??
        planCalories(
          profile,
          maintenance: profile.tdee,
          kgPerWeek: plan.kgPerWeek,
        ).kgPerWeek,
    from: now,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final locale = dateLocaleOf(context);
    final unit = context.read<FoodStore>().weightUnit;
    final steady = plan.direction == WeightGoal.maintain;
    final arrival = _arrival;
    final small = PtText.small(color: p.textMuted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconBadge(Icons.flag_rounded, color: p.fresh, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.targetWeight, style: small),
                  Text(
                    unit.format(plan.targetKg, locale: locale),
                    style: PtText.number(20, color: p.text),
                  ),
                ],
              ),
            ),
            PtIconButton(
              key: const Key('weight_plan_edit'),
              icon: Icons.edit_outlined,
              tooltip: l10n.edit,
              background: Colors.transparent,
              onPressed: () => editWeightPlan(context),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: reached
              ? const Padding(
                  padding: EdgeInsets.only(top: 18),
                  child: _Reached(),
                )
              : steady
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l10n.targetWeightSteady, style: small),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12),
                    FillBar(
                      value: plan.progressAt(profile.weightKg),
                      color: p.fresh,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      children: [
                        Text(
                          l10n.targetWeightToGo(
                            unit.format(
                              (plan.targetKg - profile.weightKg).abs(),
                              locale: locale,
                            ),
                          ),
                          style: PtText.small(
                            color: p.text,
                            weight: FontWeight.w600,
                          ),
                        ),
                        if (arrival != null)
                          Text(
                            l10n.targetWeightAround(
                              comingDay(arrival, locale, now: now),
                            ),
                            style: small,
                          ),
                      ],
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// What somebody at their target weight can do next.
class _Reached extends StatelessWidget {
  const _Reached({this.onLater});

  /// Leaves the choice for later. Null where that makes no difference.
  final VoidCallback? onLater;

  /// Goes on with staying at this weight, and with what that takes to eat.
  Future<void> _keep(BuildContext context) async {
    final store = context.read<FoodStore>();
    final saved = context.l10n.goalsSavedSnack;
    final now = DateTime.now();
    final plan = store.weightPlan!, profile = store.profileNow!;
    final measured = SubscriptionService.instance.isPremium
        ? store.energyCheckAt(now)?.maintenance
        : null;
    final messenger = ScaffoldMessenger.maybeOf(context);
    await store.setWeightPlan(
      plan.staying(now),
      calories: planCalories(
        profile,
        maintenance: measured ?? profile.tdee,
        kgPerWeek: 0,
      ).kcal,
    );
    // This card is gone from Today by now, the page under it isn't.
    if (messenger != null && messenger.mounted) {
      showPtToast(
        messenger.context,
        saved,
        icon: Icons.check_circle_rounded,
        tone: PtToastTone.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Sprout(mood: SproutMood.celebrate, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n.targetWeightReached,
                style: PtText.headline(color: p.text),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _Choices(
          yes: l10n.targetWeightKeep,
          onYes: () => _keep(context),
          no: l10n.targetWeightNew,
          onNo: () => editWeightPlan(context, startOver: true),
          onLater: onLater,
        ),
      ],
    );
  }
}

class _AdaptiveTeaser extends StatelessWidget {
  const _AdaptiveTeaser();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    return PtTile(
      key: const Key('adaptive_goal_teaser'),
      leading: IconBadge(
        Icons.workspace_premium_rounded,
        color: p.premium,
        size: 40,
      ),
      title: l10n.adaptiveGoal,
      subtitle: l10n.adaptiveGoalSub,
      subtitleMaxLines: 9,
      trailing: Icon(Icons.chevron_right_rounded, color: p.textFaint),
      onTap: () => PremiumScreen.show(context, source: 'adaptive_goal'),
    );
  }
}

/// What the last weeks say about the daily goal.
class _Adaptive extends StatelessWidget {
  const _Adaptive({required this.plan, required this.advice});
  final WeightPlan plan;
  final GoalAdvice advice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final locale = dateLocaleOf(context);
    final check = advice.check;
    final small = PtText.small(color: p.textMuted);
    final title = Text(
      l10n.adaptiveGoal,
      style: PtText.tile(color: p.text).copyWith(fontWeight: FontWeight.w600),
    );

    if (check.mealsMissing) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          const SizedBox(height: 4),
          Text(l10n.adaptiveMealsMissing, style: small),
        ],
      );
    }

    if (!check.isReady) {
      Widget count(String Function(int, int) text, int have, int need) {
        final shown = math.min(have, need);
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                text(shown, need),
                style: PtText.small(color: p.text, weight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              FillBar(value: shown / need, color: p.primary, height: 6),
            ],
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          const SizedBox(height: 4),
          Text(l10n.adaptiveMeasuring, style: small),
          count(l10n.adaptiveMeals, check.mealDays, EnergyCheck.neededMealDays),
          count(
            l10n.adaptiveWeighIns,
            check.weighDays,
            EnergyCheck.neededWeighDays,
          ),
        ],
      );
    }

    final calories = advice.calories!;
    final unit = context.read<FoodStore>().weightUnit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title,
        const SizedBox(height: 4),
        Text(
          l10n.adaptiveBurns((check.maintenance! / 10).round() * 10),
          style: small,
        ),
        const SizedBox(height: 2),
        Text(
          l10n.adaptiveChange(
            unit.format(check.kgPerWeek!, signed: true, locale: locale),
          ),
          style: small,
        ),
        const SizedBox(height: 12),
        if (advice.differs) ...[
          Text(
            l10n.adaptiveNewGoal(calories.kcal),
            style: PtText.headline(color: p.text),
          ),
          if (calories.limited) ...[
            const SizedBox(height: 4),
            Text(l10n.targetWeightLimited, style: small),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: PtButton(
              key: const Key('adaptive_goal_use'),
              label: l10n.adaptiveUse,
              compact: true,
              haptic: true,
              onPressed: () => _useGoal(context, plan, calories.kcal),
            ),
          ),
        ] else ...[
          Row(
            children: [
              Icon(Icons.check_circle_rounded, size: 18, color: p.fresh),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.adaptiveFits,
                  style: PtText.small(color: p.text, weight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (advice.nextCheck.isAfter(DateTime.now())) ...[
            const SizedBox(height: 4),
            Text(
              l10n.adaptiveNextCheck(
                comingDay(advice.nextCheck, locale, now: DateTime.now()),
              ),
              style: small,
            ),
          ],
        ],
      ],
    );
  }
}

Future<void> _useGoal(BuildContext context, WeightPlan plan, int kcal) async {
  final store = context.read<FoodStore>();
  final saved = context.l10n.goalsSavedSnack;
  final messenger = ScaffoldMessenger.maybeOf(context);
  await store.setWeightPlan(plan.checked(DateTime.now()), calories: kcal);
  if (messenger != null && messenger.mounted) {
    showPtToast(
      messenger.context,
      saved,
      icon: Icons.check_circle_rounded,
      tone: PtToastTone.success,
    );
  }
}

/// Buttons that go under each other when they don't fit side by side.
class _Choices extends StatelessWidget {
  const _Choices({
    required this.yes,
    required this.onYes,
    required this.no,
    required this.onNo,
    this.onLater,
  });
  final String yes, no;
  final VoidCallback onYes, onNo;
  final VoidCallback? onLater;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      PtButton(label: yes, compact: true, haptic: true, onPressed: onYes),
      PtButton(
        label: no,
        tone: PtButtonTone.ghost,
        compact: true,
        onPressed: onNo,
      ),
      if (onLater case final onLater?)
        PtButton(
          label: context.l10n.notNow,
          tone: PtButtonTone.ghost,
          compact: true,
          onPressed: onLater,
        ),
    ],
  );
}

/// The target weight on Today, only when it has something to ask: the target
/// is reached, or it is time for another daily goal. Empty otherwise.
class WeightPlanCheckIn extends StatelessWidget {
  const WeightPlanCheckIn({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FoodStore>();
    final l10n = context.l10n;
    final p = context.pal;
    return ListenableBuilder(
      listenable: SubscriptionService.instance,
      builder: (context, _) {
        final Widget ask;
        final plan = store.weightPlan;
        void later() =>
            unawaited(store.setWeightPlan(plan!.checked(DateTime.now())));

        if (store.targetReached && store.userProfile != null) {
          // "Not now" holds until the next weigh-in.
          final answered = plan!.checkedAt;
          if (answered != null &&
              !answered.isBefore(store.latestWeight!.loggedAt)) {
            return const SizedBox.shrink();
          }
          ask = _Reached(onLater: later);
        } else {
          if (!SubscriptionService.instance.isPremium) {
            return const SizedBox.shrink();
          }
          final advice = store.goalAdviceAt(DateTime.now());
          if (advice == null || !advice.isDue) return const SizedBox.shrink();
          final kcal = advice.calories!.kcal;
          ask = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconBadge(Icons.flag_rounded, color: p.fresh, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.adaptiveNewGoal(kcal),
                          style: PtText.tile(
                            color: p.text,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.adaptiveDueSub(kcal),
                          style: PtText.small(color: p.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Choices(
                yes: l10n.adaptiveUse,
                onYes: () => _useGoal(context, plan!, kcal),
                no: l10n.notNow,
                onNo: later,
              ),
            ],
          );
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: PtCard(child: ask),
        );
      },
    );
  }
}
