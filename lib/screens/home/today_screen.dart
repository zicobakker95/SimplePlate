import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/food_entry.dart';
import '../../services/food_store.dart';
import '../../ui/kit.dart';
import '../../utils/meal_time.dart';
import '../../widgets/activity_section.dart';
import '../../widgets/fasting_card.dart';
import '../../widgets/health_card.dart';
import '../../widgets/meal_section.dart';
import '../../widgets/nutrient_facts.dart';
import '../../widgets/plate_card.dart';
import '../../widgets/share_card.dart';
import '../../widgets/water_card.dart';
import '../../widgets/weight_card.dart';
import '../../widgets/weight_plan_card.dart';
import '../log/add_food_screen.dart';
import 'diary_watch.dart';

/// The day at a glance: the plate ring, macros, meals, water and the
/// secondary trackers. Also where the day's small celebrations happen.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> with DiaryWatch {
  @override
  Widget build(BuildContext context) {
    final store = context.watch<FoodStore>();
    final l10n = context.l10n;
    final goals = store.goals;
    final now = DateTime.now();
    final today = store.todayEntries;
    final yesterday = store.yesterdayEntries;
    final cals = store.todayCalories();
    final burned = store.todayBurned();
    final net = (cals - burned).clamp(0.0, double.infinity);
    watchDiary(store, net);

    var i = 0;
    Widget enter(Widget child) => FadeSlideIn(index: i++, child: child);

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: SafeArea(
                  left: false,
                  right: false,
                  bottom: false,
                  child: _Header(
                    streak: store.streak,
                    onShare: () => ShareCard.show(
                      context,
                      date: DateTime.now(),
                      calories: cals,
                      goalCalories: goals.dailyCalories,
                      protein: store.todayProtein(),
                      carbs: store.todayCarbs(),
                      fat: store.todayFat(),
                      streak: store.streak,
                    ),
                    onCopy: () => copyYesterday(),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  110,
                ).capped(context),
                sliver: SliverList.list(
                  children: [
                    enter(
                      PlateCard(
                        consumed: cals,
                        burned: burned,
                        goal: goals.dailyCalories,
                        protein: store.todayProtein(),
                        carbs: store.todayCarbs(),
                        fat: store.todayFat(),
                        proteinGoal: goals.proteinGrams,
                        carbsGoal: goals.carbsGrams,
                        fatGoal: goals.fatGrams,
                        entryCount: today.length,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const WeightPlanCheckIn(),
                    if (store.waterEnabled) ...[
                      enter(WaterCard(goal: store.waterGoal)),
                      const SizedBox(height: 14),
                    ],
                    if (store.showFasting) ...[
                      enter(const FastingCard()),
                      const SizedBox(height: 14),
                    ],
                    if (today.isEmpty) ...[
                      enter(
                        PtCard(
                          child: PtEmptyState(
                            mood: SproutMood.hungry,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 12,
                            ),
                            title: l10n.emptyTodayTitle,
                            body: l10n.emptyTodayBody,
                            action: PtButton(
                              label: l10n.logFood,
                              icon: Icons.add_rounded,
                              haptic: true,
                              onPressed: () => _addFood(
                                context,
                                mealForTime(DateTime.now()),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    for (final meal in MealType.values)
                      enter(
                        MealSection(
                          meal: meal,
                          entries: today.where((e) => e.meal == meal).toList(),
                          fresh: fresh,
                          onAdd: () => _addFood(context, meal),
                          onDelete: (id) => store.deleteEntry(id),
                          yesterday: mealHasCome(meal, now)
                              ? yesterday.where((e) => e.meal == meal).toList()
                              : const [],
                          onCopy: (entries) => copyToToday(entries),
                        ),
                      ),
                    if (today.isNotEmpty)
                      enter(DayNutrientsCard(entries: today)),
                    PtSectionHeader(_moreLabel(l10n)),
                    enter(const WeightCard()),
                    const SizedBox(height: 14),
                    enter(const ActivitySection()),
                    const SizedBox(height: 14),
                    enter(const HealthSyncCard()),
                  ],
                ),
              ),
            ],
          ),
          Positioned.fill(child: ConfettiLayer(controller: confetti)),
        ],
      ),
      // An empty day already shows its own "Log food" button in the card;
      // the floating one would sit right below it.
      floatingActionButton: today.isEmpty
          ? null
          : _HiddenWhileTyping(
              // Keeps a long label off the left edge of a narrow phone.
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: 2 * kFloatingActionButtonMargin,
                ),
                child: PtButton(
                  label: l10n.logFood,
                  icon: Icons.add_rounded,
                  haptic: true,
                  onPressed: () =>
                      _addFood(context, mealForTime(DateTime.now())),
                ),
              ),
            ),
    );
  }

  /// Heading above the secondary trackers, built from existing strings so
  /// no locale is left with an English heading.
  String _moreLabel(AppLocalizations l10n) =>
      '${l10n.bodyWeight} · ${l10n.activity}';

  void _addFood(BuildContext context, MealType meal) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => AddFoodScreen(defaultMeal: meal)));
  }
}

/// Greeting, the app name, the date, the streak and the two day actions.
class _Header extends StatelessWidget {
  const _Header({
    required this.streak,
    required this.onShare,
    required this.onCopy,
  });

  final int streak;
  final VoidCallback onShare;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final l10n = context.l10n;
    final now = DateTime.now();
    final locale = dateLocaleOf(context);
    final greeting = now.hour < 12
        ? l10n.greetingMorning
        : now.hour < 18
        ? l10n.greetingAfternoon
        : l10n.greetingEvening;
    final date = weekdayAndDate(locale).format(now);

    return Padding(
      padding: const EdgeInsets.fromLTRB(Pt.gutter, 12, 8, 8).capped(context),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting · $date',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: PtText.small(color: p.textMuted),
                ),
                const SizedBox(height: 2),
                OneLine('PlateSimple', style: PtText.title(color: p.text)),
              ],
            ),
          ),
          if (streak > 0) ...[
            Bump(
              trigger: streak,
              child: Semantics(
                label: l10n.dayStreak(streak),
                excludeSemantics: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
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
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$streak',
                        style: PtText.number(15, color: p.honeyInk),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
          ],
          PtIconButton(
            icon: Icons.ios_share_rounded,
            tooltip: l10n.todayShareTooltip,
            onPressed: onShare,
            size: 40,
            iconSize: 20,
          ),
          PtIconButton(
            icon: Icons.copy_all_rounded,
            tooltip: l10n.todayCopyTooltip,
            onPressed: onCopy,
            size: 40,
            iconSize: 20,
          ),
        ],
      ),
    );
  }
}

/// Hides the "Log food" button while the keyboard is up. It floats just above
/// the keyboard -- right where the weight card's Save and Cancel end up -- and
/// a field being typed into never needs it.
///
/// Listens to window metrics itself: this screen sits inside the shell's
/// Scaffold, whose MediaQuery no longer carries the keyboard inset, so
/// nothing else would rebuild the button when the keyboard opens.
class _HiddenWhileTyping extends StatefulWidget {
  const _HiddenWhileTyping({required this.child});
  final Widget child;

  @override
  State<_HiddenWhileTyping> createState() => _HiddenWhileTypingState();
}

class _HiddenWhileTypingState extends State<_HiddenWhileTyping>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final typing = View.of(context).viewInsets.bottom > 0;
    return AnimatedScale(
      scale: typing ? 0 : 1,
      duration: Pt.base,
      curve: typing ? Curves.easeIn : Pt.spring,
      child: typing ? const SizedBox.shrink() : widget.child,
    );
  }
}
