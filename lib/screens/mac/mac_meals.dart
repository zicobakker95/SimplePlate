import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/food_entry.dart';
import '../../models/food_item.dart';
import '../../services/food_store.dart';
import '../../ui/kit.dart';
import '../../utils/serving_format.dart';
import '../../widgets/edit_entry_sheet.dart';
import '../../widgets/meal_section.dart' show MacroDots;
import 'food_finder.dart';
import 'mac_pane.dart';

/// From this width a meal has columns for protein, carbs and fat; in a
/// narrower one they stand under the name of the food.
const _columnsFrom = 460.0;

const _macroColumn = 44.0;
const _kcalColumn = 74.0;
const _buttonColumn = 40.0;

/// One meal of the day on the Mac: what it adds up to, what was eaten and,
/// while it is empty, what is usually eaten with one click.
class MacMealCard extends StatelessWidget {
  const MacMealCard({
    super.key,
    required this.meal,
    required this.entries,
    required this.finder,
    required this.isToday,
    this.fresh = const {},
    this.yesterday = const [],
    required this.onCopy,
    required this.onLogAgain,
  });

  final MealType meal;
  final List<FoodEntry> entries;
  final FoodFinder finder;
  final bool isToday;

  /// Ids logged while the window was open; they animate in.
  final Set<String> fresh;

  /// What this meal was yesterday, once its time has come.
  final List<FoodEntry> yesterday;
  final ValueChanged<List<FoodEntry>> onCopy;
  final void Function(FoodItem item, MealType meal) onLogAgain;

  Color _tint(PlatePalette p) => switch (meal) {
    MealType.breakfast => p.honeySoft,
    MealType.lunch => p.freshSoft,
    MealType.dinner => p.protein.withValues(alpha: 0.16),
    MealType.snack => p.dangerSoft,
  };

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final l10n = context.l10n;
    double sum(double Function(FoodEntry e) of) =>
        entries.fold(0, (s, e) => s + of(e));
    final kcal = sum((e) => e.calories);

    return LayoutBuilder(
      builder: (context, box) {
        final columns = box.maxWidth >= _columnsFrom;
        return ListenableBuilder(
          listenable: finder,
          builder: (context, child) {
            // Which meal the food list next to the day adds to.
            final target = finder.open && finder.meal == meal;
            return AnimatedContainer(
              duration: Pt.base,
              curve: Pt.ease,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Pt.rMd),
                boxShadow: Pt.shadow(p, 0.6),
              ),
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Pt.rMd),
                border: Border.all(
                  color: p.primary.withValues(alpha: target ? 0.55 : 0),
                  width: 1.5,
                ),
              ),
              child: child,
            );
          },
          child: PtCard(
            padding: EdgeInsets.zero,
            shadow: false,
            clip: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 7, 0, 7),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _tint(p),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          meal.emoji,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: OneLine(
                            meal.localizedLabel(l10n),
                            style: PtText.headline(color: p.text),
                          ),
                        ),
                      ),
                      if (entries.isNotEmpty) ...[
                        if (columns) ...[
                          _Total('P', sum((e) => e.protein), p.proteinInk),
                          _Total('C', sum((e) => e.carbs), p.carbsInk),
                          _Total('F', sum((e) => e.fat), p.fatInk),
                        ],
                        _Kcal(
                          child: AnimatedCount(
                            value: kcal,
                            format: (v) => '${v.round()} kcal',
                            style: PtText.number(14, color: p.primary),
                          ),
                        ),
                      ],
                      SizedBox(
                        width: _buttonColumn,
                        child: Center(
                          child: PtIconButton(
                            icon: Icons.add_rounded,
                            tooltip: l10n.addToMeal(meal.localizedLabel(l10n)),
                            background: p.primarySoft,
                            color: p.primary,
                            size: 36,
                            iconSize: 20,
                            onPressed: () => finder.start(meal: meal),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (entries.isEmpty)
                  _Shortcuts(
                    meal: meal,
                    yesterday: yesterday,
                    onCopy: onCopy,
                    onLogAgain: onLogAgain,
                  )
                else ...[
                  const PtDivider(indent: 0),
                  const SizedBox(height: 3),
                  for (final entry in entries)
                    PopIn(
                      key: ValueKey('pop-${entry.id}'),
                      enabled: fresh.contains(entry.id),
                      child: MacEntryRow(
                        entry: entry,
                        columns: columns,
                        fresh: fresh.contains(entry.id),
                        onCopyToToday: isToday ? null : () => onCopy([entry]),
                      ),
                    ),
                  const SizedBox(height: 3),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The right-aligned calories that all rows of a meal share.
class _Kcal extends StatelessWidget {
  const _Kcal({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: _kcalColumn),
    alignment: AlignmentDirectional.centerEnd,
    child: child,
  );
}

/// "P 32" above the column of protein, and so on.
class _Total extends StatelessWidget {
  const _Total(this.letter, this.grams, this.ink);
  final String letter;
  final double grams;
  final Color ink;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: _macroColumn,
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$letter ',
            style: PtText.tiny(color: ink, weight: FontWeight.w700),
          ),
          TextSpan(text: '${grams.round()}'),
        ],
      ),
      textAlign: TextAlign.end,
      maxLines: 1,
      style: PtText.number(
        12.5,
        color: context.pal.textMuted,
        weight: FontWeight.w600,
      ),
    ),
  );
}

/// One logged food. A click or Return edits it, Delete removes it, and the
/// right mouse button has the rest.
class MacEntryRow extends StatefulWidget {
  const MacEntryRow({
    super.key,
    required this.entry,
    required this.columns,
    this.fresh = false,
    this.onCopyToToday,
  });

  final FoodEntry entry;
  final bool columns;
  final bool fresh;
  final VoidCallback? onCopyToToday;

  @override
  State<MacEntryRow> createState() => _MacEntryRowState();
}

class _MacEntryRowState extends State<MacEntryRow> {
  bool _pointed = false;
  bool _focused = false;

  FoodEntry get _entry => widget.entry;

  @override
  void initState() {
    super.initState();
    if (!widget.fresh) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reveal();
    });
  }

  /// Scrolls a new row into view, above the toast that tells about it.
  void _reveal() {
    final scroll = Scrollable.maybeOf(context)?.position;
    final row = context.findRenderObject();
    if (scroll == null || row == null) return;
    final viewport = RenderAbstractViewport.of(row);
    final low = viewport.getOffsetToReveal(row, 1).offset + kMacToastRoom;
    final high = viewport.getOffsetToReveal(row, 0).offset - 8;
    final double to = scroll.pixels
        .clamp(low, math.max<double>(low, high))
        .clamp(scroll.minScrollExtent, scroll.maxScrollExtent);
    if (to == scroll.pixels) return;
    if (context.reduceMotion) return scroll.jumpTo(to);
    scroll.animateTo(to, duration: Pt.base, curve: Pt.ease);
  }

  void _edit() => showEditEntrySheet(context, _entry);

  Future<void> _delete() async {
    final store = context.read<FoodStore>();
    if (await confirmDeleteEntry(context, _entry) != true) return;
    await store.deleteEntry(_entry.id);
  }

  void _menu(Offset at) {
    final l10n = context.l10n;
    final store = context.read<FoodStore>();
    showPtMenu(context, at, [
      PtMenuItem(l10n.edit, icon: Icons.edit_outlined, onSelected: _edit),
      if (widget.onCopyToToday != null)
        PtMenuItem(
          l10n.copyToToday,
          icon: Icons.copy_all_rounded,
          onSelected: widget.onCopyToToday!,
        ),
      null,
      for (final meal in MealType.values)
        if (meal != _entry.meal)
          PtMenuItem(
            l10n.macMoveTo(meal.localizedLabel(l10n)),
            icon: Icons.arrow_forward_rounded,
            onSelected: () => store.updateEntryServing(
              _entry.id,
              _entry.servingGrams,
              meal: meal,
            ),
          ),
      null,
      PtMenuItem(
        l10n.delete,
        icon: Icons.delete_outline_rounded,
        destructive: true,
        onSelected: _delete,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final l10n = context.l10n;
    final amount = gramsWithServings(
      l10n,
      _entry.servingGrams,
      _entry.servingSizeGrams,
    );
    final shown = _pointed || _focused;

    final row = Padding(
      padding: const EdgeInsets.fromLTRB(16, 5, 0, 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _entry.foodName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PtText.body(color: p.text, weight: FontWeight.w500),
                ),
                const SizedBox(height: 1),
                if (widget.columns)
                  Text(
                    [
                      amount,
                      if (_entry.foodBrand.isNotEmpty) _entry.foodBrand,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PtText.tiny(color: p.textMuted),
                  )
                else
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          amount,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PtText.tiny(color: p.textMuted),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 2,
                        child: MacroDots(
                          protein: _entry.protein,
                          carbs: _entry.carbs,
                          fat: _entry.fat,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          if (widget.columns) ...[
            for (final grams in [_entry.protein, _entry.carbs, _entry.fat])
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
          ],
          _Kcal(
            child: Text.rich(
              TextSpan(
                text: '${_entry.calories.round()}',
                children: [
                  TextSpan(
                    text: ' kcal',
                    style: PtText.tiny(color: p.textMuted),
                  ),
                ],
              ),
              maxLines: 1,
              style: PtText.number(14, color: p.text, weight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: _buttonColumn),
        ],
      ),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _pointed = true),
      onExit: (_) => setState(() => _pointed = false),
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.backspace): _delete,
          const SingleActivator(LogicalKeyboardKey.delete): _delete,
        },
        child: Stack(
          children: [
            TweenAnimationBuilder<double>(
              // A just-logged row glows green and fades back to the card.
              tween: Tween(begin: widget.fresh ? 1 : 0, end: 0),
              duration: const Duration(milliseconds: 1600),
              curve: Curves.easeOut,
              builder: (context, glow, child) => ColoredBox(
                color: p.freshSoft.withValues(alpha: glow),
                child: child,
              ),
              child: Pressable(
                onTap: _edit,
                onContextMenu: _menu,
                onHover: (v) => setState(() => _focused = v),
                shape: PressShape.row,
                pressedScale: 0.99,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: row,
                ),
              ),
            ),
            PositionedDirectional(
              top: 0,
              bottom: 0,
              end: 0,
              width: _buttonColumn,
              child: AnimatedOpacity(
                opacity: shown ? 1 : 0,
                alwaysIncludeSemantics: true,
                duration: Pt.fast,
                child: Center(
                  // The keyboard has the Delete key.
                  child: ExcludeFocus(
                    child: PtIconButton(
                      icon: Icons.delete_outline_rounded,
                      tooltip: l10n.delete,
                      background: Colors.transparent,
                      color: p.textMuted,
                      size: 36,
                      iconSize: 20,
                      onPressed: _delete,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An empty meal: the same as yesterday, or what is usually eaten, with one
/// click.
class _Shortcuts extends StatelessWidget {
  const _Shortcuts({
    required this.meal,
    required this.yesterday,
    required this.onCopy,
    required this.onLogAgain,
  });

  final MealType meal;
  final List<FoodEntry> yesterday;
  final ValueChanged<List<FoodEntry>> onCopy;
  final void Function(FoodItem item, MealType meal) onLogAgain;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final l10n = context.l10n;
    final store = context.watch<FoodStore>();
    final usuals = store.usualsFor(meal, limit: 3);
    if (yesterday.isEmpty && usuals.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(56, 0, 16, 12),
        child: Text(
          l10n.mealEmptyHint,
          style: PtText.small(color: p.textMuted),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          if (yesterday.isNotEmpty)
            _Chip(
              icon: Icons.replay_rounded,
              label: l10n.sameAsYesterday,
              kcal: yesterday.fold(0, (s, e) => s + e.calories),
              hint: yesterday.map((e) => e.foodName).join(', '),
              strong: true,
              onTap: () => onCopy(yesterday),
            ),
          for (final item in usuals)
            _Chip(
              icon: Icons.add_rounded,
              label: item.name,
              kcal:
                  item.caloriesPer100 *
                  store.amountFor(item).gramsFor(item.servingSizeGrams) /
                  100,
              hint: '${item.name}\n${amountLabel(l10n, store.amountFor(item))}',
              onTap: () => onLogAgain(item, meal),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.icon,
    required this.label,
    required this.kcal,
    required this.hint,
    required this.onTap,
    this.strong = false,
  });

  final IconData icon;
  final String label;
  final double kcal;
  final String hint;
  final bool strong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Tooltip(
      message: hint,
      child: Pressable(
        onTap: onTap,
        shape: PressShape.pill,
        child: Container(
          height: 30,
          padding: const EdgeInsets.fromLTRB(8, 0, 11, 0),
          decoration: BoxDecoration(
            color: strong ? p.primarySoft : p.sunken,
            borderRadius: BorderRadius.circular(Pt.rPill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: p.primary),
              const SizedBox(width: 5),
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 190),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PtText.small(
                      color: strong ? p.primary : p.text,
                      weight: strong ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${kcal.round()} kcal',
                style: PtText.tiny(color: p.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
