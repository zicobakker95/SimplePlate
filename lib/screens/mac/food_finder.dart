import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/food_entry.dart';
import '../../models/food_item.dart';
import '../../models/recipe.dart';
import '../../models/serving_unit.dart';
import '../../services/food_search_service.dart';
import '../../services/food_store.dart';
import '../../utils/meal_time.dart';

/// Something in the food list that the arrow keys can stop at.
sealed class FinderPick {
  const FinderPick(this.id);

  /// The same row keeps the same id while the list around it changes, so the
  /// highlight stays where it was when results come in from the internet.
  final String id;
}

class FoodPick extends FinderPick {
  FoodPick(this.item, {required String section, this.again = false})
    : super('$section/${item.id}');

  final FoodItem item;

  /// Logged before: shown with the amount of last time.
  final bool again;
}

class RecipePick extends FinderPick {
  RecipePick(this.recipe) : super('recipe/${recipe.id}');
  final Recipe recipe;
}

/// "Show all", "Create custom food" and the like.
class ActionPick extends FinderPick {
  const ActionPick(
    super.id, {
    required this.label,
    required this.icon,
    required this.run,
  });

  final String label;
  final IconData icon;
  final VoidCallback run;
}

/// What came of a barcode, when it wasn't a food to log.
enum BarcodeOutcome { invalid, unknown, withoutCalories, unreachable }

/// The food search of the Mac, without its looks: what is typed, what was
/// found, which row the arrow keys are on and which food is being added.
///
/// The phone has a screen for this (AddFoodScreen); here it lives next to the
/// day, so it outlasts everything that is logged through it.
class FoodFinder extends ChangeNotifier {
  FoodFinder(this._store, {FoodSearchService? source, this.onPick})
    : _givenSource = source {
    input.addListener(_onInput);
    field.addListener(notifyListeners);
  }

  final FoodStore _store;
  final FoodSearchService? _givenSource;

  FoodSearchService get source => _givenSource ?? FoodSearchService.instance;

  /// Set where a food is only chosen, as an ingredient of a recipe, and
  /// nothing is logged.
  final ValueChanged<FoodItem>? onPick;
  bool get picking => onPick != null;

  final input = TextEditingController();
  final field = FocusNode(debugLabel: 'food search');

  /// The language that is searched in; the widget keeps it up to date.
  Locale locale = const Locale('en');

  /// Typing pauses this long before a live search fires, as on the phone.
  static const debounce = Duration(milliseconds: 500);
  Timer? _debounce;
  StreamSubscription<FoodSearchResult>? _sub;

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    _sub?.cancel();
    field.dispose();
    input.dispose();
    super.dispose();
  }

  // ── Where to ───────────────────────────────────────────────────────────────

  bool _open = false;

  /// Whether the food list is asked for. A window with room for it shows it
  /// anyway.
  bool get open => _open || picking;

  DateTime? _day;

  /// The day foods are logged to; null means today. What is typed stays when
  /// it changes.
  DateTime? get day => _day;
  set day(DateTime? value) {
    if (value == _day) return;
    _day = value;
    _picked = null;
    notifyListeners();
  }

  MealType? _picked;
  DateTime? _pickedAt;

  /// The meal foods are logged to, and what the widget says about it. It only
  /// changes together with what is on screen.
  MealType get meal => _meal;
  late MealType _meal = _fittingMeal();
  set meal(MealType value) {
    _pick(value);
    notifyListeners();
  }

  void _pick(MealType value) {
    _picked = value;
    _pickedAt = DateTime.now();
  }

  /// The chosen meal, or the one that fits the time or the day. On a wide
  /// window the list is always there, so this morning's choice must not still
  /// stand at lunch.
  MealType _fittingMeal() {
    final now = DateTime.now();
    final picked = _picked;
    if (picked != null &&
        (_day != null ||
            now.difference(_pickedAt!) < const Duration(minutes: 15) ||
            mealForTime(_pickedAt!) == mealForTime(now))) {
      return picked;
    }
    return _day == null
        ? mealForTime(now)
        : firstEmptyMeal(_store.entriesForDay(_day!));
  }

  /// The window came to the front again, maybe hours later.
  void refresh() => notifyListeners();

  @override
  void notifyListeners() {
    if (_disposed) return;
    _meal = _fittingMeal();
    super.notifyListeners();
  }

  /// Opens the list and puts the cursor in the field.
  void start({MealType? meal}) {
    _open = true;
    if (meal != null) _pick(meal);
    if (_food != null || _recipe != null) _leaveAmount();
    focusField();
    notifyListeners();
  }

  void close() {
    _open = false;
    _picked = null;
    _barcodeMode = false;
    _outcome = null;
    _leaveAmount();
    input.clear();
    notifyListeners();
  }

  void focusField({bool select = true}) {
    field.requestFocus();
    if (!select) return;
    input.selection = TextSelection(
      baseOffset: 0,
      extentOffset: input.text.length,
    );
  }

  /// A letter typed while nothing had the focus: it belongs in the field.
  void typeAhead(String character) {
    _open = true;
    _leaveAmount();
    input.value = TextEditingValue(
      text: character,
      selection: TextSelection.collapsed(offset: character.length),
    );
    focusField(select: false);
  }

  /// One step back: out of the barcode, then the text, then the list.
  /// False when there was nowhere to go.
  bool back() {
    if (_food != null || _recipe != null) {
      _leaveAmount();
      focusField();
    } else if (_barcodeMode) {
      barcodeMode = false;
    } else if (input.text.isNotEmpty) {
      input.clear();
    } else if (_open && !picking) {
      close();
    } else {
      return false;
    }
    notifyListeners();
    return true;
  }

  /// The field was clicked: back to the list, with what was typed.
  void reopen() {
    _open = true;
    _leaveAmount();
    notifyListeners();
  }

  // ── Searching ──────────────────────────────────────────────────────────────

  String _text = '';
  String get query => _text.trim();

  /// The query the results and [unreachable] belong to.
  String _searched = '';
  bool get searched => query.isNotEmpty && _searched == query;

  List<FoodItem> _results = const [];
  List<FoodItem> get results => searched ? _results : const [];
  bool _fromCache = false, _offline = false, _loading = false, _failed = false;
  bool get fromCache => _fromCache;
  bool get offline => _offline;
  bool get loading => _loading;
  bool get unreachable => searched && _failed;

  void _onInput() {
    // The controller also reports a moved cursor.
    if (input.text == _text) return;
    _text = input.text;
    _cursor = null;
    _outcome = null;
    _expanded.clear();
    _food = null;
    _recipe = null;
    if (_text.isNotEmpty) _open = true;
    _debounce?.cancel();
    final q = query;
    if (q.isEmpty) {
      _forget();
    } else if (_barcodeMode) {
      // Waits for Return.
    } else if (q.length >= 2) {
      _debounce = Timer(debounce, () {
        final code = barcodeIn(q);
        code != null && hasCheckDigit(code) ? lookUp(code) : search();
      });
    }
    notifyListeners();
  }

  void _forget() {
    _sub?.cancel();
    _searched = '';
    _results = const [];
    _loading = _failed = false;
  }

  /// Searches Open Food Facts for what is typed now.
  void search() {
    final q = query;
    _debounce?.cancel();
    if (q.length < 2 || (q == _searched && !_loading && !_failed)) return;
    // Not awaited: cancelling waits for the request to finish. Results for an
    // old query are dropped by the checks below.
    unawaited(_sub?.cancel());
    _searched = q;
    _results = const [];
    _loading = true;
    _failed = _fromCache = _offline = false;
    notifyListeners();
    bool stale() => _disposed || _searched != q;
    _sub = source
        .search(q, locale: locale)
        .listen(
          (result) {
            if (stale()) return;
            _results = result.items;
            _fromCache = result.fromCache;
            _offline = result.offline;
            // A cached answer keeps the spinner: the live one is coming.
            _loading = result.fromCache && !result.offline;
            _failed = false;
            notifyListeners();
          },
          onError: (Object e) {
            if (stale()) return;
            debugPrint('Food search failed: $e');
            _loading = false;
            _failed = true;
            _results = const [];
            notifyListeners();
          },
          onDone: () {
            if (stale() || !_loading) return;
            _loading = false;
            notifyListeners();
          },
        );
  }

  // ── Barcodes ───────────────────────────────────────────────────────────────

  bool _barcodeMode = false;

  /// The field waits for the digits of a barcode instead of a name.
  bool get barcodeMode => _barcodeMode;
  set barcodeMode(bool value) {
    if (value == _barcodeMode) return;
    _barcodeMode = value;
    _open = true;
    _outcome = null;
    _leaveAmount();
    input.clear();
    field.requestFocus();
    notifyListeners();
  }

  bool _lookingUp = false;
  bool get lookingUp => _lookingUp;

  BarcodeOutcome? _outcome;
  BarcodeOutcome? get outcome => _outcome;

  /// The last barcode that was looked up, and what the database calls it.
  String _code = '';
  String get code => _code;
  String _codeName = '';
  String get codeName => _codeName;

  /// The digits of an EAN-8, UPC-A, EAN-13 or ITF-14 in [text], or null.
  static String? barcodeIn(String text) {
    final digits = text.replaceAll(RegExp(r'[\s-]'), '');
    if (!RegExp(r'^\d+$').hasMatch(digits)) return null;
    return const {8, 12, 13, 14}.contains(digits.length) ? digits : null;
  }

  /// Whether the last digit is the one the others lead to. While somebody is
  /// still typing, a longer number passes through a valid length.
  static bool hasCheckDigit(String code) {
    var sum = 0;
    for (var i = 0; i < code.length - 1; i++) {
      final fromRight = code.length - 1 - i;
      sum += (code.codeUnitAt(i) - 48) * (fromRight.isOdd ? 3 : 1);
    }
    return (10 - sum % 10) % 10 == code.codeUnitAt(code.length - 1) - 48;
  }

  Future<void> lookUp(String code) async {
    _debounce?.cancel();
    _code = code;
    _codeName = '';
    _outcome = null;
    // The user's own food for this barcode comes first: they typed it in
    // because the database didn't have it, or not right.
    final own = _store.customFoodFor(code);
    if (own != null) return choose(FoodPick(own, section: 'barcode'));
    final asked = input.text;
    _lookingUp = true;
    notifyListeners();
    FoodItem? found;
    BarcodeOutcome? outcome;
    try {
      found = await source.lookupBarcode(code);
      if (found == null) outcome = BarcodeOutcome.unknown;
      if (found != null && !found.hasKnownCalories) {
        outcome = BarcodeOutcome.withoutCalories;
      }
    } catch (e) {
      debugPrint('Barcode lookup failed: $e');
      outcome = BarcodeOutcome.unreachable;
    }
    if (_disposed) return;
    _lookingUp = false;
    // Something else was typed in the meantime.
    if (input.text != asked) return notifyListeners();
    _codeName = found?.name ?? '';
    _outcome = outcome;
    if (outcome == null) return choose(FoodPick(found!, section: 'barcode'));
    notifyListeners();
  }

  // ── The list ───────────────────────────────────────────────────────────────

  List<FinderPick> _picks = const [];
  String? _cursor;

  /// Sections that show everything they have.
  final _expanded = <String>{};
  bool isExpanded(String section) => _expanded.contains(section);

  /// Shows all of [section]. The highlight goes to [next], the first row that
  /// was hidden.
  void expand(String section, {required String next}) {
    _expanded.add(section);
    _cursor = next;
    notifyListeners();
  }

  /// The rows on screen, in order. Told by the widget while it builds them.
  void laidOut(List<FinderPick> picks) => _picks = picks;

  /// The highlighted row. While somebody types that is the first one; an
  /// untouched list has none, so a stray Return logs nothing.
  FinderPick? get current {
    for (final pick in _picks) {
      if (pick.id == _cursor) return pick;
    }
    return query.isEmpty ? null : _picks.firstOrNull;
  }

  bool get atTop => current == null || current?.id == _picks.firstOrNull?.id;

  void step(int by) {
    _open = true;
    if (_picks.isNotEmpty) {
      final now = current;
      final at = now == null ? (by > 0 ? -1 : 0) : _picks.indexOf(now);
      _cursor = _picks[(at + by).clamp(0, _picks.length - 1)].id;
    }
    notifyListeners();
  }

  /// Return in the field.
  void submit({bool again = false}) {
    final code = barcodeIn(query);
    // Looked up and not there: Return again takes the way out that is on
    // offer. After a lost connection it tries again.
    final answered =
        code == _code &&
        (_outcome == BarcodeOutcome.unknown ||
            _outcome == BarcodeOutcome.withoutCalories);
    if (code != null && !answered) {
      unawaited(lookUp(code));
      return;
    }
    if (_barcodeMode && !answered) {
      if (query.isNotEmpty) _outcome = BarcodeOutcome.invalid;
      return notifyListeners();
    }
    final pick = current;
    if (pick == null) {
      if (!open) _open = true;
      search();
      return notifyListeners();
    }
    again ? unawaited(addAgain(pick)) : choose(pick);
  }

  // ── The amount ─────────────────────────────────────────────────────────────

  FoodItem? _food;
  Recipe? _recipe;

  /// What the amount is being chosen of.
  FoodItem? get food => _food;
  Recipe? get recipe => _recipe;

  void choose(FinderPick pick) {
    switch (pick) {
      case ActionPick():
        return pick.run();
      case FoodPick():
        if (onPick != null) return onPick!(pick.item);
        _cursor = pick.id;
        _food = pick.item;
        _recipe = null;
      case RecipePick():
        _cursor = pick.id;
        _food = null;
        _recipe = pick.recipe;
    }
    _open = true;
    notifyListeners();
  }

  /// The food behind the amount changed: it was edited, or its facts came in.
  void replaceFood(FoodItem item) {
    _food = item;
    notifyListeners();
  }

  void _leaveAmount() {
    _food = null;
    _recipe = null;
  }

  /// Logs a row the way it was logged last time.
  Future<void> addAgain(FinderPick pick) async {
    if (picking || pick is ActionPick) return choose(pick);
    if (pick is RecipePick) {
      return addRecipe(pick.recipe, servingsOf(pick.recipe));
    }
    final item = (pick as FoodPick).item;
    final amount = _store.amountFor(item);
    // In an untouched list the highlight stays for the next one.
    _nextFood(keepRow: query.isEmpty);
    await _log(item, amount);
    await _store.lookUpFacts(item, source);
  }

  /// Logs [amount] of the food whose amount is on screen, and is ready for
  /// the next one.
  Future<void> add(FoodItem item, FoodAmount amount) async {
    _nextFood();
    await _log(item, amount);
  }

  Future<void> _log(FoodItem item, FoodAmount amount) => _store.logFood(
    item,
    amount.gramsFor(item.servingSizeGrams),
    meal,
    at: logTimeFor(_day, meal),
    unit: amount.unit,
    // More foods are likely to follow; nothing should come up in between.
    promptReview: false,
  );

  /// The servings of last time, or one.
  double servingsOf(Recipe recipe) {
    final last = _store.amountFor(recipe.toFoodItem());
    return last.unit == ServingUnit.serving ? last.quantity : 1;
  }

  Future<void> addRecipe(Recipe recipe, double servings) async {
    if (recipe.totalGrams <= 0) return choose(RecipePick(recipe));
    _nextFood();
    await _store.logRecipe(
      recipe,
      servings,
      meal,
      at: logTimeFor(_day, meal),
      promptReview: false,
    );
  }

  void _nextFood({bool keepRow = false}) {
    // The meal stays: breakfast is rarely one thing.
    _pick(meal);
    _leaveAmount();
    input.clear();
    if (!keepRow) _cursor = null;
    field.requestFocus();
    notifyListeners();
  }
}
