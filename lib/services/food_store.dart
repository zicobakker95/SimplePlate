import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:uuid/uuid.dart';

import '../models/activity_entry.dart';
import '../models/fast.dart';
import '../models/food_entry.dart';
import '../models/food_item.dart';
import '../models/nutrient_facts.dart';
import '../models/nutrition_goals.dart';
import '../models/recipe.dart';
import '../models/serving_unit.dart';
import '../models/user_profile.dart';
import '../models/weight_entry.dart';
import '../models/weight_plan.dart';
import '../models/meal_reminders.dart';
import '../platform_caps.dart';
import '../utils/energy_math.dart';
import '../utils/weight_math.dart';
import 'analytics_service.dart';
import 'backup.dart';
import 'food_search_service.dart';
import 'health_sync_service.dart';
import 'storage_service.dart';
import 'widget_service.dart';

/// Central app state. Exposes today's entries, macros, streak, and goals.
/// ChangeNotifier so it works with [Provider].
class FoodStore extends ChangeNotifier {
  FoodStore(this._storage) {
    _goals = _storage.loadGoals();
    _allEntries = _storage.loadEntries();
    _favourites = _storage.loadFavourites();
    _recents = _storage.loadRecents();
    _customFoods = _storage.loadCustomFoods();
    _weightLog = _storage.loadWeightLog();
    _activities = _storage.loadActivities();
    _recipes = _storage.loadRecipes();
    _userProfile = _storage.loadUserProfile();
    _weightPlan = _storage.loadWeightPlan();
    _mealReminders = _storage.loadMealReminders();
    _fasting = _storage.loadFasting();
    _fasts = _newestFirst(_storage.loadFasts());
    _weightUnit = WeightUnit.parse(_storage.weightUnit);
    _streak = _storage.streak;
    _lastLoggedDate = _storage.lastLoggedDate;

    _waterDay = _storage.waterDate;
    _waterGlasses = _storage.waterGlasses;
    _shownDay = _dayKey(DateTime.now());

    // An update of the app may have changed what the widget reads.
    _pushWidgetTotals();
  }

  final StorageService _storage;
  final _uuid = const Uuid();

  late NutritionGoals _goals;
  late List<FoodEntry> _allEntries;
  late List<FoodItem> _favourites;
  late List<FoodItem> _recents;
  late List<FoodItem> _customFoods;
  late List<WeightEntry> _weightLog;
  late List<ActivityEntry> _activities;
  late List<Recipe> _recipes;
  late WeightUnit _weightUnit;
  UserProfile? _userProfile;
  WeightPlan? _weightPlan;
  MealReminders? _mealReminders;
  FastingSettings? _fasting;
  late List<Fast> _fasts;
  late int _streak;
  String? _lastLoggedDate;
  int _waterGlasses = 0;

  /// The day [_waterGlasses] was counted on. On any other day the count is 0.
  String? _waterDay;

  /// The day the app last showed, to notice midnight. See [checkNewDay].
  late String _shownDay;

  /// How many distinct foods the search screen remembers. Thirty covers a
  /// couple of weeks of real eating for most people, which is what "the
  /// thing I had on Tuesday" needs.
  static const maxRecents = 30;

  // --- Public getters ---
  NutritionGoals get goals => _goals;
  List<FoodEntry> get allEntries => List.unmodifiable(_allEntries);
  List<FoodItem> get favourites =>
      List.unmodifiable(_favourites.map(_current));
  List<FoodItem> get recents => List.unmodifiable(_recents.map(_current));
  List<FoodItem> get customFoods => List.unmodifiable(_customFoods);
  List<WeightEntry> get weightLog => List.unmodifiable(_weightLog);
  WeightUnit get weightUnit => _weightUnit;
  List<ActivityEntry> get activities => List.unmodifiable(_activities);
  List<Recipe> get recipes => List.unmodifiable(_recipes);
  UserProfile? get userProfile => _userProfile;
  WeightPlan? get weightPlan => _weightPlan;

  /// Days in a row with something logged. Over once a whole day was missed,
  /// even before the next log says so.
  int get streak {
    final now = DateTime.now();
    return _lastLoggedDate == _dayKey(now) ||
            _lastLoggedDate == _dayKey(_dayBefore(now))
        ? _streak
        : 0;
  }

  int get waterGlasses =>
      _waterDay == _dayKey(DateTime.now()) ? _waterGlasses : 0;
  bool get waterEnabled => _storage.waterEnabled;
  int get waterGoal => _storage.waterGoal;
  bool get reminderEnabled => _storage.reminderEnabled;
  int get reminderHour => _storage.reminderHour;
  int get reminderMinute => _storage.reminderMinute;

  /// Null until somebody turned one on. The home screen plans them.
  MealReminders? get mealReminders => _mealReminders;
  Future<void> setMealReminders(MealReminders reminders) async {
    _mealReminders = reminders;
    await _storage.saveMealReminders(reminders);
    notifyListeners();
  }

  /// Foods the user already has that match [query] — recents first (most
  /// recent at the top), then custom foods, then favourites, without
  /// duplicates. Shown above online results while typing, because the food
  /// someone logs most is the one they logged last time.
  List<FoodItem> localMatches(String query, {int limit = 10}) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final seen = <String>{};
    final out = <FoodItem>[];
    for (final item in [...recents, ..._customFoods, ...favourites]) {
      if (out.length >= limit) break;
      if (!seen.add(item.id)) continue;
      if (item.name.toLowerCase().contains(q) ||
          item.brand.toLowerCase().contains(q)) {
        out.add(item);
      }
    }
    return out;
  }

  /// All entries for [date] (local calendar day).
  List<FoodEntry> entriesForDay(DateTime date) {
    final key = _dayKey(date);
    return _allEntries.where((e) => _dayKey(e.loggedAt) == key).toList();
  }

  /// Today's entries.
  List<FoodEntry> get todayEntries => entriesForDay(DateTime.now());

  List<FoodEntry> get yesterdayEntries =>
      entriesForDay(_dayBefore(DateTime.now()));

  // --- What someone usually eats ---

  /// How far back [usualsFor] looks, and how fast an old habit fades: an
  /// entry counts half as much for every [_usualHalfLifeDays] it is old.
  static const _usualDays = 60;
  static const _usualHalfLifeDays = 14;

  /// Which entries count as the same food. Every quick add has an id of its
  /// own, so those are recognised by what was typed.
  static String _foodKey(String id, String name, double caloriesPer100) =>
      id.startsWith('quick-')
          ? 'quick-$name-${caloriesPer100.round()}'
          : id;

  static String _entryKey(FoodEntry e) =>
      _foodKey(e.foodItemId, e.foodName, e.caloriesPer100);

  static String _itemKey(FoodItem i) =>
      _foodKey(i.id, i.name, i.caloriesPer100);

  /// The foods most often logged for [meal], the recent ones weighing most.
  List<FoodItem> usualsFor(MealType meal, {int limit = 8}) {
    final now = DateTime.now();
    final score = <String, double>{};
    final newest = <String, FoodEntry>{};
    for (final e in _allEntries) {
      if (e.meal != meal) continue;
      final age = now.difference(e.loggedAt).inHours / 24;
      if (age > _usualDays) continue;
      final key = _entryKey(e);
      final weight = math.pow(0.5, math.max(age, 0) / _usualHalfLifeDays);
      score[key] = (score[key] ?? 0) + weight;
      final seen = newest[key];
      if (seen == null || !e.loggedAt.isBefore(seen.loggedAt)) newest[key] = e;
    }
    final keys = score.keys.toList()
      ..sort((a, b) => score[b]!.compareTo(score[a]!));
    return [for (final k in keys.take(limit)) _itemOf(newest[k]!)];
  }

  /// [recents] without the foods in [shown], quick adds with the same name
  /// and calories only once.
  List<FoodItem> recentsExcept(Iterable<FoodItem> shown) {
    final seen = {for (final i in shown) _itemKey(i)};
    return [
      for (final r in recents)
        if (seen.add(_itemKey(r))) r,
    ];
  }

  /// The recipe or custom food with this [id] as it is now, or null for any
  /// other food and for one that was deleted.
  FoodItem? _ownFood(String id) {
    for (final r in _recipes) {
      if ('recipe-${r.id}' == id) return r.toFoodItem();
    }
    for (final i in _customFoods) {
      if (i.id == id) return i;
    }
    return null;
  }

  /// [item] with its values of today. Recents and favourites are copies from
  /// the moment they were saved, and a recipe may have been edited since.
  FoodItem _current(FoodItem item) =>
      _ownFood(item.id)?.copyWith(isFavourite: item.isFavourite) ?? item;

  /// The food behind [e] as it is now. One that is gone is rebuilt from what
  /// the entry remembers.
  FoodItem _itemOf(FoodEntry e) {
    final own = _ownFood(e.foodItemId);
    if (own != null) return own;
    for (final i in [..._recents, ..._favourites]) {
      if (i.id == e.foodItemId) return i;
    }
    return FoodItem(
      id: e.foodItemId,
      name: e.foodName,
      brand: e.foodBrand,
      caloriesPer100: e.caloriesPer100,
      proteinPer100: e.proteinPer100,
      carbsPer100: e.carbsPer100,
      fatPer100: e.fatPer100,
      servingSizeGrams: e.servingSizeGrams,
      facts: e.facts,
    );
  }

  /// The amount to offer for [item]: what it was logged with last time, or a
  /// first guess (one serving, else 100 g) for a food that is new. An amount
  /// that can't be logged any more (older versions took any number) is
  /// passed over.
  FoodAmount amountFor(FoodItem item) {
    final key = _itemKey(item);
    FoodEntry? last;
    for (final e in _allEntries) {
      if (_entryKey(e) != key) continue;
      if (e.servingGrams <= 0 || e.servingGrams > FoodAmount.maxGrams) continue;
      if (last == null || !e.loggedAt.isBefore(last.loggedAt)) last = e;
    }
    if (last == null) return FoodAmount.initial(item.servingSizeGrams);
    // The food may have lost its serving size since; the grams still hold.
    return last.unit == ServingUnit.serving && !item.hasServingSize
        ? FoodAmount(last.servingGrams, ServingUnit.grams)
        : last.amount;
  }

  /// Sorted unique dates that have at least one entry (for history).
  List<DateTime> get loggedDates {
    final keys = <String>{};
    final dates = <DateTime>[];
    for (final e in _allEntries) {
      final k = _dayKey(e.loggedAt);
      if (keys.add(k)) {
        dates.add(DateTime(e.loggedAt.year, e.loggedAt.month, e.loggedAt.day));
      }
    }
    dates.sort((a, b) => b.compareTo(a));
    return dates;
  }

  // --- Computed daily totals ---
  double todayCalories() => todayEntries.fold(0, (s, e) => s + e.calories);
  double todayProtein() => todayEntries.fold(0, (s, e) => s + e.protein);
  double todayCarbs() => todayEntries.fold(0, (s, e) => s + e.carbs);
  double todayFat() => todayEntries.fold(0, (s, e) => s + e.fat);

  double caloriesTotalsForDay(DateTime d) =>
      entriesForDay(d).fold(0, (s, e) => s + e.calories);

  // --- Activity ---
  List<ActivityEntry> activitiesForDay(DateTime date) {
    final key = _dayKey(date);
    return _activities.where((a) => _dayKey(a.loggedAt) == key).toList();
  }

  List<ActivityEntry> get todayActivities => activitiesForDay(DateTime.now());

  double todayBurned() =>
      todayActivities.fold(0, (s, a) => s + a.caloriesBurned);

  double todayNet() => todayCalories() - todayBurned();

  // --- Weight log ---
  List<WeightEntry> get _sortedWeightLog =>
      ([..._weightLog]..sort((a, b) => a.loggedAt.compareTo(b.loggedAt)));

  WeightEntry? get latestWeight =>
      _weightLog.isEmpty ? null : _sortedWeightLog.last;

  List<WeightEntry> get recentWeightEntries {
    final sorted = _sortedWeightLog;
    return sorted.length > 30 ? sorted.sublist(sorted.length - 30) : sorted;
  }

  /// The trend chart's input: the last [days] days, oldest first, with the
  /// 7-day moving average worked out. See [weightTrend].
  WeightTrend weightTrendFor(int days) => weightTrend(_weightLog, days: days);

  /// Whether a weight has been logged on the calendar day of [date].
  bool hasWeightOn(DateTime date) {
    final key = _dayKey(date);
    return _weightLog.any((e) => _dayKey(e.loggedAt) == key);
  }

  // --- Mutators ---
  /// Logs [item] at [grams] into [meal].
  ///
  /// [at] back-dates the entry; it defaults to now. [unit] is how the amount
  /// was typed, remembered for next time. Returns the new entry, so the
  /// caller can offer to undo it.
  ///
  /// [promptReview] false keeps the store-review prompt off this log; the
  /// food detail screen passes false when an interstitial is about to show
  /// on the same tap. The prompt never delays or breaks the log itself.
  Future<FoodEntry> logFood(FoodItem item, double grams, MealType meal,
      {DateTime? at,
      ServingUnit unit = ServingUnit.grams,
      bool promptReview = true}) async {
    // Logging food is the whole point of the app, so this is the activation
    // signal the ad campaigns should optimise toward — an install that never
    // logs anything is not a user. Read before the entry is appended.
    final isFirstEver = _allEntries.isEmpty;

    final entry = FoodEntry(
      id: _uuid.v4(),
      foodItemId: item.id,
      foodName: item.name,
      foodBrand: item.brand,
      servingGrams: grams,
      caloriesPer100: item.caloriesPer100,
      proteinPer100: item.proteinPer100,
      carbsPer100: item.carbsPer100,
      fatPer100: item.fatPer100,
      meal: meal,
      loggedAt: at ?? DateTime.now(),
      // Snapshotted for the same reason the macros are: the food can be
      // edited or deleted later, and a past entry must keep meaning what it
      // meant on the day it was logged.
      servingSizeGrams: item.servingSizeGrams,
      unit: unit,
      facts: item.facts,
    );
    _allEntries = [..._allEntries, entry];
    await _storage.saveEntries(_allEntries);

    // Update recents (most recent first, the last [maxRecents] unique by id).
    _recents = [
      item,
      ..._recents.where((r) => r.id != item.id),
    ].take(maxRecents).toList();
    await _storage.saveRecents(_recents);

    // Update streak.
    await _updateStreak(entry.loggedAt);

    _pushDays([entry.loggedAt]);

    AnalyticsService.instance.logEvent('food_logged', {
      'meal': meal.name,
      'source': item.isCustom ? 'custom' : 'database',
    });
    if (isFirstEver) {
      // The once-per-user activation event, kept separate so it can be
      // imported into Google Ads as a conversion on its own. Strictly it is
      // "first entry while none exist", so clearing the whole diary and
      // logging again would re-fire it — rare enough not to distort UA.
      AnalyticsService.instance.logEvent('first_food_logged');
    }

    notifyListeners();

    // Prompt for a review after 3+ day streak, at most once every 60 days.
    // Last, unawaited and guarded: the entry is already saved, and when this
    // threw (a platform failure in the review plugin) logFood failed after
    // the save, so the user tapped again and logged the same food twice.
    if (promptReview) unawaited(_maybeRequestReview());
    return entry;
  }

  /// Sends the diary of [days] on to where it is mirrored: the home screen
  /// widget, which only knows today, and Health, which gets every day that
  /// changed. Called after any change to the entries.
  void _pushDays(Iterable<DateTime> days) {
    _pushWidgetTotals();
    if (!healthSyncEnabled) return;
    final sent = <String>{};
    for (final d in days) {
      if (!sent.add(_dayKey(d))) continue;
      HealthSyncService.instance.onDayChanged(d, entriesForDay(d));
    }
  }

  /// The app came back to the front. When midnight passed in the meantime,
  /// everything that says "today" has to move on.
  void checkNewDay() {
    final day = _dayKey(DateTime.now());
    if (day == _shownDay) return;
    _shownDay = day;
    _pushWidgetTotals();
    notifyListeners();
  }

  /// Mirrors today's totals onto the home screen widget.
  void _pushWidgetTotals() {
    unawaited(WidgetService.instance.update(WidgetDay(
      day: DateTime.now(),
      eaten: todayCalories(),
      burned: todayBurned(),
      goal: _goals.dailyCalories,
      protein: (eaten: todayProtein(), goal: _goals.proteinGrams),
      carbs: (eaten: todayCarbs(), goal: _goals.carbsGrams),
      fat: (eaten: todayFat(), goal: _goals.fatGrams),
    )));
  }

  Future<void> deleteEntry(String entryId) => deleteEntries({entryId});

  Future<void> deleteEntries(Set<String> ids) async {
    final days = [
      for (final e in _allEntries)
        if (ids.contains(e.id)) e.loggedAt,
    ];
    if (days.isEmpty) return;
    _allEntries = _allEntries.where((e) => !ids.contains(e.id)).toList();
    await _storage.saveEntries(_allEntries);
    await _shortenStreak(days);
    _pushDays(days);
    notifyListeners();
  }

  /// Corrects an entry: its amount, and optionally the unit that amount was
  /// typed in or the meal it belongs to. Everything else about it stays.
  Future<void> updateEntryServing(String entryId, double newGrams,
      {ServingUnit? unit, MealType? meal}) async {
    final idx = _allEntries.indexWhere((e) => e.id == entryId);
    if (idx < 0) return;
    final updated = _allEntries[idx]
        .copyWith(servingGrams: newGrams, unit: unit, meal: meal);
    _allEntries = [..._allEntries]..[idx] = updated;
    await _storage.saveEntries(_allEntries);
    _pushDays([updated.loggedAt]);
    notifyListeners();
  }

  Future<void> toggleFavourite(FoodItem item) async {
    final exists = _favourites.any((f) => f.id == item.id);
    if (exists) {
      _favourites = _favourites.where((f) => f.id != item.id).toList();
    } else {
      _favourites = [item.copyWith(isFavourite: true), ..._favourites];
    }
    await _storage.saveFavourites(_favourites);
    notifyListeners();
  }

  bool isFavourite(String foodId) => _favourites.any((f) => f.id == foodId);

  // --- Water intake ---
  Future<void> addWater() => _setWater(waterGlasses + 1);

  Future<void> removeWater() => _setWater(math.max(0, waterGlasses - 1));

  Future<void> resetWater() => _setWater(0);

  Future<void> _setWater(int glasses) async {
    final day = _dayKey(DateTime.now());
    _waterDay = day;
    _waterGlasses = glasses;
    await _storage.setWater(day, glasses);
    notifyListeners();
  }

  Future<void> setWaterSettings(
      {required bool enabled, required int goal}) async {
    await _storage.setWaterSettings(enabled, goal);
    notifyListeners();
  }

  // --- Fasting ---

  FastingSettings get fasting => _fasting ?? const FastingSettings();

  /// Why this person can't start a fast, or null when nothing speaks against
  /// it. Growing children and people who weigh too little have to eat.
  FastingBlock? get fastingBlock => switch (profileNow) {
        final p? when p.isMinor => FastingBlock.minor,
        final p? when p.isUnderweight => FastingBlock.underweight,
        _ => null,
      };

  /// Whether the timer is on the home screen. A fast that is going on stays
  /// there until it is ended, whatever changed in the meantime.
  bool get showFasting =>
      runningFast != null || fasting.enabled && fastingBlock == null;

  Fast? get runningFast =>
      _fasts.isNotEmpty && _fasts.first.isRunning ? _fasts.first : null;

  /// The ones that are over, the last one first.
  List<Fast> get pastFasts =>
      [for (final f in _fasts) if (!f.isRunning) f];

  /// Whether there is anything to plan notifications from.
  bool get plansReminders =>
      _storage.reminderChosen || _mealReminders != null || _fasting != null;

  /// Turning the timer off ends the fast that is going on.
  Future<void> setFasting(FastingSettings settings) async {
    _fasting = settings;
    await _storage.saveFasting(settings);
    if (!settings.enabled && runningFast != null) {
      await endFast(DateTime.now());
    } else {
      notifyListeners();
    }
  }

  /// Another goal, also for the fast that is going on.
  Future<void> setFastGoal(int hours) async {
    if (runningFast case final fast?) {
      _fasts = [fast.copyWith(goalHours: hours), ..._fasts.skip(1)];
      await _storage.saveFasts(_fasts);
    }
    await setFasting(fasting.copyWith(goalHours: hours));
  }

  /// Starts a fast at [at], or moves the start of the one that is going on.
  /// False when the last one wasn't over yet at that time.
  Future<bool> startFast(DateTime at) async {
    final running = runningFast;
    final past = pastFasts;
    if (past.isNotEmpty && past.first.end!.isAfter(at)) return false;
    await _saveFasts([
      running?.copyWith(start: at, notEaten: const []) ??
          Fast(start: at, goalHours: fasting.goalHours),
      ...past,
    ]);
    return true;
  }

  /// Ends the fast that is going on and returns it as it was kept, or null
  /// when it wasn't: started by mistake, or forgotten.
  Future<Fast?> endFast(DateTime at) async {
    final running = runningFast;
    if (running == null) return null;
    final ended = running.copyWith(end: at);
    final length = ended.lengthAt(at);
    final keep = length >= Fast.shortest && length <= Fast.longest;
    await _saveFasts([if (keep) ended, ...pastFasts]);
    return keep ? ended : null;
  }

  /// Takes [endFast] back: [running] goes on as if nothing happened.
  Future<void> resumeFast(Fast running) async {
    if (runningFast != null) return;
    await _saveFasts([
      running,
      ...pastFasts.where((f) => f.start != running.start),
    ]);
  }

  Future<void> deleteFast(Fast fast) =>
      _saveFasts(_fasts.where((f) => f != fast));

  /// Puts back what [deleteFast] took away.
  Future<void> addFast(Fast fast) => _saveFasts([..._fasts, fast]);

  Future<void> _saveFasts(Iterable<Fast> fasts) async {
    _fasts = _newestFirst(fasts);
    await _storage.saveFasts(_fasts);
    notifyListeners();
  }

  static List<Fast> _newestFirst(Iterable<Fast> fasts) =>
      fasts.toList()..sort((a, b) => b.start.compareTo(a.start));

  /// When something was eaten during the fast that is going on, going by the
  /// diary. The first hour doesn't count: that is dinner, logged a little
  /// later. Coffee and tea without anything in it don't count either.
  DateTime? get eatenDuringFast {
    final fast = runningFast;
    if (fast == null) return null;
    final now = DateTime.now();
    final from = fast.start.add(Fast.shortest);
    DateTime? first;
    for (final e in _allEntries) {
      if (e.loggedAt.isBefore(from) ||
          e.loggedAt.isAfter(now) ||
          e.calories < 10 ||
          fast.notEaten.contains(e.id)) {
        continue;
      }
      if (first == null || e.loggedAt.isBefore(first)) first = e.loggedAt;
    }
    return first;
  }

  /// Somebody is still fasting, whatever the diary says so far.
  Future<void> goOnFasting() async {
    final fast = runningFast;
    if (fast == null) return;
    await _saveFasts([
      fast.copyWith(notEaten: [
        for (final e in _allEntries)
          if (!e.loggedAt.isBefore(fast.start)) e.id,
      ]),
      ...pastFasts,
    ]);
  }

  // --- Copying ---
  /// Copies [source] to the day of [to] (default: today), each entry at the
  /// hour it had but never later than now, and returns the copies so the
  /// caller can offer to undo.
  Future<List<FoodEntry>> copyEntries(Iterable<FoodEntry> source,
      {DateTime? to}) async {
    final now = DateTime.now();
    final day = to ?? now;
    DateTime timeOf(FoodEntry e) {
      final t = DateTime(day.year, day.month, day.day, e.loggedAt.hour,
          e.loggedAt.minute);
      return t.isAfter(now) ? now : t;
    }

    final copies = [
      for (final e in source)
        e.copyWith(id: _uuid.v4(), loggedAt: timeOf(e)),
    ];
    if (copies.isEmpty) return const [];

    _allEntries = [..._allEntries, ...copies];
    await _storage.saveEntries(_allEntries);
    await _updateStreak(day);
    _pushDays([day]);
    notifyListeners();
    return copies;
  }

  Future<int> copyYesterdayEntries() async =>
      (await copyEntries(yesterdayEntries)).length;

  Future<void> saveGoals(NutritionGoals goals) async {
    _goals = goals;
    await _storage.saveGoals(goals);
    _pushWidgetTotals();
    notifyListeners();
  }

  Future<void> setReminder(
      {required bool enabled,
      required int hour,
      required int minute}) async {
    await _storage.setReminder(enabled, hour, minute);
    notifyListeners();
  }

  // --- Activity logging ---
  Future<void> logActivity(ActivityEntry entry) async {
    _activities = [..._activities, entry];
    await _storage.saveActivities(_activities);
    _pushWidgetTotals();
    notifyListeners();
  }

  Future<void> deleteActivity(String id) async {
    _activities = _activities.where((a) => a.id != id).toList();
    await _storage.saveActivities(_activities);
    _pushWidgetTotals();
    notifyListeners();
  }

  // --- Weight logging ---
  /// Records [kg] at [at] (default: now). Always kilograms — the card
  /// converts from the user's unit before calling this, so the log never
  /// mixes units. [fromHealth] marks an entry read back from Apple Health /
  /// Health Connect, which must not be written to Health again.
  Future<void> logWeight(double kg,
      {DateTime? at, bool fromHealth = false}) async {
    final entry = WeightEntry(
      id: fromHealth ? 'health-${_uuid.v4()}' : _uuid.v4(),
      kg: kg,
      loggedAt: at ?? DateTime.now(),
    );
    _weightLog = [..._weightLog, entry];
    await _storage.saveWeightLog(_weightLog);
    if (!fromHealth) HealthSyncService.instance.onWeightLogged(entry);
    notifyListeners();
  }

  Future<void> setWeightUnit(WeightUnit unit) async {
    if (unit == _weightUnit) return;
    _weightUnit = unit;
    await _storage.setWeightUnit(unit.name);
    notifyListeners();
  }

  // --- Health sync (Premium) ---
  bool get healthSyncEnabled =>
      PlatformCaps.health && _storage.healthSyncEnabled;

  Future<void> setHealthSyncEnabled(bool enabled) async {
    await _storage.setHealthSyncEnabled(enabled);
    if (enabled) _pushHealthTotals();
    notifyListeners();
  }

  /// Mirrors today's diary to Apple Health / Health Connect when the user
  /// has turned that on. Fire-and-forget, like the widget: the log must
  /// never wait on, or fail because of, a health store.
  void _pushHealthTotals() {
    if (!healthSyncEnabled) return;
    final now = DateTime.now();
    HealthSyncService.instance.onDayChanged(now, entriesForDay(now));
  }

  /// Looks up the facts of [item] when it was saved before the app knew about
  /// them, or those of its ingredients when it is a recipe, and gives it back
  /// with what was found.
  Future<FoodItem> lookUpFacts(FoodItem item, FoodSearchService source) async {
    if (item.facts != null) return item;
    final recipe =
        _recipes.where((r) => r.toFoodItem().id == item.id).firstOrNull;
    if (recipe == null) {
      final facts = await source.factsFor(item);
      if (facts == null) return item;
      await learnFacts(item, facts);
      return item.copyWith(facts: facts);
    }
    for (final i in recipe.ingredients) {
      final facts = await source.factsFor(i.item);
      if (facts != null) await learnFacts(i.item, facts);
    }
    final now = _current(item);
    if (now.facts case final facts?) await learnFacts(now, facts);
    return now;
  }

  /// Fills in [facts] for [item] wherever they were unknown when it was
  /// saved: the diary, the recents, the favourites and the recipes. Where it
  /// was saved with other calories it was another product then, and stays
  /// unknown.
  Future<void> learnFacts(FoodItem item, NutrientFacts facts) async {
    bool needs(NutrientFacts? known) => known?.lacksAnyOf(facts) ?? true;
    NutrientFacts filled(NutrientFacts? known) =>
        known?.filledFrom(facts) ?? facts;
    bool entry(FoodEntry e) =>
        e.foodItemId == item.id &&
        (e.caloriesPer100 - item.caloriesPer100).abs() < 1 &&
        needs(e.facts);
    bool food(FoodItem i) => i.sameProductAs(item) && needs(i.facts);
    FoodItem taught(FoodItem i) =>
        food(i) ? i.copyWith(facts: filled(i.facts)) : i;

    if (_allEntries.any(entry)) {
      _allEntries = [
        for (final e in _allEntries)
          entry(e) ? e.copyWith(facts: filled(e.facts)) : e,
      ];
      await _storage.saveEntries(_allEntries);
    }
    if (_recents.any(food)) {
      _recents = _recents.map(taught).toList();
      await _storage.saveRecents(_recents);
    }
    if (_favourites.any(food)) {
      _favourites = _favourites.map(taught).toList();
      await _storage.saveFavourites(_favourites);
    }
    await _changeIngredients(food, taught);
    notifyListeners();
  }

  /// Replaces the ingredients [where] says so in every recipe.
  Future<void> _changeIngredients(
      bool Function(FoodItem) where, FoodItem Function(FoodItem) by) async {
    if (!_recipes.any((r) => r.ingredients.any((i) => where(i.item)))) return;
    _recipes = [
      for (final r in _recipes)
        r.withIngredients([
          for (final i in r.ingredients)
            where(i.item)
                ? RecipeIngredient(item: by(i.item), grams: i.grams)
                : i,
        ]),
    ];
    await _storage.saveRecipes(_recipes);
  }

  // --- Custom foods ---
  /// The user's own food for a scanned [barcode]. Scanners differ in whether
  /// they give a leading zero.
  FoodItem? customFoodFor(String barcode) {
    String digits(String code) =>
        code.trim().replaceFirst(RegExp('^0+'), '');
    final wanted = digits(barcode);
    if (wanted.isEmpty) return null;
    for (final f in _customFoods) {
      if (f.barcode case final own? when digits(own) == wanted) return f;
    }
    return null;
  }

  /// Whether [id] is one of the user's own foods, which can be changed.
  bool isCustomFood(String id) => _customFoods.any((f) => f.id == id);

  Future<void> addCustomFood(FoodItem item) async {
    _customFoods = [item, ..._customFoods];
    await _storage.saveCustomFoods(_customFoods);
    notifyListeners();
  }

  /// Changes one of the user's own foods, also where a recipe uses it. What
  /// was logged with it stays as it was.
  Future<void> updateCustomFood(FoodItem item) async {
    final idx = _customFoods.indexWhere((f) => f.id == item.id);
    if (idx < 0) return;
    _customFoods = [..._customFoods]..[idx] = item;
    await _storage.saveCustomFoods(_customFoods);
    await _changeIngredients((i) => i.id == item.id, (_) => item);
    // The diary only learns what it didn't know: the fibre of a food that was
    // typed in before there was a field for it.
    if (item.facts case final facts? when !facts.isEmpty) {
      await learnFacts(item, facts);
    }
    notifyListeners();
  }

  /// Takes one of the user's own foods out of every list. The diary and the
  /// recipes keep the copy they have.
  Future<void> deleteCustomFood(String id) async {
    bool other(FoodItem f) => f.id != id;
    _customFoods = _customFoods.where(other).toList();
    _recents = _recents.where(other).toList();
    _favourites = _favourites.where(other).toList();
    await _storage.saveCustomFoods(_customFoods);
    await _storage.saveRecents(_recents);
    await _storage.saveFavourites(_favourites);
    notifyListeners();
  }

  // --- Recipes ---
  Future<void> saveRecipe(Recipe recipe) async {
    final idx = _recipes.indexWhere((r) => r.id == recipe.id);
    if (idx >= 0) {
      _recipes = [..._recipes.sublist(0, idx), recipe, ..._recipes.sublist(idx + 1)];
    } else {
      _recipes = [recipe, ..._recipes];
    }
    await _storage.saveRecipes(_recipes);
    notifyListeners();
  }

  Future<void> deleteRecipe(String id) async {
    _recipes = _recipes.where((r) => r.id != id).toList();
    await _storage.saveRecipes(_recipes);
    notifyListeners();
  }

  Future<FoodEntry> logRecipe(
      Recipe recipe, double servingCount, MealType meal,
      {DateTime? at, bool promptReview = true}) {
    return logFood(recipe.toFoodItem(), recipe.gramsPerServing * servingCount,
        meal,
        at: at, unit: ServingUnit.serving, promptReview: promptReview);
  }

  // --- User profile ---
  Future<void> saveUserProfile(UserProfile profile) async {
    _userProfile = profile;
    await _storage.saveUserProfile(profile);
    notifyListeners();
  }

  /// Keeps what somebody just filled in about themselves. Another weight than
  /// that of the last weigh-in is a weigh-in as well: [profileNow] would go on
  /// with the old one otherwise.
  Future<void> saveAnswers(UserProfile profile) async {
    await saveUserProfile(profile);
    final last = latestWeight?.kg;
    // The field shows one decimal, so half of that is no change.
    if (last == null || (last - profile.weightKg).abs() > 0.06) {
      await logWeight(profile.weightKg);
    }
  }

  // --- Target weight ---

  /// The profile with the last weigh-in as its weight: people fill in the
  /// calculator once and stand on the scale more often.
  UserProfile? get profileNow =>
      _userProfile?.copyWith(weightKg: latestWeight?.kg);

  /// Whether the last weigh-in is at the target weight or past it.
  bool get targetReached => switch ((_weightPlan, latestWeight)) {
        (final plan?, final last?) => plan.isReachedAt(last.kg),
        _ => false,
      };

  /// Starts [plan], or goes on with a changed one. With [calories] these
  /// become the daily goal, with the macros in the same proportions as now.
  Future<void> setWeightPlan(WeightPlan plan, {int? calories}) async {
    _weightPlan = plan;
    await _storage.saveWeightPlan(plan);
    if (_userProfile case final profile?) {
      _userProfile = profile.copyWith(weightGoal: plan.direction);
      await _storage.saveUserProfile(_userProfile!);
    }
    if (calories != null) {
      _goals = _goals.scaledTo(calories);
      await _storage.saveGoals(_goals);
      _pushWidgetTotals();
    }
    notifyListeners();
  }

  /// The daily goal stays as it is.
  Future<void> removeWeightPlan() async {
    _weightPlan = null;
    await _storage.saveWeightPlan(null);
    notifyListeners();
  }

  /// What the diary and the scale say about the calories [profileNow] uses.
  /// Null without a profile.
  EnergyCheck? energyCheckAt(DateTime now) {
    final profile = profileNow;
    if (profile == null) return null;
    final eaten = <DateTime, DayMeals>{}, burned = <DateTime, double>{};
    // Years of diary have nothing to say about the last weeks.
    final first =
        DateTime(now.year, now.month, now.day - EnergyCheck.windowDays);
    DateTime dayOf(DateTime at) => DateTime(at.year, at.month, at.day);

    for (final e in _allEntries) {
      if (e.loggedAt.isBefore(first)) continue;
      final meals = eaten[dayOf(e.loggedAt)] ??= {};
      meals[e.meal] = (meals[e.meal] ?? 0) + e.calories;
    }
    for (final a in _activities) {
      if (a.loggedAt.isBefore(first)) continue;
      final day = dayOf(a.loggedAt);
      burned[day] = (burned[day] ?? 0) + a.caloriesBurned;
    }
    return energyCheck(
      weightLog: _weightLog,
      eaten: eaten,
      burned: burned,
      formula: profile.tdee,
      resting: profile.bmr,
      now: now,
    );
  }

  /// What that means for the daily goal of the plan. Null without a plan or a
  /// profile.
  GoalAdvice? goalAdviceAt(DateTime now) {
    final plan = _weightPlan;
    final profile = profileNow;
    final check = energyCheckAt(now);
    if (plan == null || profile == null || check == null) return null;
    return GoalAdvice(
      plan: plan,
      profile: profile,
      check: check,
      goal: _goals.dailyCalories,
      now: now,
    );
  }

  bool get onboardingDone => _storage.onboardingDone;
  Future<void> markOnboardingDone() => _storage.setOnboardingDone(true);

  // --- Backup ---

  /// Everything on this phone, for a file to keep.
  Backup backup() => Backup(
        createdAt: DateTime.now(),
        entries: _allEntries,
        weightLog: _weightLog,
        activities: _activities,
        favourites: _favourites,
        recents: _recents,
        customFoods: _customFoods,
        recipes: _recipes,
        fasts: _fasts,
        streak: _streak,
        lastLogged: _lastLoggedDate,
        waterDay: _waterDay,
        waterGlasses: _waterGlasses,
        settings: BackupSettings(
          goals: _goals,
          profile: _userProfile,
          weightPlan: _weightPlan,
          weightUnit: _weightUnit.name,
          themeMode: _storage.themeMode,
          water: (enabled: waterEnabled, goal: waterGoal),
          reminder: (
            enabled: reminderEnabled,
            hour: reminderHour,
            minute: reminderMinute,
          ),
          mealReminders: _mealReminders,
          fasting: _fasting,
        ),
      );

  /// Adds what [backup] has and this phone does not. What is already here
  /// stays as it is, so a second time changes nothing. Settings in the
  /// backup replace those of the phone; without them the phone keeps its own.
  ///
  /// The caller plans the reminder and shows the new theme. Health gets
  /// nothing: the phone that logged these days has already sent them.
  Future<void> restore(Backup backup) async {
    final added = backup.newFor(this.backup());

    _allEntries = [..._allEntries, ...added.entries];
    _weightLog = [..._weightLog, ...added.weightLog];
    _activities = [..._activities, ...added.activities];
    _favourites = [..._favourites, ...added.favourites];
    _recents = [..._recents, ...added.recents].take(maxRecents).toList();
    _customFoods = [..._customFoods, ...added.customFoods];
    _recipes = [..._recipes, ...added.recipes];
    _fasts = _newestFirst([..._fasts, ...added.fasts]);
    await _storage.saveEntries(_allEntries);
    await _storage.saveWeightLog(_weightLog);
    await _storage.saveActivities(_activities);
    await _storage.saveFavourites(_favourites);
    await _storage.saveRecents(_recents);
    await _storage.saveCustomFoods(_customFoods);
    await _storage.saveRecipes(_recipes);
    await _storage.saveFasts(_fasts);

    final today = _dayKey(DateTime.now());
    if (backup.waterDay == today && backup.waterGlasses > waterGlasses) {
      _waterDay = today;
      _waterGlasses = backup.waterGlasses;
      await _storage.setWater(today, _waterGlasses);
    }
    await _mergeStreak(backup.streak, backup.lastLogged);
    if (backup.settings case final settings?) await _useSettings(settings);

    _pushWidgetTotals();
    notifyListeners();
  }

  Future<void> _useSettings(BackupSettings s) async {
    if (s.goals case final goals?) {
      _goals = goals;
      await _storage.saveGoals(goals);
    }
    if (s.profile case final profile?) {
      _userProfile = profile;
      await _storage.saveUserProfile(profile);
    }
    if (s.weightPlan case final plan?) {
      _weightPlan = plan;
      await _storage.saveWeightPlan(plan);
    }
    if (s.weightUnit case final unit?) {
      _weightUnit = WeightUnit.parse(unit);
      await _storage.setWeightUnit(unit);
    }
    if (s.themeMode case final mode?) await _storage.setThemeMode(mode);
    if (s.water case final water?) {
      await _storage.setWaterSettings(water.enabled, water.goal);
    }
    if (s.reminder case final r?) {
      await _storage.setReminder(r.enabled, r.hour, r.minute);
    }
    if (s.mealReminders case final meals?) {
      _mealReminders = meals;
      await _storage.saveMealReminders(meals);
    }
    if (s.fasting case final fasting?) {
      _fasting = fasting;
      await _storage.saveFasting(fasting);
    }
  }

  // --- Review prompt ---

  /// Stands in for the store review call in tests. Resolves true when the
  /// prompt was requested.
  @visibleForTesting
  Future<bool> Function()? debugRequestReview;

  /// Never throws: see [logFood].
  Future<void> _maybeRequestReview() async {
    try {
      if (streak < 3) return;

      final lastRaw = _storage.lastReviewDate;
      if (lastRaw != null) {
        final last = DateTime.tryParse(lastRaw);
        if (last != null && DateTime.now().difference(last).inDays < 60) {
          return;
        }
      }

      final requested = await (debugRequestReview ?? _requestStoreReview)();
      if (!requested) return;
      // Record the date only after a successful call so a platform failure
      // doesn't silently burn the 60-day cooldown.
      await _storage.setLastReviewDate(DateTime.now().toIso8601String());
    } catch (e) {
      debugPrint('[review] prompt failed: $e');
    }
  }

  static Future<bool> _requestStoreReview() async {
    final review = InAppReview.instance;
    if (!await review.isAvailable()) return false;
    await review.requestReview();
    return true;
  }

  // --- Internal ---
  String _dayKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  static DateTime _dayBefore(DateTime d) =>
      DateTime(d.year, d.month, d.day - 1);

  /// Counts [day] towards the streak after something was logged on it.
  ///
  /// Logging today extends or restarts the streak. Filling in an earlier day
  /// can only repair it: the unbroken run of logged days up to today (or
  /// yesterday, while today is still empty) replaces the streak when it is
  /// longer, and never shortens one.
  Future<void> _updateStreak(DateTime day) async {
    final now = DateTime.now();
    final todayKey = _dayKey(now);
    final yKey = _dayKey(_dayBefore(now));
    var count = streak;
    var last = _lastLoggedDate;

    if (_dayKey(day) == todayKey && last != todayKey) {
      count = last == yKey ? count + 1 : 1; // Reset — missed a day.
      last = todayKey;
    }

    final logged = {for (final e in _allEntries) _dayKey(e.loggedAt)};
    final end = logged.contains(todayKey) ? now : _dayBefore(now);
    var run = 0;
    for (var d = end; logged.contains(_dayKey(d)); d = _dayBefore(d)) {
      run++;
    }
    if (run > count) {
      count = run;
      last = _dayKey(end);
    }

    if (last == null || count == 0) return;
    await _setStreak(count, last);
  }

  /// Takes back what entries on [days] did for the streak, after they were
  /// deleted. A day with nothing left on it breaks the run: what counts is
  /// the part after it, or the part before it when it was the last day.
  Future<void> _shortenStreak(Iterable<DateTime> days) async {
    final logged = {for (final e in _allEntries) _dayKey(e.loggedAt)};
    final empty = {
      for (final d in days)
        if (!logged.contains(_dayKey(d))) _dayKey(d),
    };
    final stored = DateTime.tryParse(_lastLoggedDate ?? '');
    if (empty.isEmpty || stored == null) return;

    var count = _streak;
    var last = stored;
    while (count > 0 && empty.contains(_dayKey(last))) {
      last = _dayBefore(last);
      count--;
    }
    var kept = 0;
    for (var d = last;
        kept < count && !empty.contains(_dayKey(d));
        d = _dayBefore(d)) {
      kept++;
    }
    await _setStreak(kept, _dayKey(last));
  }

  /// The streak after days came in from a backup: that of the phone, that of
  /// the backup or the run of days that are now in the diary, whichever is
  /// the most recent, and then the longest.
  Future<void> _mergeStreak(int count, String? last) async {
    final today = _dayKey(DateTime.now());
    final logged = {for (final e in _allEntries) _dayKey(e.loggedAt)};
    final past = logged.where((d) => d.compareTo(today) <= 0);

    var run = 0;
    String? end;
    if (past.isNotEmpty) {
      end = past.reduce((a, b) => a.compareTo(b) > 0 ? a : b);
      for (var d = DateTime.parse(end);
          logged.contains(_dayKey(d));
          d = _dayBefore(d)) {
        run++;
      }
    }

    for (final (c, l) in [(count, last), (run, end)]) {
      if (c <= 0 || l == null || l.compareTo(today) > 0) continue;
      final newer = l.compareTo(_lastLoggedDate ?? '');
      if (newer > 0 || newer == 0 && c > _streak) await _setStreak(c, l);
    }
  }

  Future<void> _setStreak(int count, String last) async {
    if (count == _streak && last == _lastLoggedDate) return;
    _streak = count;
    _lastLoggedDate = last;
    await _storage.setStreak(count);
    await _storage.setLastLoggedDate(last);
  }
}
