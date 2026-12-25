import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/food_entry.dart';
import '../../models/nutrition_goals.dart';
import '../../models/report.dart';
import '../../services/food_store.dart';
import '../../services/subscription_service.dart';
import '../../ui/kit.dart';
import '../../widgets/adherence.dart';
import '../../widgets/nutrient_facts.dart';
import '../premium/premium_screen.dart';

/// The way to the [ReportScreen] in the history. Without Premium it says what
/// a report is and opens the Premium screen.
class ReportTile extends StatelessWidget {
  const ReportTile({super.key, this.onOpen});

  /// Opens the report somewhere else than on a screen of its own.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: SubscriptionService.instance,
    builder: (context, _) {
      final l10n = context.l10n;
      final p = context.pal;
      final premium = SubscriptionService.instance.isPremium;
      return PtCard(
        padding: EdgeInsets.zero,
        child: PtTile(
          key: const Key('report_tile'),
          leading: IconBadge(
            premium ? Icons.insights_rounded : Icons.workspace_premium_rounded,
            color: premium ? p.primary : p.premium,
          ),
          title: l10n.reportTitle,
          subtitle: l10n.reportSub,
          subtitleMaxLines: 9,
          trailing: Icon(Icons.chevron_right_rounded, color: p.textFaint),
          onTap: () {
            if (!premium) {
              PremiumScreen.show(context, source: 'report');
            } else if (onOpen case final open?) {
              open();
            } else {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ReportScreen()));
            }
          },
        ),
      );
    },
  );
}

/// What the diary says about the last 30 days, 3 months or year.
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  ReportPeriod _period = ReportPeriod.month;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final store = context.watch<FoodStore>();
    final report = Report.of(
      store.allEntries,
      period: _period,
      now: DateTime.now(),
    );
    final parts = ReportParts(l10n, store, report);
    final cards = [
      parts.average,
      parts.meals,
      parts.weekdays,
      ?parts.nutrients,
      ?parts.foods,
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32).capped(context),
        children: [
          ReportPeriodPicker(
            selected: _period,
            onChanged: (v) => setState(() => _period = v),
          ),
          const SizedBox(height: 14),
          if (!report.hasEnough)
            PtEmptyState(
              mood: SproutMood.sleepy,
              title: l10n.reportEmptyTitle,
              body: l10n.reportEmptyBody,
            )
          else ...[
            for (final (i, card) in cards.indexed) ...[
              FadeSlideIn(key: ValueKey((_period, i)), index: i, child: card),
              const SizedBox(height: 14),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l10n.reportNote,
                style: PtText.small(color: p.textMuted),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ReportPeriodPicker extends StatelessWidget {
  const ReportPeriodPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });
  final ReportPeriod selected;
  final ValueChanged<ReportPeriod> onChanged;

  @override
  Widget build(BuildContext context) => PtSegmented<ReportPeriod>(
    segments: [
      PtSegment(ReportPeriod.month, context.l10n.weightTrendDays(30)),
      PtSegment(ReportPeriod.quarter, context.l10n.reportMonths(3)),
      PtSegment(ReportPeriod.year, context.l10n.reportMonths(12)),
    ],
    selected: selected,
    onChanged: onChanged,
  );
}

/// The cards of a report, for one column or for more.
class ReportParts {
  ReportParts(AppLocalizations l10n, FoodStore store, Report report)
    : average = _AverageCard(report: report, goals: store.goals),
      meals = _MealsCard(report: report),
      weekdays = _WeekdaysCard(report: report, goal: store.goals.dailyCalories),
      nutrients = report.nutrients.values.any((t) => !t.isUnknown)
          ? _ReportCard(
              title: l10n.nutrientsTitle,
              child: NutrientTotals(
                totals: report.nutrients,
                reference: !(store.userProfile?.isMinor ?? false),
              ),
            )
          : null,
      foods = report.foods.isEmpty ? null : _FoodsCard(report: report);

  final Widget average, meals, weekdays;
  final Widget? nutrients, foods;
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => PtCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: WholeWords(
            title,
            style: PtText.headline(color: context.pal.text),
          ),
        ),
        child,
      ],
    ),
  );
}

/// The average day: calories against the goal, the change since the period
/// before, the chart and the macros.
class _AverageCard extends StatelessWidget {
  const _AverageCard({required this.report, required this.goals});
  final Report report;
  final NutritionGoals goals;

  /// Closer than this is the same.
  static const _sameKcal = 25;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final locale = dateLocaleOf(context);
    final whole = NumberFormat.decimalPattern(locale);
    final goal = goals.dailyCalories;
    final change = switch (report.previousCalories) {
      final before? => (report.calories - before).round(),
      null => null,
    };
    // A year is told in months, everything else in days.
    final edge = report.period == ReportPeriod.year
        ? DateFormat.yMMM(locale)
        : DateFormat.MMMd(locale);
    return _ReportCard(
      title: l10n.reportPerDay,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: AnimatedCount(
              value: report.calories,
              format: (v) => '${whole.format(v.round())}\u00a0kcal',
              style: PtText.number(28, color: p.text),
            ),
          ),
          if (change != null)
            Text(
              change.abs() < _sameKcal
                  ? l10n.reportSame
                  : change > 0
                  ? l10n.reportMore(whole.format(change))
                  : l10n.reportLess(whole.format(-change)),
              style: PtText.small(color: p.textMuted),
            ),
          const SizedBox(height: 14),
          _Bars(
            values: [for (final bar in report.bars) bar.calories],
            goal: goal,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  edge.format(report.from),
                  style: PtText.tiny(color: p.textMuted),
                ),
              ),
              Expanded(
                child: Text(
                  edge.format(report.to),
                  textAlign: TextAlign.end,
                  style: PtText.tiny(color: p.textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Row(label: l10n.reportLoggedDays, value: whole.format(report.days)),
          const PtDivider(indent: 0),
          _Row(
            label: l10n.reportOnGoal(whole.format(goal)),
            value: whole.format(report.daysOnGoal(goal)),
          ),
          for (final (label, color, grams, target) in [
            (l10n.macroProtein, p.protein, report.protein, goals.proteinGrams),
            (l10n.macroCarbs, p.carbs, report.carbs, goals.carbsGrams),
            (l10n.macroFat, p.fat, report.fat, goals.fatGrams),
          ]) ...[
            const PtDivider(indent: 0),
            _Row(
              label: label,
              value: '${grams.round()} / $target g',
              below: FillBar(
                value: target > 0 ? grams / target : 0,
                color: color,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The calories of an average day, meal by meal.
class _MealsCard extends StatelessWidget {
  const _MealsCard({required this.report});
  final Report report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final locale = dateLocaleOf(context);
    final whole = NumberFormat.decimalPattern(locale);
    final share = NumberFormat.percentPattern(locale);
    return _ReportCard(
      title: l10n.reportByMeal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          for (final meal in MealType.values) ...[
            if (meal.index > 0) const PtDivider(indent: 0),
            _Row(
              label: meal.localizedLabel(l10n),
              detail: share.format(report.meals[meal]! / report.calories),
              value: '${whole.format(report.meals[meal]!.round())}\u00a0kcal',
              below: FillBar(
                value: report.meals[meal]! / report.calories,
                color: p.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The average of each weekday, from the day a week starts on here.
class _WeekdaysCard extends StatelessWidget {
  const _WeekdaysCard({required this.report, required this.goal});
  final Report report;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final locale = dateLocaleOf(context);
    final whole = NumberFormat.decimalPattern(locale);
    // 0 is Sunday here, and in DateTime Sunday is 7.
    final first = firstWeekdayOf(context);
    final order = [for (var i = 0; i < 7; i++) (first + i + 6) % 7 + 1];
    // 1 January 2024 was a Monday.
    DateTime dayOf(int weekday) => DateTime(2024, 1, weekday);
    return _ReportCard(
      title: l10n.reportByWeekday,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 14),
          _Bars(
            values: [for (final day in order) report.weekdays[day]],
            goal: goal,
            semanticLabels: [
              for (final day in order)
                '${DateFormat.EEEE(locale).format(dayOf(day))}: '
                    '${switch (report.weekdays[day]) {
                      final kcal? => '${whole.format(kcal.round())} kcal',
                      null => '–',
                    }}',
            ],
          ),
          const SizedBox(height: 6),
          ExcludeSemantics(
            child: Row(
              children: [
                for (final day in order)
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          weekdayLetter(dayOf(day), locale),
                          style: PtText.tiny(color: p.textMuted),
                        ),
                        // The gap keeps the numbers apart on small phones.
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              switch (report.weekdays[day]) {
                                final kcal? => whole.format(kcal.round()),
                                null => '–',
                              },
                              style: PtText.tiny(
                                color: p.text,
                                weight: FontWeight.w600,
                              ),
                            ),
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

/// What was logged most often.
class _FoodsCard extends StatelessWidget {
  const _FoodsCard({required this.report});
  final Report report;

  @override
  Widget build(BuildContext context) => _ReportCard(
    title: context.l10n.reportFoods,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        for (final (i, food) in report.foods.indexed) ...[
          if (i > 0) const PtDivider(indent: 0),
          _Row(label: food.name, detail: food.brand, value: '${food.times}×'),
        ],
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.detail = '',
    this.below,
  });
  final String label, value, detail;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WholeWords(
                        label,
                        maxLines: 3,
                        style: PtText.body(color: p.text),
                      ),
                      if (detail.isNotEmpty)
                        Text(
                          detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PtText.small(color: p.textMuted),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  value,
                  style: PtText.body(color: p.text, weight: FontWeight.w600),
                ),
              ],
            ),
            if (below != null) ...[const SizedBox(height: 6), below!],
          ],
        ),
      ),
    );
  }
}

/// Bars against the goal, which is the dashed line. A bar without days is only
/// its foot.
class _Bars extends StatelessWidget {
  const _Bars({required this.values, required this.goal, this.semanticLabels});
  final List<double?> values;
  final int goal;
  final List<String>? semanticLabels;

  static const _height = 110.0;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final top = [goal * 1.15, ...values.nonNulls].reduce(max);
    final gap = values.length > 14 ? 1.5 : 4.0;
    final bars = SizedBox(
      height: _height,
      child: Stack(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, value) in values.indexed)
                Expanded(
                  child: Semantics(
                    container: true,
                    label: semanticLabels?[i],
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(
                        begin: context.reduceMotion ? null : 0,
                        end: value == null ? 3 : max(6, _height * value / top),
                      ),
                      duration: Pt.fill,
                      curve: Pt.ease,
                      builder: (context, height, _) => Container(
                        height: height,
                        margin: EdgeInsets.symmetric(horizontal: gap),
                        decoration: BoxDecoration(
                          color: adherenceColor(p, value ?? 0, goal.toDouble()),
                          borderRadius: BorderRadius.circular(
                            values.length > 14 ? 3 : 7,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: _height * goal / top,
            child: DashedLine(color: p.textMuted),
          ),
        ],
      ),
    );
    return semanticLabels == null ? ExcludeSemantics(child: bars) : bars;
  }
}
