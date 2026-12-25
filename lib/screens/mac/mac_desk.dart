import 'package:flutter/material.dart';

import '../../models/food_entry.dart';
import '../../models/food_item.dart';
import '../../services/food_search_service.dart';
import '../../services/food_store.dart';
import '../../utils/meal_time.dart';
import 'food_finder.dart';

enum MacSection { today, history, goals, settings }

/// What the Mac window shows: the section, the day in it and the food search
/// beside that day. The sidebar, the menu bar, the keyboard and a day that is
/// clicked in History all go through here.
class MacDesk extends ChangeNotifier {
  MacDesk(this._store, {FoodSearchService? searchService})
    : finder = FoodFinder(_store, source: searchService);

  final FoodStore _store;
  final FoodFinder finder;

  @override
  void dispose() {
    finder.dispose();
    super.dispose();
  }

  MacSection _section = MacSection.today;
  MacSection get section => _section;

  void open(MacSection section) {
    // The section itself, not the page that is open in it.
    if (section == MacSection.history) _reportOpen = false;
    _section = section;
    notifyListeners();
  }

  bool _reportOpen = false;

  /// Whether History shows the report instead of the days.
  bool get reportOpen => _reportOpen;

  void openReport() {
    _reportOpen = true;
    notifyListeners();
  }

  void closeReport() {
    if (!_reportOpen) return;
    _reportOpen = false;
    notifyListeners();
  }

  DateTime? _day;

  /// The day on screen; null follows the calendar, so a window that is open
  /// at midnight shows the new day.
  DateTime? get day =>
      _day == null || isSameDay(_day!, DateTime.now()) ? null : _day;
  DateTime get shownDay => day ?? DateUtils.dateOnly(DateTime.now());
  bool get isToday => day == null;

  void openDay(DateTime? day) {
    final today = DateUtils.dateOnly(DateTime.now());
    final date = day == null ? today : DateUtils.dateOnly(day);
    // Nothing can be eaten tomorrow.
    _day = date.isBefore(today) ? date : null;
    _section = MacSection.today;
    finder.day = _day;
    notifyListeners();
  }

  void goToToday() => openDay(null);

  void step(int days) {
    final from = shownDay;
    openDay(DateTime(from.year, from.month, from.day + days));
  }

  /// Opens the food list next to the day, for [meal] or the one that fits.
  void addFood({MealType? meal}) {
    open(MacSection.today);
    finder.start(meal: meal);
  }

  /// Adds [item] to [meal] of the day on screen, as much as last time.
  Future<void> logAgain(FoodItem item, MealType meal) {
    final amount = _store.amountFor(item);
    return _store.logFood(
      item,
      amount.gramsFor(item.servingSizeGrams),
      meal,
      at: logTimeFor(day, meal),
      unit: amount.unit,
      promptReview: false,
    );
  }

  /// The entries of the day on screen.
  List<FoodEntry> get entries => _store.entriesForDay(shownDay);
}
