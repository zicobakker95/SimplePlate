import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/food_entry.dart';
import '../models/nutrient_facts.dart';
import '../screens/premium/premium_screen.dart';
import '../services/food_store.dart';
import '../services/subscription_service.dart';
import '../ui/kit.dart';

extension NutrientText on Nutrient {
  String label(AppLocalizations l10n) => switch (this) {
    Nutrient.fiber => l10n.nutrientFiber,
    Nutrient.sugar => l10n.nutrientSugar,
    Nutrient.saturatedFat => l10n.nutrientSaturatedFat,
    Nutrient.salt => l10n.nutrientSalt,
  };

  /// [grams] of this, as precise as a label: 0.35 g of salt, 4.2 g of sugar.
  String amount(double grams, String locale) =>
      '${decimals(grams, this == Nutrient.salt && grams < 1 ? 2 : 1, locale)} g';
}

/// Fibre, sugar, saturated fat and salt in [grams] of a food, under the
/// calories and macros. Nothing at all when the food states none of them.
class FoodFactsCard extends StatelessWidget {
  const FoodFactsCard({
    super.key,
    required this.facts,
    required this.grams,
    this.onSheet = false,
  });

  final NutrientFacts? facts;
  final double grams;

  /// On a sheet, which has the colour of a card itself.
  final bool onSheet;

  @override
  Widget build(BuildContext context) {
    final facts = this.facts;
    if (facts == null || facts.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final p = context.pal;
    final locale = dateLocaleOf(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: PtCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        color: onSheet ? p.sunken : null,
        shadow: !onSheet,
        child: Column(
          children: [
            for (final n in Nutrient.values) ...[
              if (n.index > 0) const PtDivider(indent: 0),
              _Line(
                label: n.label(l10n),
                value: switch (facts[n]) {
                  final per100? => n.amount(per100 * grams / 100, locale),
                  null => l10n.nutrientUnknown,
                },
                color: facts[n] == null ? p.textMuted : p.text,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, required this.color});
  final String label, value;
  final Color color;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: Pt.desk(9, 7)),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: PtText.body(color: context.pal.text)),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: PtText.body(color: color, weight: FontWeight.w600),
          ),
        ],
      ),
    ),
  );
}

/// What a day adds up to in fibre, sugar, saturated fat and salt, next to the
/// usual amounts. For Premium members; with [teaser], everyone else sees what
/// it is.
class DayNutrientsCard extends StatelessWidget {
  const DayNutrientsCard({
    super.key,
    required this.entries,
    this.teaser = true,
  });

  final List<FoodEntry> entries;
  final bool teaser;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: SubscriptionService.instance,
    builder: (context, _) {
      final l10n = context.l10n;
      final p = context.pal;
      if (!SubscriptionService.instance.isPremium) {
        if (!teaser) return const SizedBox.shrink();
        return PtCard(
          padding: EdgeInsets.zero,
          child: PtTile(
            key: const Key('day_nutrients_teaser'),
            leading: IconBadge(
              Icons.workspace_premium_rounded,
              color: p.premium,
            ),
            title: l10n.nutrientsTitle,
            titleMaxLines: 3,
            subtitle: l10n.nutrientsSub,
            subtitleMaxLines: 9,
            trailing: Icon(Icons.chevron_right_rounded, color: p.textFaint),
            onTap: () => PremiumScreen.show(context, source: 'nutrients'),
          ),
        );
      }

      final totals = {
        for (final n in Nutrient.values) n: NutrientTotal.of(entries, n),
      };
      final known = totals.values.any((t) => !t.isUnknown);
      // The usual amounts are for adults. A teenager sees what the day held
      // and no line to stay under.
      final adult = !(context.watch<FoodStore>().userProfile?.isMinor ?? false);
      final small = PtText.small(color: p.textMuted);
      return PtCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.nutrientsTitle, style: PtText.headline(color: p.text)),
            if (!known) ...[
              const SizedBox(height: 6),
              Text(l10n.nutrientsNoneKnown, style: small),
            ] else
              NutrientTotals(totals: totals, reference: adult),
          ],
        ),
      );
    },
  );
}

/// All nutrients of a day, with the usual amounts next to them when
/// [reference] is on.
class NutrientTotals extends StatelessWidget {
  const NutrientTotals({
    super.key,
    required this.totals,
    required this.reference,
  });

  final Map<Nutrient, NutrientTotal> totals;
  final bool reference;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final n in Nutrient.values)
        _Total(nutrient: n, total: totals[n]!, reference: reference),
      if (reference) ...[
        const SizedBox(height: 14),
        Text(
          context.l10n.nutrientsReference,
          style: PtText.small(color: context.pal.textMuted),
        ),
      ],
    ],
  );
}

/// One nutrient of a day: how much, how much is usual, and how sure it is.
class _Total extends StatelessWidget {
  const _Total({
    required this.nutrient,
    required this.total,
    required this.reference,
  });

  final Nutrient nutrient;
  final NutrientTotal total;
  final bool reference;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final locale = dateLocaleOf(context);
    final small = PtText.small(color: p.textMuted);
    final usual = nutrient.dailyReference;
    final over = !nutrient.isMinimum && total.grams > usual;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    nutrient.label(l10n),
                    style: PtText.body(color: p.text),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  total.isUnknown
                      ? l10n.nutrientUnknown
                      : nutrient.amount(total.grams, locale),
                  style: total.isUnknown
                      ? small
                      : PtText.number(16, color: p.text),
                ),
              ],
            ),
            if (!total.isUnknown) ...[
              if (reference) ...[
                const SizedBox(height: 6),
                FillBar(
                  value: total.grams / usual,
                  color: over
                      ? p.honey
                      : nutrient.isMinimum
                      ? p.fresh
                      : p.primary,
                ),
                const SizedBox(height: 4),
                Text(
                  nutrient.isMinimum
                      ? l10n.nutrientAtLeast('${usual.round()}')
                      : l10n.nutrientAtMost('${usual.round()}'),
                  style: small,
                ),
              ],
              if (total.known < total.foods)
                Text(
                  l10n.nutrientsKnown(total.known, total.foods),
                  style: small,
                ),
            ],
          ],
        ),
      ),
    );
  }
}
