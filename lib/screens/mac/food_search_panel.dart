import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/food_entry.dart';
import '../../models/food_item.dart';
import '../../models/recipe.dart';
import '../../services/food_search_service.dart';
import '../../services/food_store.dart';
import '../../ui/kit.dart';
import '../../widgets/quick_add_sheet.dart';
import '../log/create_custom_food_screen.dart';
import '../log/create_recipe_screen.dart';
import 'food_amount_view.dart';
import 'food_finder.dart';
import 'food_list.dart';

/// The search field of the Mac. The arrows choose a row in the list below it,
/// Return opens or adds it, Escape goes a step back.
class FoodSearchField extends StatelessWidget {
  const FoodSearchField(this.finder, {super.key, this.canClose = true});

  final FoodFinder finder;

  /// Whether the list can make way for something else.
  final bool canClose;

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    // Arrows, Return and Escape belong to the Japanese or Chinese word that
    // is being composed.
    final composing = finder.input.value.composing;
    if (composing.isValid && !composing.isCollapsed) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        finder.step(1);
      case LogicalKeyboardKey.arrowUp:
        finder.step(-1);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter:
        // A key that is held down adds one food, not ten.
        if (event is KeyDownEvent) {
          finder.submit(again: HardwareKeyboard.instance.isMetaPressed);
        }
      case LogicalKeyboardKey.escape:
        if (finder.back()) return KeyEventResult.handled;
        if (finder.picking) return KeyEventResult.ignored;
        node.unfocus();
        finder.field.unfocus();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final l10n = context.l10n;
    finder.locale = Localizations.localeOf(context);
    return ListenableBuilder(
      listenable: finder,
      builder: (context, _) {
        final barcode = finder.barcodeMode;
        final focused = finder.field.hasFocus;
        final clearable =
            finder.input.text.isNotEmpty ||
            barcode ||
            (canClose && finder.open && !finder.picking);
        return Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: _onKey,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Pt.rSm),
              boxShadow: Pt.shadow(p, 0.5),
            ),
            child: LayoutBuilder(
              // Where it is narrow the hint needs the room of the shortcut.
              builder: (context, room) => TextField(
                key: const Key('mac_search'),
                controller: finder.input,
                focusNode: finder.field,
                // A letter typed elsewhere lands here and must stay.
                selectAllOnFocus: false,
                onTap: finder.reopen,
                autocorrect: false,
                style: PtText.body(color: p.text),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: barcode ? l10n.macBarcodeHint : l10n.macSearchHint,
                  hintMaxLines: 1,
                  hintStyle: PtText.body(
                    color: p.textMuted,
                  ).copyWith(overflow: TextOverflow.ellipsis),
                  fillColor: p.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Pt.rSm),
                    borderSide: BorderSide(color: p.border),
                  ),
                  prefixIconConstraints: const BoxConstraints(minWidth: 40),
                  prefixIcon: barcode
                      ? BarcodeIcon(color: focused ? p.primary : p.textMuted)
                      : Icon(
                          Icons.search_rounded,
                          size: 19,
                          color: focused ? p.primary : p.textMuted,
                        ),
                  suffixIconConstraints: const BoxConstraints(),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(left: 4, right: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (clearable)
                          _FieldButton(
                            icon: Icons.close_rounded,
                            tooltip: finder.input.text.isEmpty && !barcode
                                ? MaterialLocalizations.of(
                                    context,
                                  ).closeButtonLabel
                                : MaterialLocalizations.of(
                                    context,
                                  ).clearButtonTooltip,
                            onPressed: _clear,
                          )
                        else if (room.maxWidth >= 320 &&
                            !focused &&
                            !finder.picking)
                          Padding(
                            padding: const EdgeInsets.only(right: 2),
                            child: MacKey('⌘F'),
                          ),
                        if (!barcode)
                          _FieldButton(
                            glyph: BarcodeIcon(color: p.textMuted),
                            tooltip: l10n.macBarcodeTitle,
                            onPressed: () => finder.barcodeMode = true,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _clear() {
    if (finder.input.text.isNotEmpty) {
      finder.input.clear();
      finder.focusField();
    } else if (finder.barcodeMode) {
      finder.barcodeMode = false;
    } else {
      finder.close();
      finder.field.unfocus();
    }
  }
}

class _FieldButton extends StatelessWidget {
  const _FieldButton({
    this.icon,
    this.glyph,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData? icon;
  final Widget? glyph;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Pressable(
      onTap: onPressed,
      semanticLabel: tooltip,
      shape: PressShape.pill,
      child: SizedBox.square(
        dimension: 28,
        child: Center(
          child: glyph ?? Icon(icon, size: 17, color: context.pal.textMuted),
        ),
      ),
    ),
  );
}

/// A few bars: the font of icons only has codes that are scanned.
class BarcodeIcon extends StatelessWidget {
  const BarcodeIcon({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 18,
    height: 14,
    child: CustomPaint(painter: _BarsPainter(color)),
  );
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(this.color);
  final Color color;

  /// Where a bar starts and how wide it is, in eighteenths.
  static const _bars = [
    (0, 2),
    (3, 1),
    (5, 3),
    (9, 1),
    (11, 2),
    (14, 1),
    (16, 2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 18;
    final paint = Paint()..color = color;
    for (final (at, width) in _bars) {
      canvas.drawRect(
        Rect.fromLTWH(at * unit, 0, width * unit, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => old.color != color;
}

/// A key or a shortcut, the way it looks on a keyboard.
class MacKey extends StatelessWidget {
  const MacKey(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: p.sunken,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label.replaceAll('↩', ''),
            style: PtText.tiny(color: p.textMuted, weight: FontWeight.w600),
          ),
          // As a letter this one may come out as an emoji.
          if (label.endsWith('↩'))
            Icon(Icons.keyboard_return_rounded, size: 13, color: p.textMuted),
        ],
      ),
    );
  }
}

/// The food list next to the day: which meal, the foods, or how much of one.
class FoodPanel extends StatelessWidget {
  const FoodPanel(this.finder, {super.key, this.onClose});

  final FoodFinder finder;

  /// Set when the panel took the place of something else.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: finder,
      builder: (context, _) {
        final food = finder.food;
        final recipe = finder.recipe;
        final amount = food != null || recipe != null;
        return PtCard(
          padding: EdgeInsets.zero,
          clip: true,
          child: LayoutBuilder(
            builder: (context, box) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!finder.picking) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                    child: _MealSwitch(finder, onClose: onClose),
                  ),
                  const PtDivider(indent: 0),
                ],
                Expanded(
                  child: amount
                      ? FoodAmountView(
                          key: ValueKey(food?.id ?? recipe!.id),
                          finder: finder,
                          item: food ?? recipe!.toFoodItem(),
                          recipe: recipe,
                        )
                      : FoodList(finder),
                ),
                // In a low window the foods need the room more than the hints.
                if (!amount) _Footer(finder, keys: box.maxHeight > 500),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The four meals; the chosen one says its name.
class _MealSwitch extends StatelessWidget {
  const _MealSwitch(this.finder, {this.onClose});
  final FoodFinder finder;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final day = finder.day;
    return Row(
      children: [
        Expanded(
          // A long name ("Akşam yemeği") and another day don't fit next to
          // each other in the smallest window.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  for (final meal in MealType.values)
                    Flexible(
                      flex: meal == finder.meal ? 1 : 0,
                      child: _MealButton(
                        meal: meal,
                        selected: meal == finder.meal,
                        onTap: () => finder.meal = meal,
                      ),
                    ),
                ],
              ),
              if (day != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: p.honeySoft,
                    borderRadius: BorderRadius.circular(Pt.rPill),
                  ),
                  child: OneLine(
                    dayLabelOf(context, day),
                    style: PtText.tiny(
                      color: p.honeyInk,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (onClose != null)
          _FieldButton(
            icon: Icons.close_rounded,
            tooltip: MaterialLocalizations.of(context).closeButtonLabel,
            onPressed: onClose!,
          ),
      ],
    );
  }
}

class _MealButton extends StatelessWidget {
  const _MealButton({
    required this.meal,
    required this.selected,
    required this.onTap,
  });

  final MealType meal;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final label = meal.localizedLabel(context.l10n);
    return Tooltip(
      message: selected ? '' : label,
      child: Pressable(
        onTap: onTap,
        semanticLabel: label,
        shape: PressShape.pill,
        child: Semantics(
          selected: selected,
          excludeSemantics: true,
          child: AnimatedContainer(
            duration: Pt.base,
            curve: Pt.ease,
            height: 30,
            constraints: const BoxConstraints(minWidth: 34),
            padding: EdgeInsets.symmetric(horizontal: selected ? 11 : 8),
            decoration: BoxDecoration(
              color: selected ? p.primarySoft : p.sunken,
              borderRadius: BorderRadius.circular(Pt.rPill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(meal.emoji, style: const TextStyle(fontSize: 14)),
                if (selected) ...[
                  const SizedBox(width: 6),
                  Flexible(
                    child: OneLine(
                      label,
                      style: PtText.small(
                        color: p.primary,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two ways around the list, and the keys that work in it.
class _Footer extends StatelessWidget {
  const _Footer(this.finder, {required this.keys});
  final FoodFinder finder;

  /// Whether there is room to say which keys work.
  final bool keys;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final hints = [
      ('↑↓', l10n.macChoose),
      ('↩', l10n.add),
      if (!finder.picking) ('⌘↩', l10n.macAddAgain),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surfaceAlt,
        border: Border(top: BorderSide(color: p.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 5, 6, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              children: [
                // A barcode nobody knows has this button in the list.
                if (finder.outcome == null)
                  _FooterButton(
                    icon: Icons.add_circle_outline_rounded,
                    label: l10n.createCustomFood,
                    onPressed: () => createFood(context, finder),
                  ),
                if (!finder.picking)
                  _FooterButton(
                    icon: Icons.bolt_rounded,
                    label: l10n.quickAddCalories,
                    onPressed: () => quickAdd(context, finder),
                  ),
              ],
            ),
            if (keys) const SizedBox(height: 3),
            if (keys)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ExcludeSemantics(
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      for (final (key, label) in hints)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MacKey(key),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                label,
                                style: PtText.tiny(color: p.textMuted),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FooterButton extends StatelessWidget {
  const _FooterButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      onTap: onPressed,
      shape: const PressShape(radius: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: p.primary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: PtText.small(color: p.primary, weight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── What the list, the footer and the menu bar share ─────────────────────────

/// A new food of the user's own; then asks how much of it.
Future<void> createFood(
  BuildContext context,
  FoodFinder finder, {
  String? barcode,
}) async {
  final name = barcode == null ? finder.query : finder.codeName;
  final item = await pushPtPage<FoodItem>(
    context,
    builder: (_) => CreateCustomFoodScreen(
      defaultMeal: finder.meal,
      initialName: name.isEmpty ? null : name,
      barcode: barcode,
      day: finder.day,
    ),
  );
  if (item == null) return;
  finder.input.clear();
  finder.choose(FoodPick(item, section: 'new'));
}

Future<void> editFood(
  BuildContext context,
  FoodFinder finder,
  FoodItem food,
) async {
  final edited = await pushPtPage<FoodItem>(
    context,
    builder: (_) =>
        CreateCustomFoodScreen(defaultMeal: finder.meal, food: food),
  );
  if (edited == null || !context.mounted) return;
  if (finder.food?.id == edited.id) finder.replaceFood(edited);
  showPtToast(
    context,
    context.l10n.foodSaved,
    icon: Icons.check_circle_rounded,
    tone: PtToastTone.success,
  );
}

Future<void> deleteFood(
  BuildContext context,
  FoodFinder finder,
  FoodItem food,
) async {
  final l10n = context.l10n;
  final store = context.read<FoodStore>();
  final sure = await showPtConfirm(
    context,
    title: l10n.deleteFoodTitle,
    body: l10n.deleteFoodBody,
    confirmLabel: l10n.delete,
    cancelLabel: l10n.cancel,
    icon: Icons.delete_outline_rounded,
    destructive: true,
  );
  if (sure != true) return;
  if (finder.food?.id == food.id) finder.back();
  await store.deleteCustomFood(food.id);
}

Future<void> deleteRecipe(
  BuildContext context,
  FoodFinder finder,
  Recipe recipe,
) async {
  final l10n = context.l10n;
  final store = context.read<FoodStore>();
  final sure = await showPtConfirm(
    context,
    title: recipe.name,
    body: l10n.deleteFoodBody,
    confirmLabel: l10n.delete,
    cancelLabel: l10n.cancel,
    icon: Icons.delete_outline_rounded,
    destructive: true,
  );
  if (sure != true) return;
  if (finder.recipe?.id == recipe.id) finder.back();
  await store.deleteRecipe(recipe.id);
}

Future<void> quickAdd(BuildContext context, FoodFinder finder) async {
  final name = finder.query;
  final kcal = await showQuickAddSheet(
    context,
    defaultMeal: finder.meal,
    initialName: name.isEmpty ? null : name,
    day: finder.day,
  );
  if (kcal != null) finder.input.clear();
}

/// A new recipe, or changes to [recipe].
Future<void> openRecipe(
  BuildContext context,
  FoodFinder finder, [
  Recipe? recipe,
]) => pushPtPage<void>(
  context,
  builder: (_) =>
      CreateRecipeScreen(existing: recipe, searchService: finder.source),
);

/// Finds a food without logging it, as an ingredient of a recipe.
Future<FoodItem?> pickFood(BuildContext context, FoodSearchService source) =>
    pushPtPage<FoodItem>(
      context,
      width: 520,
      height: 640,
      builder: (_) => _FoodPicker(source),
    );

class _FoodPicker extends StatefulWidget {
  const _FoodPicker(this.source);
  final FoodSearchService source;

  @override
  State<_FoodPicker> createState() => _FoodPickerState();
}

class _FoodPickerState extends State<_FoodPicker> {
  late final _finder = FoodFinder(
    context.read<FoodStore>(),
    source: widget.source,
    onPick: (food) => Navigator.pop(context, food),
  );

  @override
  void initState() {
    super.initState();
    _finder.focusField();
  }

  @override
  void dispose() {
    _finder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ptPageBar(context, title: context.l10n.pickIngredientTitle),
    body: Padding(
      padding: const EdgeInsets.fromLTRB(Pt.gutter, 4, Pt.gutter, Pt.gutter),
      child: Column(
        children: [
          FoodSearchField(_finder),
          const SizedBox(height: 12),
          Expanded(child: FoodPanel(_finder)),
        ],
      ),
    ),
  );
}
