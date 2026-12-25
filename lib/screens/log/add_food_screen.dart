import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/food_entry.dart';
import '../../models/food_item.dart';
import '../../models/recipe.dart';
import '../../models/serving_unit.dart';
import '../../services/ad_config.dart';
import '../../services/ad_service.dart';
import '../../services/basic_foods.dart';
import '../../services/food_search_service.dart';
import '../../services/food_store.dart';
import '../../ui/kit.dart';
import '../../utils/meal_time.dart';
import '../../utils/serving_format.dart';
import '../../widgets/ad_banner.dart';
import '../../widgets/quick_add_sheet.dart';
import '../../widgets/rewarded_unlock.dart';
import 'barcode_screen.dart';
import 'create_custom_food_screen.dart';
import 'create_recipe_screen.dart';
import 'food_detail_screen.dart';

class AddFoodScreen extends StatefulWidget {
  const AddFoodScreen({
    super.key,
    this.defaultMeal = MealType.breakfast,
    this.day,
    this.pickMode = false,
    @visibleForTesting this.searchService,
  });

  /// Test seam; defaults to [FoodSearchService.instance].
  final FoodSearchService? searchService;

  final MealType defaultMeal;

  /// The day to log to; null means today. Can be changed on the screen.
  final DateTime? day;

  /// When true, tapping a food item pops the route with the selected [FoodItem]
  /// instead of navigating to the detail/log screen. Used by recipe builder.
  final bool pickMode;

  @override
  State<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: widget.pickMode ? 2 : 3,
    vsync: this,
  );

  /// Where everything on this screen is logged to, shown above the lists.
  late MealType _meal = widget.defaultMeal;
  late DateTime? _day = widget.day;

  /// Something was logged with one tap, without leaving the screen.
  bool _loggedHere = false;

  /// Typing pauses this long before a live search fires. Local matches
  /// (recents, custom foods) update on every keystroke regardless.
  static const _debounce = Duration(milliseconds: 500);

  final _searchCtrl = TextEditingController();
  Timer? _debounceTimer;
  StreamSubscription<FoodSearchResult>? _sub;

  FoodSearchService get _source =>
      widget.searchService ?? FoodSearchService.instance;

  /// The query the current [_results] / [_error] belong to.
  String _searchedQuery = '';
  List<FoodItem> _results = [];
  bool _fromCache = false;
  bool _offline = false;
  bool _loading = false;
  String? _error;

  /// A scanned barcode is being looked up.
  bool _scanning = false;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _sub?.cancel();
    _tabs.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  String get _query => _searchCtrl.text.trim();

  void _onQueryChanged(String value) {
    _debounceTimer?.cancel();
    final q = value.trim();
    if (q.isEmpty) {
      _sub?.cancel();
      setState(() {
        _searchedQuery = '';
        _results = [];
        _error = null;
        _loading = false;
      });
      return;
    }
    setState(() {}); // local matches + clear button
    if (q.length < 2) return;
    _debounceTimer = Timer(_debounce, () => _search(q));
  }

  Future<void> _search(String query) async {
    final q = query.trim();
    _debounceTimer?.cancel();
    if (q.isEmpty) return;
    if (q == _searchedQuery && !_loading && _error == null) return;

    final locale = Localizations.localeOf(context);
    // Not awaited: cancelling a search waits for its request to finish, up
    // to the whole time budget, and the new query should not wait on the old
    // one. Results for an old query are dropped by the `_searchedQuery`
    // checks below.
    unawaited(_sub?.cancel());
    _sub = null;
    setState(() {
      _searchedQuery = q;
      _loading = true;
      _error = null;
      _fromCache = false;
      _offline = false;
    });
    _sub = _source
        .search(q, locale: locale)
        .listen(
          (result) {
            if (!mounted || _searchedQuery != q) return;
            setState(() {
              _results = result.items;
              _fromCache = result.fromCache;
              _offline = result.offline;
              // A cached answer keeps the spinner: the live one is still coming.
              _loading = result.fromCache && !result.offline;
              _error = null;
            });
          },
          onError: (Object e) {
            if (!mounted || _searchedQuery != q) return;
            setState(() {
              _loading = false;
              _results = [];
              // Whatever went wrong (timeout, offline, bad HTTP status), the
              // user gets one friendly, translated message and a Retry. The
              // raw text stays out of the UI (it was English-only).
              debugPrint('Food search failed: $e');
              _error = context.l10n.foodSearchUnreachable;
            });
          },
          onDone: () {
            if (!mounted || _searchedQuery != q) return;
            if (_loading) setState(() => _loading = false);
          },
        );
  }

  Future<void> _scanBarcode() async {
    final l10n = context.l10n;
    final unlocked = await AdService.instance.isScannerUnlockedToday();
    if (!mounted) return;

    if (!unlocked) {
      final watch = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => PtDialog(
          title: l10n.unlockScannerTitle,
          body: l10n.unlockScannerBody,
          icon: Icons.qr_code_scanner_rounded,
          actions: [
            PtButton(
              label: l10n.cancel,
              tone: PtButtonTone.ghost,
              compact: true,
              onPressed: () => Navigator.pop(ctx, false),
            ),
            PtButton(
              label: l10n.watchAd,
              icon: Icons.play_circle_outline_rounded,
              compact: true,
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      );
      if (watch != true || !mounted) return;

      // Unlocks only on the ad's reward; with no ad it explains and offers
      // a retry or Premium (see unlockWithRewardedAd).
      final unlocked = await unlockWithRewardedAd(
        context,
        key: AdService.scannerUnlockKey,
        days: AdConfig.instance.scannerUnlockDays,
        placement: 'barcode_scanner',
      );
      if (!unlocked || !mounted) return;
    }

    if (!mounted) return;
    final barcode = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const BarcodeScreen()));
    if (barcode == null || !mounted) return;
    // The user's own food for this barcode comes first: they typed it in
    // because the database didn't have it, or not right.
    final own = context.read<FoodStore>().customFoodFor(barcode);
    if (own != null) return _handleItem(own);
    setState(() => _scanning = true);
    try {
      final item = await _source.lookupBarcode(barcode);
      if (!mounted) return;
      if (item == null) {
        _scanMessage(context.l10n.productNotFound, newFood: barcode);
      } else if (item.hasKnownCalories) {
        _handleItem(item);
      } else {
        // The database knows this product but not what is in it. Logging it
        // as 0 kcal would be wrong, so its label goes into a custom food.
        if (!widget.pickMode) {
          _createCustomFood(name: item.name, barcode: barcode);
        }
        _scanMessage(context.l10n.productWithoutCalories);
      }
    } catch (e) {
      // Network failures are expected here (OpenFoodFactsException, timeouts,
      // sockets). Anything else is still shown as the friendly message rather
      // than escaping as an unhandled async error.
      debugPrint('Barcode lookup failed: $e');
      if (mounted) _scanMessage(context.l10n.foodSearchUnreachable);
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  /// What came of a scan, when it wasn't a food to log. A message and not a
  /// line in the search results: those only show once something is typed.
  /// [newFood] is a barcode nobody knows, which can become a food.
  void _scanMessage(String text, {String? newFood}) {
    final offer = newFood != null && !widget.pickMode;
    // The message stays when you go back, and its button has to work then too.
    final navigator = Navigator.of(context);
    showPtToast(
      context,
      text,
      icon: Icons.info_outline_rounded,
      actionLabel: offer ? context.l10n.createCustomFood : null,
      onAction: offer
          ? () => _createCustomFood(on: navigator, barcode: newFood)
          : null,
      duration: const Duration(seconds: 6),
    );
  }

  void _handleItem(FoodItem item) {
    if (widget.pickMode) {
      Navigator.of(context).pop(item);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => FoodDetailScreen(
            item: item,
            defaultMeal: _meal,
            day: _day,
            searchService: widget.searchService,
          ),
        ),
      );
    }
  }

  void _createCustomFood({String? name, String? barcode, NavigatorState? on}) {
    (on ?? Navigator.of(context)).push(
      MaterialPageRoute(
        builder: (_) => CreateCustomFoodScreen(
          defaultMeal: _meal,
          initialName: name,
          barcode: barcode,
          day: _day,
        ),
      ),
    );
  }

  void _addAsCustomFood() => _createCustomFood(name: _query);

  /// Logs [item] the way it was logged last time and stays here, so a usual
  /// breakfast is three taps. Today's toast confirms it and offers Undo.
  Future<void> _logAgain(FoodItem item) async {
    final store = context.read<FoodStore>();
    final source = _source;
    final amount = store.amountFor(item);
    _loggedHere = true;
    await store.logFood(
      item,
      amount.gramsFor(item.servingSizeGrams),
      _meal,
      at: logTimeFor(_day, _meal),
      unit: amount.unit,
      // More taps are likely to follow; nothing should come up in between.
      promptReview: false,
    );
    await store.lookUpFacts(item, source);
  }

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _day ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      helpText: context.l10n.chooseDay,
    );
    if (picked == null || !mounted) return;
    setState(() => _day = isSameDay(picked, DateTime.now()) ? null : picked);
  }

  Future<void> _quickAdd() async {
    final kcal = await showQuickAddSheet(
      context,
      defaultMeal: _meal,
      initialName: _query,
      day: _day,
    );
    if (kcal == null || !mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FoodStore>();
    final l10n = context.l10n;
    final p = context.pal;
    // Room for two lines, also with large text.
    final tabHeight = math.max(
      46.0,
      MediaQuery.textScalerOf(context).scale(13) * 1.35 * 2 + 10,
    );
    Tab tab(String label) => Tab(
      height: tabHeight,
      child: WholeWords(label, textAlign: TextAlign.center, maxLines: 2),
    );
    final tabs = widget.pickMode
        ? [tab(l10n.tabSearch), tab(l10n.tabMyFoods)]
        : [tab(l10n.tabSearch), tab(l10n.tabRecentFav), tab(l10n.tabRecipes)];

    final scaffold = Scaffold(
      // Reading screen: search results, not a logging decision. The bottom
      // bar keeps the list above it.
      bottomNavigationBar: AdBanner.bar(),
      appBar: AppBar(
        title: Text(
          widget.pickMode ? l10n.pickIngredientTitle : l10n.addFoodTitle,
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(tabHeight + 10),
          child: Padding(
            // Not capped(): the app bar keeps the sides safe itself.
            padding: EdgeInsets.fromLTRB(
              16 + contentInset(context),
              0,
              16 + contentInset(context),
              8,
            ),
            child: Container(
              height: tabHeight,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: p.sunken,
                borderRadius: BorderRadius.circular(Pt.rPill),
              ),
              child: TabBar(
                controller: _tabs,
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicatorPadding: const EdgeInsets.symmetric(vertical: 4),
                labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                indicator: BoxDecoration(
                  color: p.isDark ? p.surfaceAlt : p.surface,
                  borderRadius: BorderRadius.circular(Pt.rPill),
                  boxShadow: Pt.shadow(p, 0.4),
                ),
                labelColor: p.text,
                unselectedLabelColor: p.textMuted,
                labelStyle: PtText.small(weight: FontWeight.w700),
                unselectedLabelStyle: PtText.small(weight: FontWeight.w500),
                splashFactory: NoSplash.splashFactory,
                overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                tabs: tabs,
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (!widget.pickMode)
            _LogTargetBar(
              day: _day,
              meal: _meal,
              onPickDay: _pickDay,
              onMeal: (m) => setState(() => _meal = m),
            ),
          Expanded(child: _tabViews(store, l10n)),
        ],
      ),
    );

    if (widget.pickMode) return scaffold;
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        // The food screen closes this one with true and shows its own.
        if (!didPop || !_loggedHere || result == true) return;
        AdService.instance.showPostLogInterstitial(onComplete: () {});
      },
      child: scaffold,
    );
  }

  Widget _tabViews(FoodStore store, AppLocalizations l10n) {
    final p = context.pal;
    return TabBarView(
      controller: _tabs,
      children: [
        // ── Search tab ──────────────────────────────────────────────────
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8).capped(context),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      textInputAction: TextInputAction.search,
                      onSubmitted: _search,
                      decoration: InputDecoration(
                        hintText: l10n.searchHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded),
                                tooltip: MaterialLocalizations.of(
                                  context,
                                ).deleteButtonTooltip,
                                onPressed: () {
                                  _searchCtrl.clear();
                                  _onQueryChanged('');
                                },
                              )
                            : null,
                      ),
                      onChanged: _onQueryChanged,
                    ),
                  ),
                  // Scanning is available everywhere, including when picking
                  // a recipe ingredient (pickMode) — a scanned item is
                  // returned to the recipe builder just like a searched one.
                  PtIconButton(
                    icon: Icons.qr_code_scanner_rounded,
                    tooltip: l10n.scanTooltip,
                    background: p.primarySoft,
                    color: p.primary,
                    onPressed: _scanBarcode,
                  ),
                ],
              ),
            ),
            if (_scanning) const LinearProgressIndicator(minHeight: 3),
            Expanded(child: _searchBody(store, l10n)),
          ],
        ),

        // ── Recent & Favourites / My Foods tab ──────────────────────────
        ListView(
          padding: const EdgeInsets.only(bottom: 24).capped(context),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: PtButton(
                label: l10n.createCustomFood,
                icon: Icons.add_circle_outline_rounded,
                tone: PtButtonTone.soft,
                expand: true,
                onPressed: _createCustomFood,
              ),
            ),
            if (store.customFoods.isNotEmpty)
              _FoodGroup(
                title: l10n.tabMyFoods,
                items: store.customFoods,
                onTap: _handleItem,
              ),
            // Favourites & recents are shown in both modes — when building
            // a recipe you can pull ingredients straight from saved foods.
            if (store.favourites.isNotEmpty)
              _FoodGroup(
                title: l10n.sectionFavourites,
                items: store.favourites,
                onTap: _handleItem,
              ),
            if (store.recents.isNotEmpty)
              _FoodGroup(
                title: l10n.sectionRecent,
                items: store.recents,
                onTap: _handleItem,
              ),
            if (store.customFoods.isEmpty &&
                store.favourites.isEmpty &&
                store.recents.isEmpty)
              PtEmptyState(mood: SproutMood.sleepy, title: l10n.noFoodsYet),
          ],
        ),

        // ── Recipes tab (normal mode only) ──────────────────────────────
        if (!widget.pickMode) _RecipesTab(defaultMeal: _meal, day: _day),
      ],
    );
  }

  /// The basic foods for [query] that aren't in [except] already: one that was
  /// logged before is among the user's own foods.
  List<FoodItem> _basicFoods(
    String query, {
    required List<FoodItem> except,
    required int limit,
  }) {
    final known = {for (final item in except) item.id};
    final language = Localizations.localeOf(context).languageCode;
    return BasicFoods.search(
      query,
      language,
      limit: limit + known.length,
    ).where((item) => !known.contains(item.id)).take(limit).toList();
  }

  /// Everything under the search field.
  ///
  /// Before typing: what is usually eaten at this meal, then the foods logged
  /// most recently, because the next meal is usually a repeat; each logs with
  /// one tap. While typing: the user's own matching foods, the basic foods that
  /// come with the app, then the live list — with a cached list standing in while a slow mirror answers,
  /// a retry when nothing answers, and two ways to log a food that was never
  /// going to be found. There is no state that renders as an empty list.
  Widget _searchBody(FoodStore store, AppLocalizations l10n) {
    final q = _query;
    final p = context.pal;

    if (q.isEmpty) {
      final usuals = widget.pickMode
          ? const <FoodItem>[]
          : store.usualsFor(_meal);
      final recents = widget.pickMode
          ? store.recents
          : store.recentsExcept(usuals);
      final quickAdd = widget.pickMode
          ? null
          : PtButton(
              label: l10n.quickAddCalories,
              icon: Icons.bolt_rounded,
              tone: PtButtonTone.soft,
              expand: true,
              onPressed: _quickAdd,
            );
      if (usuals.isEmpty && recents.isEmpty) {
        return SingleChildScrollView(
          padding: EdgeInsets.zero.capped(context),
          child: PtEmptyState(
            mood: SproutMood.hungry,
            title: l10n.searchStartTitle,
            body: l10n.searchEmptyPrompt,
            action: quickAdd,
          ),
        );
      }
      final onAdd = widget.pickMode ? null : _logAgain;
      return ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: 24).capped(context),
        children: [
          if (quickAdd != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: quickAdd,
            ),
          if (usuals.isNotEmpty)
            _FoodGroup(
              title: '${_meal.localizedLabel(l10n)} · ${l10n.sectionYourFoods}',
              items: usuals,
              onTap: _handleItem,
              onAdd: onAdd,
              meal: _meal,
            ),
          if (recents.isNotEmpty)
            _FoodGroup(
              title: l10n.sectionRecent,
              items: recents,
              onTap: _handleItem,
              onAdd: onAdd,
              meal: _meal,
            ),
        ],
      );
    }

    final local = store.localMatches(q);
    final showingSearched = _searchedQuery == q;
    final nothingOnline =
        showingSearched && !_loading && _results.isEmpty && _error == null;
    // More of them when there is nothing else to choose from.
    final alone = nothingOnline || (showingSearched && _error != null);
    final basics = _basicFoods(q, except: local, limit: alone ? 20 : 5);
    final children = <Widget>[
      if (local.isNotEmpty)
        _FoodGroup(
          title: l10n.sectionYourFoods,
          items: local,
          onTap: _handleItem,
        ),
      if (basics.isNotEmpty)
        _FoodGroup(
          title: l10n.sectionBasicFoods,
          subtitle: l10n.basicFoodsHint,
          items: basics,
          onTap: _handleItem,
        ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: PtSectionHeader(
          l10n.sectionOpenFoodFacts,
          trailing: showingSearched && _fromCache
              ? PtTag(
                  label: _offline
                      ? l10n.searchOfflineCached
                      : l10n.searchCachedLabel,
                  color: p.textMuted,
                  icon: Icons.offline_bolt_outlined,
                )
              : null,
        ),
      ),
    ];

    if (!showingSearched) {
      // Debounce window, or a one-character query: nothing has been asked.
      children.add(
        Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.searchTypeMore,
            textAlign: TextAlign.center,
            style: PtText.small(color: p.textMuted),
          ),
        ),
      );
    } else if (_error != null) {
      children.add(
        PtEmptyState(
          mood: SproutMood.thinking,
          title: _error!,
          action: PtButton(
            label: l10n.retry,
            icon: Icons.refresh_rounded,
            tone: PtButtonTone.soft,
            onPressed: () => _search(q),
          ),
        ),
      );
    } else if (nothingOnline && (local.isNotEmpty || basics.isNotEmpty)) {
      children
        ..add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Text(
              l10n.noMatchFor(q),
              textAlign: TextAlign.center,
              style: PtText.small(color: p.textMuted),
            ),
          ),
        )
        ..add(
          _NotThereFooter(
            onCustom: _addAsCustomFood,
            onQuickAdd: widget.pickMode ? null : _quickAdd,
          ),
        );
    } else if (nothingOnline) {
      children.add(
        _NoMatchBlock(
          query: q,
          onCustom: _addAsCustomFood,
          onQuickAdd: widget.pickMode ? null : _quickAdd,
        ),
      );
    } else {
      if (_loading && _results.isEmpty) {
        children.add(const PtSkeletonList());
      }
      if (_loading && _results.isNotEmpty) {
        children.add(
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: LinearProgressIndicator(minHeight: 3),
          ),
        );
      }
      if (_results.isNotEmpty) {
        children.add(_FoodGroup(items: _results, onTap: _handleItem));
      }
      if (!_loading && _results.isNotEmpty) {
        // The last row is always a way out for the food that was not there.
        children.add(
          _NotThereFooter(
            onCustom: _addAsCustomFood,
            onQuickAdd: widget.pickMode ? null : _quickAdd,
          ),
        );
      }
    }

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 24).capped(context),
      children: children,
    );
  }
}

/// Which day and meal the screen logs to: a day chip that opens the calendar
/// and the four meals.
class _LogTargetBar extends StatefulWidget {
  const _LogTargetBar({
    required this.day,
    required this.meal,
    required this.onPickDay,
    required this.onMeal,
  });

  final DateTime? day;
  final MealType meal;
  final VoidCallback onPickDay;
  final ValueChanged<MealType> onMeal;

  @override
  State<_LogTargetBar> createState() => _LogTargetBarState();
}

class _LogTargetBarState extends State<_LogTargetBar> {
  final _mealKeys = {for (final m in MealType.values) m: GlobalKey()};

  @override
  void initState() {
    super.initState();
    // The row can be wider than the phone; the chosen meal must be in view.
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  @override
  void didUpdateWidget(_LogTargetBar old) {
    super.didUpdateWidget(old);
    if (old.meal != widget.meal || old.day != widget.day) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  void _reveal() {
    final chip = _mealKeys[widget.meal]!.currentContext;
    if (!mounted || chip == null) return;
    Scrollable.ensureVisible(
      chip,
      alignment: 0.5,
      duration: context.reduceMotion ? Duration.zero : Pt.base,
      curve: Pt.ease,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final day = widget.day;
    final otherDay = day != null;
    final ink = otherDay ? p.honeyInk : p.text;
    // Only the meals scroll: the day has to stay in view.
    return Padding(
      padding: const EdgeInsets.only(left: 16).capped(context),
      child: Row(
        children: [
          Pressable(
            onTap: widget.onPickDay,
            pressedScale: 0.92,
            semanticLabel:
                '${dayLabelOf(context, day ?? DateTime.now())}, '
                '${l10n.chooseDay}',
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.fromLTRB(12, 9, 8, 9),
              decoration: BoxDecoration(
                // A day that isn't today stands out: easy to forget.
                color: otherDay ? p.honeySoft : p.surface,
                borderRadius: BorderRadius.circular(Pt.rPill),
                border: Border.all(color: otherDay ? p.honey : p.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_rounded, size: 18, color: ink),
                  const SizedBox(width: 6),
                  Text(
                    dayLabelOf(context, day ?? DateTime.now()),
                    style: PtText.small(color: ink, weight: FontWeight.w600),
                  ),
                  Icon(Icons.arrow_drop_down_rounded, size: 20, color: ink),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(0, 8, 16, 6),
              child: Row(
                spacing: 8,
                children: [
                  for (final m in MealType.values)
                    KeyedSubtree(
                      key: _mealKeys[m],
                      child: PtChoiceChip(
                        label: m.localizedLabel(l10n),
                        leading: m.emoji,
                        selected: widget.meal == m,
                        onTap: () => widget.onMeal(m),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A titled card of food rows that fade in one after another.
class _FoodGroup extends StatelessWidget {
  const _FoodGroup({
    this.title,
    this.subtitle,
    required this.items,
    required this.onTap,
    this.onAdd,
    this.meal,
  });

  final String? title, subtitle;
  final List<FoodItem> items;
  final void Function(FoodItem) onTap;

  /// Logs a food again as it was logged last time. The rows then show that
  /// amount and a plus button that adds it to [meal].
  final void Function(FoodItem)? onAdd;
  final MealType? meal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) PtSectionHeader(title!, subtitle: subtitle),
          if (title == null) const SizedBox(height: 4),
          PtCard(
            padding: EdgeInsets.zero,
            clip: true,
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const PtDivider(indent: 70),
                  FadeSlideIn(
                    key: ValueKey(items[i].id),
                    index: i,
                    offset: 10,
                    child: onAdd == null
                        ? _FoodTile(item: items[i], onTap: onTap)
                        : _LogAgainTile(
                            item: items[i],
                            meal: meal!,
                            onTap: onTap,
                            onAdd: onAdd!,
                          ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The search came back empty. Two ways forward, both of which end with the
/// food in the log.
class _NoMatchBlock extends StatelessWidget {
  const _NoMatchBlock({
    required this.query,
    required this.onCustom,
    this.onQuickAdd,
  });
  final String query;
  final VoidCallback onCustom;
  final VoidCallback? onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PtEmptyState(
      mood: SproutMood.hungry,
      title: l10n.noMatchFor(query),
      body: l10n.noMatchHint,
      action: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PtButton(
            label: l10n.addAsCustomFood,
            icon: Icons.add_circle_outline_rounded,
            expand: true,
            onPressed: onCustom,
          ),
          if (onQuickAdd != null) ...[
            const SizedBox(height: 8),
            PtButton(
              label: l10n.quickAddCalories,
              icon: Icons.bolt_rounded,
              tone: PtButtonTone.soft,
              expand: true,
              onPressed: onQuickAdd,
            ),
          ],
        ],
      ),
    );
  }
}

/// Below a non-empty result list: the same two actions, quieter.
class _NotThereFooter extends StatelessWidget {
  const _NotThereFooter({required this.onCustom, this.onQuickAdd});
  final VoidCallback onCustom;
  final VoidCallback? onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          PtButton(
            label: l10n.addAsCustomFood,
            icon: Icons.add_circle_outline_rounded,
            tone: PtButtonTone.ghost,
            compact: true,
            onPressed: onCustom,
          ),
          if (onQuickAdd != null)
            PtButton(
              label: l10n.quickAddCalories,
              icon: Icons.bolt_rounded,
              tone: PtButtonTone.ghost,
              compact: true,
              onPressed: onQuickAdd,
            ),
        ],
      ),
    );
  }
}

// ── Recipes tab ─────────────────────────────────────────────────────────────

class _RecipesTab extends StatelessWidget {
  const _RecipesTab({required this.defaultMeal, this.day});
  final MealType defaultMeal;
  final DateTime? day;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FoodStore>();
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24).capped(context),
      children: [
        PtButton(
          label: l10n.createNewRecipe,
          icon: Icons.restaurant_menu_rounded,
          tone: PtButtonTone.soft,
          expand: true,
          onPressed: () =>
              Navigator.of(context).push(CreateRecipeScreen.route()),
        ),
        const SizedBox(height: 12),
        if (store.recipes.isEmpty)
          PtEmptyState(mood: SproutMood.sleepy, title: l10n.noRecipesYet),
        for (var i = 0; i < store.recipes.length; i++)
          FadeSlideIn(
            key: ValueKey(store.recipes[i].id),
            index: i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _RecipeTile(
                recipe: store.recipes[i],
                defaultMeal: defaultMeal,
                day: day,
              ),
            ),
          ),
      ],
    );
  }
}

class _RecipeTile extends StatelessWidget {
  const _RecipeTile({
    required this.recipe,
    required this.defaultMeal,
    this.day,
  });
  final Recipe recipe;
  final MealType defaultMeal;
  final DateTime? day;

  @override
  Widget build(BuildContext context) {
    final store = context.read<FoodStore>();
    final l10n = context.l10n;
    final p = context.pal;
    return PtCard(
      padding: EdgeInsets.zero,
      child: PtTile(
        onTap: () => _logDialog(context, store),
        leading: Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: p.honeySoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text('🍲', style: TextStyle(fontSize: 22)),
        ),
        title: recipe.name,
        titleStyle: PtText.tile(
          color: p.text,
        ).copyWith(fontWeight: FontWeight.w600),
        subtitle: l10n.recipePerServing(
          recipe.caloriesPerServing.round(),
          recipe.servings,
        ),
        trailing: PopupMenuButton<String>(
          icon: Icon(Icons.more_vert_rounded, color: p.textMuted),
          tooltip: MaterialLocalizations.of(context).showMenuTooltip,
          onSelected: (v) {
            if (v == 'edit') {
              Navigator.of(
                context,
              ).push(CreateRecipeScreen.route(existing: recipe));
            } else if (v == 'delete') {
              store.deleteRecipe(recipe.id);
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
            PopupMenuItem(
              value: 'delete',
              child: Text(l10n.delete, style: TextStyle(color: p.dangerInk)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logDialog(BuildContext context, FoodStore store) async {
    final l10n = context.l10n;
    // Half a serving or one and a half are as common as whole ones.
    final last = store.amountFor(recipe.toFoodItem());
    final servCtrl = TextEditingController(
      text: last.unit == ServingUnit.serving ? last.text : '1',
    );
    double? servings() => FoodAmount.tryParse(
      servCtrl.text,
      ServingUnit.serving,
      recipe.gramsPerServing,
    )?.quantity;
    MealType meal = defaultMeal;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => PtDialog(
          title: recipe.name,
          body: recipe.totalGrams > 0
              ? l10n.recipeKcalPerServing(recipe.caloriesPerServing.round())
              : l10n.recipeWithoutWeight,
          icon: Icons.restaurant_menu_rounded,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: servCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.servingsToLog,
                  errorText: servings() == null && servCtrl.text.isNotEmpty
                      ? l10n.enterValidNumber
                      : null,
                ),
                onChanged: (_) => setS(() {}),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in MealType.values)
                    PtChoiceChip(
                      label: m.localizedLabel(l10n),
                      leading: m.emoji,
                      selected: meal == m,
                      onTap: () => setS(() => meal = m),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            PtButton(
              label: l10n.cancel,
              tone: PtButtonTone.ghost,
              compact: true,
              onPressed: () => Navigator.pop(ctx),
            ),
            PtButton(
              label: l10n.logAction,
              icon: Icons.check_rounded,
              compact: true,
              haptic: true,
              onPressed: servings() == null || recipe.totalGrams <= 0
                  ? null
                  : () async {
                      final s = servings()!;
                      Navigator.pop(ctx);
                      await store.logRecipe(
                        recipe,
                        s,
                        meal,
                        at: logTimeFor(day, meal),
                      );
                      if (context.mounted) Navigator.of(context).pop();
                    },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Food tile ────────────────────────────────────────────────────────────────

/// A food that was logged before: the amount of last time and what that comes
/// to, with a plus to log exactly that again. Tapping the row opens it to
/// change the amount first.
class _LogAgainTile extends StatelessWidget {
  const _LogAgainTile({
    required this.item,
    required this.meal,
    required this.onTap,
    required this.onAdd,
  });

  final FoodItem item;
  final MealType meal;
  final void Function(FoodItem) onTap;
  final void Function(FoodItem) onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final amount = context.watch<FoodStore>().amountFor(item);
    final kcal =
        item.caloriesPer100 * amount.gramsFor(item.servingSizeGrams) / 100;
    // A quick add is just its calories; "100 g" would mean nothing there.
    final subtitle = item.id.startsWith('quick-')
        ? '${kcal.round()} kcal'
        : '${amountLabel(l10n, amount)}  ·  ${kcal.round()} kcal';
    return PtTile(
      onTap: () => onTap(item),
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      leading: MacroSplitRing(
        protein: item.proteinPer100,
        carbs: item.carbsPer100,
        fat: item.fatPer100,
        size: 42,
      ),
      title: item.name,
      titleMaxLines: 1,
      subtitle: subtitle,
      subtitleMaxLines: 1,
      trailing: PtIconButton(
        icon: Icons.add_rounded,
        tooltip: l10n.addToMeal(meal.localizedLabel(l10n)),
        background: p.primarySoft,
        color: p.primary,
        size: 36,
        onPressed: () => onAdd(item),
      ),
    );
  }
}

class _FoodTile extends StatelessWidget {
  const _FoodTile({required this.item, required this.onTap});
  final FoodItem item;
  final void Function(FoodItem) onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return PtTile(
      onTap: () => onTap(item),
      padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
      leading: MacroSplitRing(
        protein: item.proteinPer100,
        carbs: item.carbsPer100,
        fat: item.fatPer100,
        size: 42,
      ),
      title: item.name,
      titleMaxLines: 1,
      subtitle: item.brand.isNotEmpty
          ? '${item.brand}  ·  ${item.caloriesPer100.round()} kcal/100g'
          : '${item.caloriesPer100.round()} kcal / 100 g',
      subtitleMaxLines: 1,
      trailing: Consumer<FoodStore>(
        builder: (_, store, _) {
          final fav = store.isFavourite(item.id);
          return Bump(
            trigger: fav,
            child: PtIconButton(
              icon: fav ? Icons.star_rounded : Icons.star_border_rounded,
              tooltip: fav
                  ? context.l10n.removeFavourite
                  : context.l10n.addToFavourites,
              background: Colors.transparent,
              color: fav ? p.honey : p.textFaint,
              size: 40,
              iconSize: 24,
              onPressed: () => store.toggleFavourite(item),
            ),
          );
        },
      ),
    );
  }
}
