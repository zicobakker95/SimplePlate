import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/food_entry.dart';
import '../../services/food_store.dart';
import '../../ui/kit.dart';
import '../../utils/meal_time.dart';
import '../../widgets/activity_section.dart';
import '../../widgets/adherence.dart';
import '../../widgets/fasting_card.dart';
import '../../widgets/nutrient_facts.dart';
import '../../widgets/plate_card.dart';
import '../../widgets/share_card.dart';
import '../../widgets/water_card.dart';
import '../../widgets/weight_card.dart';
import '../../widgets/weight_plan_card.dart';
import '../home/diary_watch.dart';
import 'food_search_panel.dart';
import 'mac_desk.dart';
import 'mac_meals.dart';
import 'mac_pane.dart';

/// From this width the day, what it adds up to and the food list stand side
/// by side; in a narrower one the list takes the place of the totals while
/// food is being added.
const _threeColumnsFrom = 1180.0;

/// How the width of the pane is divided. The food list is only a column of
/// its own when there are three.
class _Columns {
  const _Columns._(this.gap, this.meals, this.day, this.food);

  factory _Columns.of(double width) {
    final room = width - 2 * macGutter(width);
    if (width >= _threeColumnsFrom) {
      // Beyond this the lines only get longer, not better.
      final total = room.clamp(0.0, 1500.0);
      const gap = 24.0;
      final day = (total * 0.27).clamp(300.0, 380.0);
      final food = (total * 0.29).clamp(330.0, 440.0);
      return _Columns._(gap, total - day - food - 2 * gap, day, food);
    }
    final gap = width < kMacNarrowPane ? 16.0 : 24.0;
    final day = (room * 0.4).clamp(300.0, 380.0);
    return _Columns._(gap, room - day - gap, day, null);
  }

  final double gap;
  final double meals;
  final double day;
  final double? food;

  double get total => meals + gap + day + (food == null ? 0 : gap + food!);
}

/// The day on the Mac: its meals, beside them the ring, the macros and the
/// trackers, and the food search always at hand.
class MacToday extends StatefulWidget {
  const MacToday({super.key});

  @override
  State<MacToday> createState() => _MacTodayState();
}

class _MacTodayState extends State<MacToday> with DiaryWatch {
  /// The plate stands in the right half here.
  @override
  Offset get plateOrigin => const Offset(0.72, 0.3);
  @override
  Offset get waterOrigin => const Offset(0.72, 0.6);

  @override
  Widget build(BuildContext context) {
    final desk = context.watch<MacDesk>();
    final store = context.watch<FoodStore>();
    watchDiary(
      store,
      (store.todayCalories() - store.todayBurned()).clamp(0, double.infinity),
    );

    return LayoutBuilder(
      builder: (context, box) {
        final columns = _Columns.of(box.maxWidth);
        // The scroll bars and the shadows stand in the space between.
        final bleed = columns.gap / 2;
        return Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: columns.total + 2 * bleed,
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        bleed,
                        kMacTitleBar + 4,
                        bleed,
                        14,
                      ),
                      child: _DayHeader(
                        desk: desk,
                        store: store,
                        onCopyYesterday: copyYesterday,
                        onCopyToToday: () => _copy(desk.entries),
                      ),
                    ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ScrollColumn(
                            key: ValueKey(desk.shownDay),
                            width: columns.meals,
                            gutter: bleed,
                            children: _meals(desk, store),
                          ),
                          if (columns.food == null)
                            _SharedColumn(
                              desk: desk,
                              width: columns.day,
                              gutter: bleed,
                              summary: _summary(desk, store),
                            )
                          else ...[
                            ScrollColumn(
                              width: columns.day,
                              gutter: bleed,
                              children: _summary(desk, store),
                            ),
                            _FoodColumn(
                              desk: desk,
                              width: columns.food!,
                              gutter: bleed,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned.fill(child: ConfettiLayer(controller: confetti)),
          ],
        );
      },
    );
  }

  /// Copies to today, wherever the window is.
  void _copy(List<FoodEntry> entries) {
    final today = context.read<MacDesk>().isToday;
    copyToToday(entries, message: today ? null : context.l10n.copiedToToday);
  }

  List<Widget> _meals(MacDesk desk, FoodStore store) {
    final now = DateTime.now();
    final entries = desk.entries;
    final yesterday = store.yesterdayEntries;
    return [
      _WeekStrip(desk: desk, store: store),
      const SizedBox(height: 12),
      if (desk.isToday && store.allEntries.isEmpty) ...[
        _FirstFood(onLog: desk.addFood),
        const SizedBox(height: 12),
      ],
      for (final meal in MealType.values)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: MacMealCard(
            meal: meal,
            entries: entries.where((e) => e.meal == meal).toList(),
            finder: desk.finder,
            isToday: desk.isToday,
            fresh: fresh,
            yesterday: desk.isToday && mealHasCome(meal, now)
                ? yesterday.where((e) => e.meal == meal).toList()
                : const [],
            onCopy: _copy,
            onLogAgain: desk.logAgain,
          ),
        ),
    ];
  }

  /// What the day adds up to. Water, fasting, weight and activity only know
  /// today.
  List<Widget> _summary(MacDesk desk, FoodStore store) {
    final entries = desk.entries;
    final goals = store.goals;
    double sum(double Function(FoodEntry e) of) =>
        entries.fold(0, (s, e) => s + of(e));
    final burned = store
        .activitiesForDay(desk.shownDay)
        .fold<double>(0, (s, a) => s + a.caloriesBurned);
    const gap = SizedBox(height: 12);
    return [
      PlateCard(
        consumed: sum((e) => e.calories),
        burned: burned,
        goal: goals.dailyCalories,
        protein: sum((e) => e.protein),
        carbs: sum((e) => e.carbs),
        fat: sum((e) => e.fat),
        proteinGoal: goals.proteinGrams,
        carbsGoal: goals.carbsGrams,
        fatGoal: goals.fatGrams,
        entryCount: entries.length,
      ),
      gap,
      if (desk.isToday) ...[
        const WeightPlanCheckIn(),
        if (store.waterEnabled) ...[WaterCard(goal: store.waterGoal), gap],
        if (store.showFasting) ...[const FastingCard(), gap],
        const WeightCard(),
        gap,
        const ActivitySection(),
        gap,
      ],
      if (entries.isNotEmpty) DayNutrientsCard(entries: entries),
    ];
  }
}

/// The second column of two: the search field, and below it either the totals
/// of the day or, while food is being added, the food list.
class _SharedColumn extends StatelessWidget {
  const _SharedColumn({
    required this.desk,
    required this.width,
    required this.gutter,
    required this.summary,
  });

  final MacDesk desk;
  final double width;
  final double gutter;
  final List<Widget> summary;

  @override
  Widget build(BuildContext context) {
    final finder = desk.finder;
    return SizedBox(
      width: width + 2 * gutter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(gutter, 2, gutter, 12),
            child: FoodSearchField(finder),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: finder,
              child: ScrollColumn(
                width: width,
                gutter: gutter,
                children: summary,
              ),
              builder: (context, totals) => AnimatedSwitcher(
                duration: context.reduceMotion ? Duration.zero : Pt.base,
                switchInCurve: Pt.ease,
                switchOutCurve: Curves.easeOut,
                layoutBuilder: (current, previous) => Stack(
                  fit: StackFit.expand,
                  children: [...previous, ?current],
                ),
                transitionBuilder: (child, t) => FadeTransition(
                  opacity: t,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.02),
                      end: Offset.zero,
                    ).animate(t),
                    child: child,
                  ),
                ),
                child: finder.open
                    ? Padding(
                        key: const ValueKey('food'),
                        padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 20),
                        child: ColumnSize(
                          width: width,
                          child: FoodPanel(
                            finder,
                            onClose: () {
                              finder.close();
                              finder.field.unfocus();
                            },
                          ),
                        ),
                      )
                    : KeyedSubtree(
                        key: const ValueKey('totals'),
                        child: totals!,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The third column of a wide window: the food list, always open.
class _FoodColumn extends StatelessWidget {
  const _FoodColumn({
    required this.desk,
    required this.width,
    required this.gutter,
  });

  final MacDesk desk;
  final double width;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width + 2 * gutter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(gutter, 2, gutter, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FoodSearchField(desk.finder, canClose: false),
            const SizedBox(height: 12),
            Expanded(
              child: ColumnSize(width: width, child: FoodPanel(desk.finder)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Which day it is, the streak and what can be done with the whole day.
class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.desk,
    required this.store,
    required this.onCopyYesterday,
    required this.onCopyToToday,
  });

  final MacDesk desk;
  final FoodStore store;
  final VoidCallback onCopyYesterday;
  final VoidCallback onCopyToToday;

  /// A greeting today, and further back the words that place the day.
  String _over(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    if (desk.isToday) {
      return now.hour < 12
          ? l10n.greetingMorning
          : now.hour < 18
          ? l10n.greetingAfternoon
          : l10n.greetingEvening;
    }
    final day = desk.shownDay;
    if (isSameDay(day, DateTime(now.year, now.month, now.day - 1))) {
      return l10n.yesterday;
    }
    return DateFormat.yMMMM(dateLocaleOf(context)).format(day);
  }

  Future<void> _choose(BuildContext context) async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: desk.shownDay,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      helpText: context.l10n.chooseDay,
    );
    if (day != null) desk.openDay(day);
  }

  void _share(BuildContext context) {
    final entries = desk.entries;
    double sum(double Function(FoodEntry e) of) =>
        entries.fold(0, (s, e) => s + of(e));
    ShareCard.show(
      context,
      date: desk.isToday ? DateTime.now() : desk.shownDay,
      calories: sum((e) => e.calories),
      goalCalories: store.goals.dailyCalories,
      protein: sum((e) => e.protein),
      carbs: sum((e) => e.carbs),
      fat: sum((e) => e.fat),
      // The streak runs up to today.
      streak: desk.isToday ? store.streak : 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final streak = store.streak;
    return MacPaneTitle(
      weekdayAndDate(dateLocaleOf(context)).format(desk.shownDay),
      over: _over(context),
      trailing: Row(
        children: [
          if (streak > 0) ...[_Streak(streak), const SizedBox(width: 12)],
          if (desk.isToday)
            PtIconButton(
              icon: Icons.copy_all_rounded,
              tooltip: l10n.todayCopyTooltip,
              onPressed: onCopyYesterday,
            )
          else if (desk.entries.isNotEmpty)
            PtIconButton(
              icon: Icons.copy_all_rounded,
              tooltip: l10n.copyToToday,
              onPressed: onCopyToToday,
            ),
          const SizedBox(width: 6),
          PtIconButton(
            icon: Icons.ios_share_rounded,
            tooltip: l10n.todayShareTooltip,
            onPressed: () => _share(context),
          ),
          const SizedBox(width: 6),
          PtIconButton(
            icon: Icons.calendar_month_rounded,
            tooltip: l10n.chooseDay,
            onPressed: () => _choose(context),
          ),
          const SizedBox(width: 12),
          _DayStepper(desk),
        ],
      ),
    );
  }
}

class _Streak extends StatelessWidget {
  const _Streak(this.days);
  final int days;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final label = context.l10n.dayStreak(days);
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Bump(
        trigger: days,
        child: Semantics(
          label: label,
          excludeSemantics: true,
          child: Container(
            height: 33,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: p.honeySoft,
              borderRadius: BorderRadius.circular(Pt.rPill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  color: p.honey,
                  size: 17,
                ),
                const SizedBox(width: 4),
                Text('$days', style: PtText.number(14, color: p.honeyInk)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ‹ Today ›
class _DayStepper extends StatelessWidget {
  const _DayStepper(this.desk);
  final MacDesk desk;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final l10n = context.l10n;
    Widget arrow(IconData icon, String tooltip, VoidCallback? onTap) => Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: onTap,
        enabled: onTap != null,
        semanticLabel: tooltip,
        shape: PressShape.pill,
        child: SizedBox(
          width: 32,
          height: 33,
          child: Icon(
            icon,
            size: 20,
            color: onTap == null ? p.textFaint : p.text,
          ),
        ),
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(Pt.rPill),
        border: Border.all(color: p.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          arrow(
            Icons.chevron_left_rounded,
            '${l10n.macPreviousDay}  ⌘[',
            () => desk.step(-1),
          ),
          Tooltip(
            message: '${l10n.today}  ⌘T',
            child: Pressable(
              onTap: desk.goToToday,
              shape: PressShape.pill,
              child: Container(
                height: 33,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  l10n.today,
                  style: PtText.small(
                    color: desk.isToday ? p.textMuted : p.primary,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          arrow(
            Icons.chevron_right_rounded,
            '${l10n.macNextDay}  ⌘]',
            desk.isToday ? null : () => desk.step(1),
          ),
        ],
      ),
    );
  }
}

/// The week around the day on screen. A ring says how far each day came, a
/// click opens it.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.desk, required this.store});

  final MacDesk desk;
  final FoodStore store;

  @override
  Widget build(BuildContext context) {
    final shown = desk.shownDay;
    final before = (shown.weekday - firstWeekdayOf(context)) % 7;
    return PtCard(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: _WeekDay(
                day: DateTime(shown.year, shown.month, shown.day - before + i),
                desk: desk,
                store: store,
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekDay extends StatelessWidget {
  const _WeekDay({required this.day, required this.desk, required this.store});

  final DateTime day;
  final MacDesk desk;
  final FoodStore store;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final locale = dateLocaleOf(context);
    final now = DateTime.now();
    final today = isSameDay(day, now);
    final coming = !today && day.isAfter(now);
    final shown = isSameDay(day, desk.shownDay);
    final goal = store.goals.dailyCalories.toDouble();
    final cals = coming ? 0.0 : store.caloriesTotalsForDay(day);
    final date = DateFormat.MMMEd(locale).format(day);

    final cell = AnimatedContainer(
      duration: Pt.fast,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.fromLTRB(0, 6, 0, 8),
      decoration: BoxDecoration(
        color: shown ? p.primarySoft : p.primarySoft.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(Pt.rSm),
      ),
      child: Column(
        children: [
          Text(
            weekdayLetter(day, locale),
            style: PtText.tiny(
              color: today
                  ? p.primary
                  : coming
                  ? p.textFaint
                  : p.textMuted,
              weight: today ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          MacroRing(
            value: goal <= 0 ? 0 : cals / goal,
            color: adherenceColor(p, cals, goal),
            track: coming
                ? Colors.transparent
                : shown
                ? p.surface
                : p.sunken,
            size: 36,
            stroke: 3.5,
            child: Text(
              '${day.day}',
              style: PtText.number(
                13,
                color: coming
                    ? p.textFaint
                    : today
                    ? p.primary
                    : p.text,
                weight: today || shown ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
    if (coming) return ExcludeSemantics(child: cell);
    return Tooltip(
      message: cals > 0 ? '$date\n${cals.round()} kcal' : date,
      child: Semantics(
        selected: shown,
        child: Pressable(
          onTap: () => desk.openDay(day),
          semanticLabel: '$date, ${cals.round()} kcal',
          shape: const PressShape(
            radius: Pt.rSm,
            inset: EdgeInsets.symmetric(horizontal: 2),
          ),
          child: cell,
        ),
      ),
    );
  }
}

/// A diary without a single entry: what to do first.
class _FirstFood extends StatelessWidget {
  const _FirstFood({required this.onLog});
  final VoidCallback onLog;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final l10n = context.l10n;
    return PtCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          const Sprout(mood: SproutMood.hungry, size: 64),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.emptyTodayTitle,
                  style: PtText.headline(color: p.text),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.emptyTodayBody,
                  style: PtText.small(color: p.textMuted),
                ),
                const SizedBox(height: 10),
                PtButton(
                  label: l10n.logFood,
                  icon: Icons.add_rounded,
                  compact: true,
                  onPressed: onLog,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
