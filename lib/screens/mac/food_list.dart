import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/food_item.dart';
import '../../models/recipe.dart';
import '../../services/basic_foods.dart';
import '../../services/food_store.dart';
import '../../ui/kit.dart';
import '../../utils/serving_format.dart';
import 'food_finder.dart';
import 'food_search_panel.dart';

/// Everything under the search field.
///
/// Before typing: what is usually eaten at this meal, then what was logged
/// last, favourites, own foods and recipes. While typing the same steps as on
/// the phone: own foods, the basic foods that come with the app, then Open
/// Food Facts. The arrow keys walk through all of it as one list.
class FoodList extends StatefulWidget {
  const FoodList(this.finder, {super.key});
  final FoodFinder finder;

  @override
  State<FoodList> createState() => _FoodListState();
}

class _FoodListState extends State<FoodList> {
  final _scroll = ScrollController();

  /// What the list is about; another query starts at the top again.
  Object? _about;

  FoodFinder get _finder => widget.finder;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FoodStore>();
    final about = (_finder.query, _finder.barcodeMode, _finder.outcome);
    if (_about != null && _about != about && _scroll.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(0);
      });
    }
    _about = about;

    final rows = _Rows();
    if (_finder.barcodeMode || _finder.lookingUp || _finder.outcome != null) {
      _barcode(rows);
    } else if (_finder.query.isEmpty) {
      _untouched(rows, store);
    } else {
      _search(rows, store);
    }
    _finder.laidOut(rows.picks);
    // The highlight says where Return goes, so it is only there when Return
    // goes there.
    final current = _finder.field.hasFocus ? _finder.current : null;
    return Scrollbar(
      controller: _scroll,
      child: SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.only(bottom: 12),
        // One stop for Tab: the field above, whose arrows walk the rows.
        child: ExcludeFocus(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final build in rows.builders) build(current)],
          ),
        ),
      ),
    );
  }

  // ── Before typing ──────────────────────────────────────────────────────────

  void _untouched(_Rows rows, FoodStore store) {
    final l10n = context.l10n;
    final picking = _finder.picking;
    final usuals = picking ? const <FoodItem>[] : store.usualsFor(_finder.meal);
    final recents = picking ? store.recents : store.recentsExcept(usuals);
    final recipes = picking ? const <Recipe>[] : store.recipes;
    if (usuals.isEmpty &&
        recents.isEmpty &&
        store.favourites.isEmpty &&
        store.customFoods.isEmpty) {
      rows.add(
        PtEmptyState(
          mood: SproutMood.hungry,
          title: l10n.searchStartTitle,
          body: l10n.macSearchEmpty,
        ),
      );
    }
    _foods(
      rows,
      'usual',
      '${_finder.meal.localizedLabel(l10n)} · ${l10n.sectionYourFoods}',
      usuals,
    );
    _foods(rows, 'recent', l10n.sectionRecent, recents, first: 6);
    _foods(
      rows,
      'favourite',
      l10n.sectionFavourites,
      store.favourites,
      first: 4,
    );
    _foods(rows, 'own', l10n.tabMyFoods, store.customFoods, first: 4);
    if (picking) return;
    rows.add(_Head(l10n.tabRecipes));
    _some<Recipe>(rows, 'recipes', recipes, 4, RecipePick.new);
    if (recipes.isEmpty) rows.add(_Note(l10n.macNoRecipes));
    _action(
      rows,
      ActionPick(
        'new recipe',
        label: l10n.createNewRecipe,
        icon: Icons.add_rounded,
        run: () => openRecipe(context, _finder),
      ),
    );
  }

  // ── While typing ───────────────────────────────────────────────────────────

  void _search(_Rows rows, FoodStore store) {
    final l10n = context.l10n;
    final p = context.pal;
    final q = _finder.query;
    final results = _finder.results;
    final local = store.localMatches(q);
    final known = {for (final item in local) item.id};
    final wanted = q.toLowerCase();
    final recipes = _finder.picking
        ? const <Recipe>[]
        : [
            for (final r in store.recipes)
              if (r.name.toLowerCase().contains(wanted) &&
                  !known.contains(r.toFoodItem().id))
                r,
          ];
    final nothingOnline =
        _finder.searched &&
        !_finder.loading &&
        !_finder.unreachable &&
        results.isEmpty;
    // More of them when there is nothing else to choose from.
    final limit = nothingOnline || _finder.unreachable ? 20 : 5;
    final basics = BasicFoods.search(
      q,
      Localizations.localeOf(context).languageCode,
      limit: limit + known.length,
    ).where((item) => !known.contains(item.id)).take(limit).toList();

    _foods(rows, 'own', l10n.sectionYourFoods, local);
    if (recipes.isNotEmpty) {
      rows.add(_Head(l10n.tabRecipes));
      _some<Recipe>(rows, 'recipes', recipes, 4, RecipePick.new);
    }
    _foods(
      rows,
      'basic',
      l10n.sectionBasicFoods,
      basics,
      subtitle: l10n.basicFoodsHint,
    );

    rows.add(
      _Head(
        l10n.sectionOpenFoodFacts,
        trailing: _finder.searched && _finder.fromCache
            ? PtTag(
                label: _finder.offline
                    ? l10n.searchOfflineCached
                    : l10n.searchCachedLabel,
                color: p.textMuted,
                icon: Icons.offline_bolt_outlined,
              )
            : null,
      ),
    );
    if (_finder.unreachable) {
      rows.add(_Note(l10n.foodSearchUnreachable));
      _action(
        rows,
        ActionPick(
          'retry',
          label: l10n.retry,
          icon: Icons.refresh_rounded,
          run: _finder.search,
        ),
      );
    } else if (!_finder.searched) {
      rows.add(_Note(l10n.searchTypeMore));
    } else if (_finder.loading) {
      rows.add(
        results.isEmpty
            ? const PtSkeletonList(rows: 4)
            : const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: LinearProgressIndicator(minHeight: 2),
              ),
      );
    } else if (nothingOnline) {
      rows.add(_Note(l10n.noMatchFor(q)));
      if (local.isEmpty && recipes.isEmpty && basics.isEmpty) {
        rows.add(_Note(l10n.noMatchHint, tight: true));
      }
    }
    _some<FoodItem>(
      rows,
      'online',
      results,
      results.length,
      (item) => FoodPick(item, section: 'online'),
    );
    // The last row is always a way out for the food that was not there.
    if (_finder.searched && !_finder.loading) {
      _action(
        rows,
        ActionPick(
          'create',
          label: l10n.addAsCustomFood,
          icon: Icons.add_circle_outline_rounded,
          run: () => createFood(context, _finder),
        ),
      );
    }
  }

  // ── Barcodes ───────────────────────────────────────────────────────────────

  void _barcode(_Rows rows) {
    final l10n = context.l10n;
    final p = context.pal;
    if (_finder.lookingUp) {
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Column(
            children: [
              const SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(height: 16),
              Text(_finder.code, style: PtText.number(15, color: p.textMuted)),
            ],
          ),
        ),
      );
      return;
    }
    final outcome = _finder.outcome;
    rows.add(
      PtEmptyState(
        mood: SproutMood.thinking,
        title: switch (outcome) {
          null => l10n.macBarcodeTitle,
          BarcodeOutcome.withoutCalories when _finder.codeName.isNotEmpty =>
            _finder.codeName,
          _ =>
            _finder.code.isEmpty || outcome == BarcodeOutcome.invalid
                ? l10n.macBarcodeTitle
                : _finder.code,
        },
        body: switch (outcome) {
          null => l10n.macBarcodeBody,
          BarcodeOutcome.invalid => l10n.macBarcodeInvalid,
          BarcodeOutcome.unknown => l10n.productNotFound,
          BarcodeOutcome.withoutCalories => l10n.productWithoutCalories,
          BarcodeOutcome.unreachable => l10n.foodSearchUnreachable,
        },
      ),
    );
    if (outcome == BarcodeOutcome.unknown ||
        outcome == BarcodeOutcome.withoutCalories) {
      _action(
        rows,
        ActionPick(
          'create',
          label: l10n.createCustomFood,
          icon: Icons.add_circle_outline_rounded,
          run: () => createFood(context, _finder, barcode: _finder.code),
        ),
      );
    } else if (outcome == BarcodeOutcome.unreachable) {
      _action(
        rows,
        ActionPick(
          'retry',
          label: l10n.retry,
          icon: Icons.refresh_rounded,
          run: () => _finder.lookUp(_finder.code),
        ),
      );
    }
  }

  // ── Rows ───────────────────────────────────────────────────────────────────

  void _foods(
    _Rows rows,
    String section,
    String title,
    List<FoodItem> items, {
    String? subtitle,
    int? first,
  }) {
    if (items.isEmpty) return;
    rows.add(_Head(title, subtitle: subtitle));
    _some<FoodItem>(
      rows,
      section,
      items,
      first ?? items.length,
      (item) => FoodPick(item, section: section),
    );
  }

  /// The [first] of [items], and a row that shows the rest.
  void _some<T>(
    _Rows rows,
    String section,
    List<T> items,
    int first,
    FinderPick Function(T) pickFor,
  ) {
    // Never "show all" for the sake of a single row.
    final all = _finder.isExpanded(section) || items.length <= first + 1;
    for (final item in all ? items : items.take(first)) {
      final pick = pickFor(item);
      rows.pick(
        pick,
        (current) => _FoodRow(
          key: ValueKey(pick.id),
          finder: _finder,
          pick: pick,
          highlighted: current?.id == pick.id,
        ),
      );
    }
    if (all) return;
    _action(
      rows,
      ActionPick(
        'all $section',
        label: context.l10n.macShowAll(items.length),
        icon: Icons.expand_more_rounded,
        run: () => _finder.expand(section, next: pickFor(items[first]).id),
      ),
    );
  }

  void _action(_Rows rows, ActionPick pick) {
    rows.pick(
      pick,
      (current) => _ActionRow(
        key: ValueKey(pick.id),
        finder: _finder,
        pick: pick,
        highlighted: current?.id == pick.id,
      ),
    );
  }
}

/// The list while it is put together: which rows there are has to be known
/// before one of them can be the highlighted one.
class _Rows {
  final picks = <FinderPick>[];
  final builders = <Widget Function(FinderPick? current)>[];

  void add(Widget child) => builders.add((_) => child);

  void pick(FinderPick pick, Widget Function(FinderPick? current) build) {
    picks.add(pick);
    builders.add(build);
  }
}

class _Head extends StatelessWidget {
  const _Head(this.title, {this.subtitle, this.trailing});
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text.rich(
                TextSpan(
                  text: title,
                  children: [
                    if (subtitle != null)
                      TextSpan(
                        text: '   $subtitle',
                        style: PtText.tiny(color: p.textMuted),
                      ),
                  ],
                ),
                style: PtText.small(
                  color: p.textMuted,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text, {this.tight = false});
  final String text;
  final bool tight;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(16, tight ? 0 : 6, 16, 8),
    child: Text(text, style: PtText.small(color: context.pal.textMuted)),
  );
}

/// The look of a row the arrow keys can be on, scrolled into view when they
/// get there.
class _PickRow extends StatefulWidget {
  const _PickRow({
    required this.finder,
    required this.pick,
    required this.highlighted,
    required this.child,
    this.onContextMenu,
  });

  final FoodFinder finder;
  final FinderPick pick;
  final bool highlighted;
  final Widget child;
  final ValueChanged<Offset>? onContextMenu;

  @override
  State<_PickRow> createState() => _PickRowState();
}

class _PickRowState extends State<_PickRow> {
  @override
  void initState() {
    super.initState();
    if (widget.highlighted) _reveal();
  }

  @override
  void didUpdateWidget(_PickRow old) {
    super.didUpdateWidget(old);
    if (widget.highlighted && !old.highlighted) _reveal();
  }

  void _reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    // The first row takes its heading along.
    if (widget.finder.atTop) return Scrollable.of(context).position.jumpTo(0);
    for (final policy in [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(context, alignmentPolicy: policy);
    }
  });

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
      selected: widget.highlighted,
      child: Pressable(
        onTap: () => widget.finder.choose(widget.pick),
        onContextMenu: widget.onContextMenu,
        shape: PressShape.row,
        pressedScale: 0.985,
        canFocus: false,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          padding: const EdgeInsets.fromLTRB(10, 5, 6, 5),
          constraints: const BoxConstraints(minHeight: 42),
          decoration: BoxDecoration(
            color: widget.highlighted ? p.primarySoft : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// A food or a recipe with the amount "+" would add.
class _FoodRow extends StatelessWidget {
  const _FoodRow({
    super.key,
    required this.finder,
    required this.pick,
    required this.highlighted,
  });

  final FoodFinder finder;
  final FinderPick pick;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final l10n = context.l10n;
    final store = context.read<FoodStore>();
    final pick = this.pick;
    final recipe = pick is RecipePick ? pick.recipe : null;
    final item = pick is FoodPick ? pick.item : recipe!.toFoodItem();
    final favourite = store.isFavourite(item.id);

    final String subtitle;
    final double kcal;
    if (finder.picking) {
      subtitle = ['100 g', if (item.brand.isNotEmpty) item.brand].join(' · ');
      kcal = item.caloriesPer100;
    } else if (recipe != null) {
      final servings = finder.servingsOf(recipe);
      subtitle = servings == 1
          ? l10n.servingOne
          : l10n.servingMany(
              withDecimalSign(formatServings(servings), l10n.localeName),
            );
      kcal = recipe.caloriesPerServing * servings;
    } else {
      final amount = store.amountFor(item);
      final grams = amount.gramsFor(item.servingSizeGrams);
      // The amount of quickly added calories means nothing.
      subtitle = [
        if (!item.id.startsWith('quick-')) amountLabel(l10n, amount),
        if (item.brand.isNotEmpty) item.brand,
      ].join(' · ');
      kcal = item.caloriesPer100 * grams / 100;
    }

    return _PickRow(
      finder: finder,
      pick: pick,
      highlighted: highlighted,
      onContextMenu: (at) => _menu(context, at, item, recipe),
      child: Row(
        children: [
          recipe == null
              ? MacroSplitRing(
                  protein: item.proteinPer100,
                  carbs: item.carbsPer100,
                  fat: item.fatPer100,
                  size: 24,
                )
              : const SizedBox(
                  width: 24,
                  child: Text('🍲', style: TextStyle(fontSize: 18)),
                ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PtText.body(
                          color: p.text,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (favourite) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.star_rounded,
                        size: 13,
                        color: p.honey,
                        semanticLabel: l10n.sectionFavourites,
                      ),
                    ],
                  ],
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PtText.tiny(color: p.textMuted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${kcal.round()}',
                style: PtText.number(
                  14,
                  color: p.text,
                  weight: FontWeight.w600,
                ),
              ),
              Text('kcal', style: PtText.tiny(color: p.textMuted)),
            ],
          ),
          if (!finder.picking) ...[
            const SizedBox(width: 8),
            PtIconButton(
              icon: Icons.add_rounded,
              tooltip: l10n.addToMeal(finder.meal.localizedLabel(l10n)),
              background: highlighted ? p.surface : p.primarySoft,
              color: p.primary,
              size: 36,
              iconSize: 20,
              onPressed: () => finder.addAgain(pick),
            ),
          ] else
            const SizedBox(width: 4),
        ],
      ),
    );
  }

  void _menu(BuildContext context, Offset at, FoodItem item, Recipe? recipe) {
    final l10n = context.l10n;
    final store = context.read<FoodStore>();
    showPtMenu(context, at, [
      if (!finder.picking)
        PtMenuItem(
          l10n.macAddAgain,
          icon: Icons.add_rounded,
          onSelected: () => finder.addAgain(pick),
        ),
      if (recipe == null)
        PtMenuItem(
          store.isFavourite(item.id)
              ? l10n.removeFavourite
              : l10n.addToFavourites,
          icon: store.isFavourite(item.id)
              ? Icons.star_rounded
              : Icons.star_border_rounded,
          onSelected: () => store.toggleFavourite(item),
        ),
      if (recipe != null || store.isCustomFood(item.id)) ...[
        null,
        PtMenuItem(
          l10n.edit,
          icon: Icons.edit_outlined,
          onSelected: () => recipe != null
              ? openRecipe(context, finder, recipe)
              : editFood(context, finder, item),
        ),
        PtMenuItem(
          l10n.delete,
          icon: Icons.delete_outline_rounded,
          destructive: true,
          onSelected: () => recipe != null
              ? deleteRecipe(context, finder, recipe)
              : deleteFood(context, finder, item),
        ),
      ],
    ]);
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.finder,
    required this.pick,
    required this.highlighted,
  });

  final FoodFinder finder;
  final ActionPick pick;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return _PickRow(
      finder: finder,
      pick: pick,
      highlighted: highlighted,
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Icon(pick.icon, size: 18, color: p.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              pick.label,
              style: PtText.small(color: p.primary, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
