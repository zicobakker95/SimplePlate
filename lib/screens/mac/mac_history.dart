import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/food_entry.dart';
import '../../models/report.dart';
import '../../services/food_store.dart';
import '../../ui/kit.dart';
import '../../widgets/adherence.dart';
import '../../widgets/weight_trend_card.dart';
import '../history/history_screen.dart';
import '../history/report_screen.dart';
import 'mac_desk.dart';
import 'mac_pane.dart';

/// History on the Mac: the calendar and the trends beside the days
/// themselves. A day opens in Today, where it can be changed.
class MacHistory extends StatelessWidget {
  const MacHistory({super.key});

  @override
  Widget build(BuildContext context) {
    final desk = context.watch<MacDesk>();
    return AnimatedSwitcher(
      duration: context.reduceMotion ? Duration.zero : Pt.base,
      switchInCurve: Pt.ease,
      layoutBuilder: (current, previous) =>
          Stack(fit: StackFit.expand, children: [...previous, ?current]),
      child: desk.reportOpen
          ? _MacReport(onBack: desk.closeReport)
          : const _Overview(),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview();

  @override
  Widget build(BuildContext context) {
    final desk = context.read<MacDesk>();
    final store = context.watch<FoodStore>();
    final calendar = [
      CalendarHeatmap(store: store, goals: store.goals, onDay: desk.openDay),
      const SizedBox(height: 12),
      ReportTile(onOpen: desk.openReport),
    ];
    final trends = [
      WeeklyInsights(store: store, goals: store.goals),
      const SizedBox(height: 12),
      const WeightTrendCard(),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final room = box.maxWidth - 2 * macGutter(box.maxWidth);
        final gap = box.maxWidth < kMacNarrowPane ? 16.0 : 24.0;
        final wide = box.maxWidth >= kMacThreeColumns;
        final total = room.clamp(0.0, wide ? 1400.0 : 1060.0);
        final first = (total * (wide ? 0.29 : 0.44)).clamp(300.0, 380.0);
        final second = wide ? (total * 0.33).clamp(340.0, 460.0) : 0.0;
        final days = total - first - second - (wide ? 2 * gap : gap);
        return MacPane(
          width: total,
          gap: gap,
          title: MacPaneTitle(context.l10n.historyTitle),
          children: [
            ScrollColumn(
              width: first,
              gutter: gap / 2,
              children: [
                ...calendar,
                if (!wide) ...[const SizedBox(height: 12), ...trends],
              ],
            ),
            if (wide)
              ScrollColumn(width: second, gutter: gap / 2, children: trends),
            _Days(
              store: store,
              width: days,
              gutter: gap / 2,
              onDay: desk.openDay,
            ),
          ],
        );
      },
    );
  }
}

/// Every day with food in it, the last one first, a card for each month.
class _Days extends StatefulWidget {
  const _Days({
    required this.store,
    required this.width,
    required this.gutter,
    required this.onDay,
  });

  final FoodStore store;
  final double width;
  final double gutter;
  final ValueChanged<DateTime> onDay;

  @override
  State<_Days> createState() => _DaysState();
}

class _DaysState extends State<_Days> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dates = widget.store.loggedDates;
    final months = <List<DateTime>>[];
    for (final date in dates) {
      if (months.isEmpty || !DateUtils.isSameMonth(months.last.first, date)) {
        months.add([]);
      }
      months.last.add(date);
    }
    return SizedBox(
      width: widget.width + 2 * widget.gutter,
      child: months.isEmpty
          ? Align(
              alignment: const Alignment(0, -0.4),
              child: PtEmptyState(
                mood: SproutMood.sleepy,
                title: context.l10n.noLoggedDays,
              ),
            )
          : Scrollbar(
              controller: _scroll,
              child: ListView.builder(
                controller: _scroll,
                padding: EdgeInsets.fromLTRB(
                  widget.gutter,
                  2,
                  widget.gutter,
                  12,
                ),
                itemCount: months.length,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _Month(
                    days: months[i],
                    store: widget.store,
                    // Three numbers more need the room of the third column.
                    macros: widget.width >= 380,
                    onDay: widget.onDay,
                  ),
                ),
              ),
            ),
    );
  }
}

const _macroColumn = 46.0;

class _Month extends StatelessWidget {
  const _Month({
    required this.days,
    required this.store,
    required this.macros,
    required this.onDay,
  });

  final List<DateTime> days;
  final FoodStore store;
  final bool macros;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final l10n = context.l10n;
    return PtCard(
      padding: EdgeInsets.zero,
      clip: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      DateFormat.yMMMM(
                        dateLocaleOf(context),
                      ).format(days.first),
                      style: PtText.headline(color: p.text),
                    ),
                  ),
                ),
                if (macros)
                  for (final (name, ink) in [
                    (l10n.macroProtein, p.proteinInk),
                    (l10n.macroCarbs, p.carbsInk),
                    (l10n.macroFat, p.fatInk),
                  ])
                    SizedBox(
                      width: _macroColumn,
                      child: Tooltip(
                        message: name,
                        child: Text(
                          name.characters.first.toUpperCase(),
                          textAlign: TextAlign.end,
                          style: PtText.tiny(
                            color: ink,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                if (macros) const SizedBox(width: _kcalColumn),
              ],
            ),
          ),
          const PtDivider(indent: 0),
          const SizedBox(height: 3),
          for (final day in days)
            _DayRow(
              day: day,
              entries: store.entriesForDay(day),
              goal: store.goals.dailyCalories.toDouble(),
              macros: macros,
              onTap: () => onDay(day),
            ),
          const SizedBox(height: 3),
        ],
      ),
    );
  }
}

const _kcalColumn = 92.0;

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.entries,
    required this.goal,
    required this.macros,
    required this.onTap,
  });

  final DateTime day;
  final List<FoodEntry> entries;
  final double goal;
  final bool macros;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final l10n = context.l10n;
    final locale = dateLocaleOf(context);
    double sum(double Function(FoodEntry e) of) =>
        entries.fold(0, (s, e) => s + of(e));
    final cals = sum((e) => e.calories);
    final today = DateUtils.isSameDay(day, DateTime.now());
    final kcal = NumberFormat.decimalPattern(locale).format(cals.round());
    return Pressable(
      onTap: onTap,
      shape: PressShape.row,
      pressedScale: 0.99,
      semanticLabel: [
        DateFormat.MMMMEEEEd(locale).format(day),
        l10n.itemsCount(entries.length),
        '$kcal kcal',
      ].join(', '),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 5, 16, 5),
        child: Row(
          children: [
            MacroRing(
              value: goal > 0 ? cals / goal : 0,
              color: adherenceColor(p, cals, goal),
              size: 34,
              stroke: 3.5,
              child: Text(
                '${day.day}',
                style: PtText.number(12.5, color: today ? p.primary : p.text),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    today
                        ? l10n.today
                        : toBeginningOfSentenceCase(
                            DateFormat.EEEE(locale).format(day),
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PtText.body(color: p.text, weight: FontWeight.w500),
                  ),
                  Text(
                    l10n.itemsCount(entries.length),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PtText.tiny(color: p.textMuted),
                  ),
                ],
              ),
            ),
            if (macros)
              for (final grams in [
                sum((e) => e.protein),
                sum((e) => e.carbs),
                sum((e) => e.fat),
              ])
                SizedBox(
                  width: _macroColumn,
                  child: Text(
                    '${grams.round()}',
                    textAlign: TextAlign.end,
                    style: PtText.number(
                      12.5,
                      color: p.textMuted,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
            Container(
              constraints: const BoxConstraints(minWidth: _kcalColumn),
              alignment: AlignmentDirectional.centerEnd,
              child: Text.rich(
                TextSpan(
                  text: kcal,
                  children: [
                    TextSpan(
                      text: ' kcal',
                      style: PtText.tiny(color: p.textMuted),
                    ),
                  ],
                ),
                style: PtText.number(
                  14,
                  color: p.text,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The report over a longer period, its cards side by side.
class _MacReport extends StatefulWidget {
  const _MacReport({required this.onBack});
  final VoidCallback onBack;

  @override
  State<_MacReport> createState() => _MacReportState();
}

class _MacReportState extends State<_MacReport> {
  ReportPeriod _period = ReportPeriod.month;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = context.watch<FoodStore>();
    final report = Report.of(
      store.allEntries,
      period: _period,
      now: DateTime.now(),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final gutter = macGutter(box.maxWidth);
        final wide = box.maxWidth >= kMacThreeColumns;
        final total = (box.maxWidth - 2 * gutter).clamp(
          0.0,
          wide ? 1240.0 : 940.0,
        );
        const gap = 16.0;
        final parts = ReportParts(l10n, store, report);
        final columns = wide
            ? [
                [parts.average],
                [parts.meals, parts.weekdays],
                [?parts.nutrients, ?parts.foods],
              ]
            : [
                [parts.average, ?parts.nutrients],
                [parts.meals, parts.weekdays, ?parts.foods],
              ];
        final width = (total - gap * (columns.length - 1)) / columns.length;
        return MacPane(
          width: total,
          gap: gap,
          title: MacPaneTitle(
            l10n.reportTitle,
            onBack: widget.onBack,
            trailing: SizedBox(
              width: 330,
              child: ReportPeriodPicker(
                selected: _period,
                onChanged: (v) => setState(() => _period = v),
              ),
            ),
          ),
          children: [
            ScrollColumn(
              width: total,
              gutter: gap / 2,
              children: [
                if (!report.hasEnough)
                  Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: PtEmptyState(
                      mood: SproutMood.sleepy,
                      title: l10n.reportEmptyTitle,
                      body: l10n.reportEmptyBody,
                    ),
                  )
                else ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (i, cards) in columns.indexed) ...[
                        if (i > 0) const SizedBox(width: gap),
                        ColumnSize(
                          width: width,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final (j, card) in cards.indexed)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: gap),
                                  child: FadeSlideIn(
                                    key: ValueKey((_period, i, j)),
                                    index: i + j,
                                    child: card,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    l10n.reportNote,
                    style: PtText.small(color: context.pal.textMuted),
                  ),
                ],
              ],
            ),
          ],
        );
      },
    );
  }
}
