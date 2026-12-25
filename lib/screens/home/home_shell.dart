import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/food_entry.dart';
import '../../models/meal_reminders.dart';
import '../../services/food_store.dart';
import '../../services/notification_service.dart';
import '../../services/widget_service.dart';
import '../../ui/kit.dart';
import '../../utils/meal_time.dart';
import '../../utils/reminder_plan.dart';
import '../../widgets/ad_banner.dart';
import '../goals/goals_screen.dart';
import '../history/history_screen.dart';
import '../log/add_food_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _pages = <Widget>[TodayScreen(), HistoryScreen(), GoalsScreen()];

  /// The app often stays open overnight: coming back to it must show the new
  /// day, not yesterday's food as today's.
  late final AppLifecycleListener _lifecycle;

  /// The same for an app that is open at midnight.
  Timer? _midnight;

  /// The home screen widget's "log food" button and the meal reminders, and
  /// the screen they opened.
  late final VoidCallback _stopWidgetTaps;
  late final VoidCallback _stopReminderTaps;
  Route<void>? _fromOutside;
  (MealType, DateTime?)? _opened;

  /// What the reminders are planned from, and in which language.
  late final FoodStore _store;
  String? _language;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _checkDay);
    _awaitMidnight();
    _stopWidgetTaps = WidgetService.instance.listen(
      () => _openLog(mealForTime(DateTime.now())),
    );
    _stopReminderTaps = NotificationService.instance.listen(
      (r) => _openLog(r.meal, day: r.at),
    );
    _store = context.read<FoodStore>()..addListener(_planReminders);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = context.l10n.localeName;
    if (language == _language) return;
    _language = language;
    _planReminders();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _lifecycle.dispose();
    _stopWidgetTaps();
    _stopReminderTaps();
    _store.removeListener(_planReminders);
    super.dispose();
  }

  void _openLog(MealType meal, {DateTime? day}) {
    if (!mounted) return;
    final today = day == null || isSameDay(day, DateTime.now());
    final target = (meal, today ? null : DateUtils.dateOnly(day));
    final last = _fromOutside;
    final navigator = Navigator.of(context);
    final route = MaterialPageRoute<void>(
      builder: (_) => AddFoodScreen(defaultMeal: meal, day: today ? null : day),
    );
    if (last != null && last.isCurrent) {
      // Left open after the last tap, maybe for another meal or day.
      navigator.pushReplacement(route);
    } else if (last != null && last.isActive && target == _opened) {
      // A food is open on top of it, maybe half filled in.
      return;
    } else {
      navigator.push(route);
    }
    _fromOutside = route;
    _opened = target;
  }

  void _checkDay() {
    _store.checkNewDay();
    _planReminders();
    _awaitMidnight();
  }

  /// After every change to the diary: a meal that is in it needs no reminder.
  void _planReminders() {
    if (!_store.plansReminders || !mounted) return;
    final fast = _store.runningFast;
    final now = DateTime.now();
    unawaited(
      NotificationService.instance.plan(
        context.l10n,
        meals: planMealReminders(
          _store.mealReminders ?? MealReminders(),
          now: now,
          logged: _store.todayEntries,
          fast: fast,
        ),
        daily: [
          if (_store.reminderEnabled)
            ...planDailyReminder(
              (hour: _store.reminderHour, minute: _store.reminderMinute),
              now: now,
              logged: _store.todayEntries,
            ),
        ],
        fast: _store.fasting.notify ? fast : null,
      ),
    );
  }

  void _awaitMidnight() {
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1, 0, 0, 1);
    _midnight?.cancel();
    _midnight = Timer(next.difference(now), _checkDay);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      // Every tab stays alive (state, scroll position, the banner below), but
      // only the visible one ticks; switching fades the new tab in.
      body: Stack(
        children: [
          for (var i = 0; i < _pages.length; i++)
            Offstage(
              offstage: i != _index,
              child: TickerMode(
                enabled: i == _index,
                child: TabFadeIn(visible: i == _index, child: _pages[i]),
              ),
            ),
          // The headers scroll along with the pages; what is below them must
          // not end up behind the clock.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.paddingOf(context).top,
            child: IgnorePointer(child: ColoredBox(color: context.pal.bg)),
          ),
        ],
      ),
      // One banner for all three tabs, sitting directly above the nav bar.
      // Placed here rather than in each tab so switching tabs does not
      // dispose and re-request it -- that would burn requests that never get
      // shown, which is exactly the kind of thing that ruins a match rate.
      // The Scaffold lays the tab content out above this, so nothing is
      // covered.
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The nav bar below keeps clear of the home indicator already.
          MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: AdBanner.bar(),
          ),
          _PlateNavBar(
            index: _index,
            onSelect: (i) => setState(() => _index = i),
            items: [
              _NavItem(
                Icons.restaurant_menu_outlined,
                Icons.restaurant_menu_rounded,
                l10n.navToday,
              ),
              _NavItem(
                Icons.calendar_month_outlined,
                Icons.calendar_month_rounded,
                l10n.navHistory,
              ),
              _NavItem(Icons.flag_outlined, Icons.flag_rounded, l10n.navGoals),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.selectedIcon, this.label);
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Bottom navigation: the selected tab sits in a soft green pill and its
/// icon springs when chosen.
class _PlateNavBar extends StatelessWidget {
  const _PlateNavBar({
    required this.index,
    required this.onSelect,
    required this.items,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final List<_NavItem> items;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.border)),
      ),
      child: SafeArea(
        left: false,
        top: false,
        right: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8).capped(context),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavButton(
                    item: items[i],
                    selected: i == index,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final color = selected ? p.primary : p.textMuted;
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      // Leaving the children out takes their tap along with them.
      onTap: onTap,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        pressedScale: 0.9,
        child: ConstrainedBox(
          // Grows with large text instead of cutting the label off.
          constraints: const BoxConstraints(minHeight: 56),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: Pt.base,
                curve: Pt.ease,
                width: selected ? 60 : 44,
                height: 32,
                decoration: BoxDecoration(
                  color: selected ? p.primarySoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(Pt.rPill),
                ),
                child: AnimatedScale(
                  scale: selected ? 1.12 : 1,
                  duration: Pt.slow,
                  curve: Curves.elasticOut,
                  child: Icon(
                    selected ? item.selectedIcon : item.icon,
                    color: color,
                    size: 23,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PtText.tiny(
                  color: color,
                  weight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fades and lifts a tab in each time it becomes the visible one.
///
/// The widget tree above [child] never changes shape: a fade and a
/// translate that sit at 1 and 0 once the animation is done. Swapping
/// between the bare child and a wrapped one (as this used to) makes Flutter
/// unmount and remount the whole tab twice per switch -- its state resets
/// and it visibly loads twice.
@visibleForTesting
class TabFadeIn extends StatefulWidget {
  const TabFadeIn({super.key, required this.visible, required this.child});
  final bool visible;
  final Widget child;

  @override
  State<TabFadeIn> createState() => _TabFadeInState();
}

class _TabFadeInState extends State<TabFadeIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _t;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: Pt.base)..value = 1;
    _t = CurvedAnimation(parent: _c, curve: Pt.ease);
  }

  @override
  void didUpdateWidget(TabFadeIn old) {
    super.didUpdateWidget(old);
    if (widget.visible && !old.visible && !context.reduceMotion) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _t,
      child: AnimatedBuilder(
        animation: _t,
        child: widget.child,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, (1 - _t.value) * 10),
          child: child,
        ),
      ),
    );
  }
}
