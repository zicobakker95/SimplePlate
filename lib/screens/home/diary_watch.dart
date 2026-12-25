import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/food_entry.dart';
import '../../services/food_store.dart';
import '../../ui/kit.dart';
import '../../utils/meal_time.dart';
import '../../widgets/plate_card.dart';

/// Reacts to what happens in the diary, for the screen that shows the day: a
/// toast with Undo for a logged food, new rows that pop in, and the day's
/// small celebrations.
mixin DiaryWatch<T extends StatefulWidget> on State<T> {
  final confetti = ConfettiController();

  /// What the last build saw, to spot transitions (null = first build, which
  /// never celebrates: opening the app is not an achievement).
  Set<String>? _knownIds;
  bool? _wasOnTarget;
  int? _lastGlasses;
  String? _day;

  /// Entries that arrived since the screen was built: they pop in.
  final Set<String> fresh = {};

  /// Celebrations fire once per goal per day.
  static String? _calorieCelebratedOn;
  static String? _waterCelebratedOn;

  @override
  void dispose() {
    confetti.dispose();
    super.dispose();
  }

  /// Where the confetti of a reached goal starts, as a part of the screen.
  Offset get plateOrigin => const Offset(0.5, 0.18);
  Offset get waterOrigin => const Offset(0.5, 0.42);

  /// Compares this build's numbers with the last one and queues the
  /// reactions: new rows pop, a logged food gets a toast, entering the
  /// calorie window or filling the water goal gets confetti.
  void watchDiary(FoodStore store, double net) {
    final now = DateTime.now();
    final day = '${now.year}-${now.month}-${now.day}';
    // Every day, not just today: food logged to an earlier day gets its
    // toast here too.
    final ids = {for (final e in store.allEntries) e.id};
    final target = PlateCard.onTarget(net, store.goals.dailyCalories);
    final glasses = store.waterGlasses;

    if (_day != day) {
      // First build, or the date rolled over while the app was open.
      _day = day;
      _knownIds = ids;
      _wasOnTarget = target;
      _lastGlasses = glasses;
      fresh.clear();
      return;
    }

    final added = ids.difference(_knownIds ?? ids);
    _knownIds = ids;
    if (added.isNotEmpty) {
      fresh.addAll(added);
      if (added.length == 1) {
        final e = store.allEntries.firstWhere((e) => e.id == added.first);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final l10n = context.l10n;
          final text = l10n.foodLoggedToast(
            e.foodName,
            e.meal.localizedLabel(l10n),
          );
          showPtToast(
            context,
            isSameDay(e.loggedAt, DateTime.now())
                ? text
                : '$text · ${dayLabelOf(context, e.loggedAt)}',
            leading: Text(e.meal.emoji, style: const TextStyle(fontSize: 20)),
            actionLabel: l10n.undo,
            onAction: () => store.deleteEntry(e.id),
          );
        });
      }
    }

    if (target && _wasOnTarget == false && _calorieCelebratedOn != day) {
      _calorieCelebratedOn = day;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _celebrate((l10n) => l10n.goalReachedToast, plateOrigin),
      );
    }
    _wasOnTarget = target;

    final goal = store.waterGoal;
    if (store.waterEnabled &&
        glasses >= goal &&
        (_lastGlasses ?? glasses) < goal &&
        _waterCelebratedOn != day) {
      _waterCelebratedOn = day;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) =>
            _celebrate((l10n) => l10n.waterGoalToast, waterOrigin, water: true),
      );
    }
    _lastGlasses = glasses;
  }

  void _celebrate(
    String Function(AppLocalizations) message,
    Offset origin, {
    bool water = false,
  }) {
    if (!mounted) return;
    final p = context.pal;
    confetti.burst(
      origin: origin,
      colors: water
          ? [p.water, p.waterSoft, p.protein, Colors.white]
          : foodConfettiColors(p),
    );
    showPtToast(
      context,
      message(context.l10n),
      leading: const Sprout(mood: SproutMood.celebrate, size: 30),
      tone: PtToastTone.success,
    );
  }

  Future<void> copyYesterday() async {
    final store = context.read<FoodStore>();
    final l10n = context.l10n;
    final yesterday = store.yesterdayEntries;
    if (yesterday.isEmpty) {
      showPtToast(
        context,
        l10n.copyYesterdayNone,
        icon: Icons.info_outline_rounded,
      );
      return;
    }
    final confirmed = await showPtConfirm(
      context,
      title: l10n.copyYesterdayTitle,
      body: l10n.copyYesterdayBody(yesterday.length),
      confirmLabel: l10n.copyAction,
      cancelLabel: l10n.cancel,
      icon: Icons.copy_all_rounded,
    );
    if (confirmed != true || !mounted) return;
    await copyToToday(yesterday);
  }

  /// Adds [entries] of another day to today and offers to take them back.
  /// [message] says so in a screen that isn't showing today.
  Future<void> copyToToday(
    List<FoodEntry> entries, {
    String Function(int count)? message,
  }) async {
    final store = context.read<FoodStore>();
    final l10n = context.l10n;
    final copies = await store.copyEntries(entries);
    if (!mounted) return;
    showPtToast(
      context,
      (message ?? l10n.copiedSnack)(copies.length),
      icon: Icons.check_circle_rounded,
      tone: PtToastTone.success,
      actionLabel: l10n.undo,
      onAction: () => store.deleteEntries({for (final c in copies) c.id}),
    );
  }
}
