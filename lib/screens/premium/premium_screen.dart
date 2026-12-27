import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../../platform_caps.dart';
import '../../services/subscription_service.dart';
import '../../services/analytics_service.dart';
import '../../ui/kit.dart';

/// The paywall's Terms of Use link. Google Play wants the app's own terms;
/// on iOS and the Mac, Apple's standard EULA is the licence the App Store applies.
@visibleForTesting
String termsOfUseUrlFor(TargetPlatform platform) =>
    platform == TargetPlatform.iOS || platform == TargetPlatform.macOS
        ? 'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/'
        : 'https://zibaentertainment.com/terms-of-use-platesimple.html';

String get termsOfUseUrl => termsOfUseUrlFor(defaultTargetPlatform);

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  /// Opens the paywall as a full-screen modal route. [source] names the
  /// thing the user tapped, so the funnel can be read per placement rather
  /// than as one number.
  static Future<void> show(BuildContext context, {String source = 'other'}) {
    AnalyticsService.instance.logPaywallView(source);
    if (PlatformCaps.appleStore) {
      unawaited(SubscriptionService.instance.lookForPurchase());
    }
    if (PlatformCaps.desktop) {
      return pushPtPage(
        context,
        width: 880,
        height: 572,
        builder: (_) => const PremiumScreen(),
      );
    }
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const PremiumScreen(),
      ),
    );
  }

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  String? _selectedId;

  /// Last seen [SubscriptionService.paymentPending], to tell the user once
  /// when a purchase comes back unpaid (cash voucher, bank transfer).
  bool _wasPending = false;

  /// A user Restore reports its own result; don't toast twice.
  bool _restoring = false;

  @override
  void initState() {
    super.initState();
    final svc = SubscriptionService.instance;
    // Default selection: yearly (best value)
    if (svc.yearly != null) {
      _selectedId = SubscriptionService.kYearlyId;
    } else if (svc.monthly != null) {
      _selectedId = SubscriptionService.kMonthlyId;
    }
    _wasPending = svc.paymentPending;
    svc.addListener(_onServiceUpdate);
  }

  void _onServiceUpdate() {
    if (!mounted) return;
    final pending = SubscriptionService.instance.paymentPending;
    if (pending && !_wasPending && !_restoring) _showPendingToast();
    _wasPending = pending;
    // Auto-select yearly once products load
    if (_selectedId == null) {
      final svc = SubscriptionService.instance;
      if (svc.yearly != null) {
        setState(() => _selectedId = SubscriptionService.kYearlyId);
      } else if (svc.monthly != null) {
        setState(() => _selectedId = SubscriptionService.kMonthlyId);
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    SubscriptionService.instance.removeListener(_onServiceUpdate);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final svc = SubscriptionService.instance;
    final l10n = context.l10n;
    final p = context.pal;

    final features = [
      (
        Icons.bar_chart_rounded,
        p.fresh,
        l10n.featInsightsTitle,
        l10n.featInsightsSub,
      ),
      (
        Icons.insights_rounded,
        p.primary,
        l10n.reportTitle,
        l10n.reportSub,
      ),
      (
        Icons.monitor_weight_outlined,
        p.protein,
        l10n.featWeightTrendTitle,
        l10n.featWeightTrendSub,
      ),
      (
        Icons.flag_rounded,
        p.carbs,
        l10n.adaptiveGoal,
        l10n.adaptiveGoalSub,
      ),
      (
        Icons.grass_rounded,
        p.fresh,
        l10n.nutrientsTitle,
        l10n.nutrientsSub,
      ),
      if (PlatformCaps.health)
        (
          Icons.favorite_rounded,
          p.fat,
          l10n.featHealthSyncTitle,
          l10n.featHealthSyncSub,
        ),
      if (PlatformCaps.ads)
        (
          Icons.block_rounded,
          p.fresh,
          l10n.featAdFreeTitle,
          l10n.featAdFreeSub,
        ),
      (
        Icons.volunteer_activism_rounded,
        p.premium,
        l10n.featSupportTitle,
        l10n.featSupportSub,
      ),
    ];

    if (PlatformCaps.desktop) return _dialog(svc, features);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Header ────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [p.premiumSoft, p.bg],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: PtIconButton(
                          icon: Icons.close_rounded,
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).closeButtonTooltip,
                          background: Colors.transparent,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ),
                    const _Mascot(),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        l10n.premiumTitle,
                        textAlign: TextAlign.center,
                        style: PtText.title(color: p.text),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        l10n.premiumSubtitle,
                        textAlign: TextAlign.center,
                        style: PtText.small(color: p.textMuted),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Pt.gutter,
                8,
                Pt.gutter,
                20,
              ).capped(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Feature list ──────────────────────────────────────
                  PtCard(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        for (var i = 0; i < features.length; i++)
                          FadeSlideIn(
                            index: i,
                            child: PtTile(
                              leading: IconBadge(
                                features[i].$1,
                                color: features[i].$2,
                                size: 40,
                              ),
                              title: features[i].$3,
                              titleStyle: PtText.tile(
                                color: p.text,
                              ).copyWith(fontWeight: FontWeight.w700),
                              subtitle: features[i].$4,
                              subtitleMaxLines: 4,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ── Plans ─────────────────────────────────────────────
                  ..._plans(svc),

                  const SizedBox(height: 18),

                  // ── Subscribe button ──────────────────────────────────
                  _subscribe(svc),
                  if (svc.paymentPending) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.paymentPending,
                      textAlign: TextAlign.center,
                      style: PtText.small(color: p.textMuted),
                    ),
                  ],
                  const SizedBox(height: 6),

                  // ── Restore, legal ────────────────────────────────────
                  Center(child: _restoreButton(svc)),
                  _legal(),
                  const SizedBox(height: 4),
                  Text(
                    l10n.subsRenew,
                    textAlign: TextAlign.center,
                    style: PtText.tiny(
                      color: p.textMuted,
                    ).copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The Mac: what Premium adds on the left, the plans next to it.
  Widget _dialog(
    SubscriptionService svc,
    List<(IconData, Color, String, String)> features,
  ) {
    final l10n = context.l10n;
    final p = context.pal;
    void move(int step) {
      final ids = [for (final plan in svc.planOptions) plan.id];
      if (ids.isEmpty) return;
      final to = ids.indexOf(_selectedId ?? ids.first) + step;
      setState(() => _selectedId = ids[to.clamp(0, ids.length - 1)]);
    }

    final what = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.premiumSoft, p.bg],
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 28, 20, 20),
        child: Column(
          children: [
            Row(
              children: [
                const _Mascot(size: 72),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.premiumTitle,
                        style: PtText.title(color: p.text),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.macPremiumEverywhere,
                        style: PtText.small(color: p.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            for (final (icon, color, title, body) in features)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconBadge(icon, color: color, size: 36, iconSize: 20),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: PtText.tile(
                              color: p.text,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 1),
                          Text(body, style: PtText.small(color: p.textMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );

    // In the middle of what the window gives it, and scrolling when that is
    // too little.
    final how = LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 44, 24, 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: max(0, box.maxHeight - 60)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: svc.isPremium
                ? const [_Member(), SizedBox(height: 28)]
                : [
                    ..._plans(svc),
                    if (svc.products.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _subscribe(svc),
                      const SizedBox(height: 10),
                      Text(
                        svc.paymentPending
                            ? l10n.paymentPending
                            : l10n.macSubsRenew,
                        textAlign: TextAlign.center,
                        style: PtText.small(color: p.textMuted),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Center(child: _restoreButton(svc)),
                    _legal(),
                  ],
          ),
        ),
      ),
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => move(-1),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => move(1),
      },
      // The arrows only arrive while the focus is inside.
      child: Focus(
        autofocus: true,
        skipTraversal: true,
        child: Scaffold(
          backgroundColor: p.surface,
          body: Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 13, child: what),
                  Expanded(flex: 11, child: how),
                ],
              ),
              const Positioned(top: 16, right: 16, child: PtCloseButton()),
            ],
          ),
        ),
      ),
    );
  }

  /// The plans of the store, or why there are none.
  List<Widget> _plans(SubscriptionService svc) {
    final l10n = context.l10n;
    final p = context.pal;
    return [
      if (svc.loadingProducts)
        const Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        )
      else if (svc.products.isEmpty) ...[
        // A failed or empty product query (offline, Play Store
        // updating) gets a way out instead of a dead end.
        Text(
          l10n.loadPricingError,
          textAlign: TextAlign.center,
          style: PtText.small(color: p.textMuted),
        ),
        const SizedBox(height: 6),
        Center(
          child: PtButton(
            label: l10n.tryAgain,
            icon: Icons.refresh_rounded,
            tone: PtButtonTone.ghost,
            compact: true,
            onPressed: svc.reloadProducts,
          ),
        ),
      ]
      else ...[
        Text(
          l10n.choosePlan.upperFor(context),
          style: PtText.label(color: p.textMuted),
        ),
        const SizedBox(height: 10),
        for (final plan in svc.planOptions)
          _PlanCard(
            plan: plan,
            isSelected: _selectedId == plan.id,
            isBestValue: plan.id == SubscriptionService.kYearlyId,
            onTap: () => setState(() => _selectedId = plan.id),
          ),
      ],
    ];
  }

  Widget _subscribe(SubscriptionService svc) {
    final l10n = context.l10n;
    return PtButton(
      label: svc.isPremium ? l10n.alreadyPremium : l10n.subscribe,
      icon: svc.isPremium
          ? Icons.verified_rounded
          : Icons.workspace_premium_rounded,
      tone: PtButtonTone.premium,
      expand: true,
      haptic: true,
      loading: svc.purchasing,
      onPressed:
          svc.purchasing || svc.isPremium || _selectedId == null
          ? null
          : _purchase,
    );
  }

  Widget _restoreButton(SubscriptionService svc) {
    final l10n = context.l10n;
    return PtButton(
      label: l10n.restorePurchases,
      tone: PtButtonTone.ghost,
      compact: true,
      color: context.pal.textMuted,
      onPressed: svc.purchasing ? null : _restore,
    );
  }

  Widget _legal() {
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      children: [
        _LegalLink(
          label: l10n.privacyPolicy,
          url:
              'https://zibaentertainment.com/privacy-policy-platesimple.html',
        ),
        _LegalLink(label: l10n.termsOfUse, url: termsOfUseUrl),
      ],
    );
  }

  Future<void> _purchase() async {
    final svc = SubscriptionService.instance;
    final plan = svc.planOptions.firstWhere((p) => p.id == _selectedId);
    final price = svc.priceOf(plan.id);
    await AnalyticsService.instance.logBeginCheckout(
      productId: plan.id,
      value: price?.value ?? 0,
      currency: price?.currency ?? 'EUR',
    );
    await svc.purchase(plan.purchaseTarget);
  }

  void _showPendingToast() {
    showPtToast(
      context,
      context.l10n.paymentPending,
      icon: Icons.schedule_rounded,
      duration: const Duration(seconds: 5),
    );
  }

  Future<void> _restore() async {
    _restoring = true;
    try {
      await SubscriptionService.instance.restorePurchases();
    } finally {
      _restoring = false;
    }
    if (!mounted) return;
    final svc = SubscriptionService.instance;
    _wasPending = svc.paymentPending;
    if (svc.paymentPending) {
      _showPendingToast();
      return;
    }
    final isPremium = svc.isPremium;
    showPtToast(
      context,
      isPremium ? context.l10n.premiumRestored : context.l10n.noSubFound,
      icon: isPremium ? Icons.verified_rounded : Icons.info_outline_rounded,
      tone: isPremium ? PtToastTone.success : PtToastTone.neutral,
    );
  }
}

// ── Widgets ──────────────────────────────────────────────────────────────────

/// The mascot on its plate, with the crown of Premium.
class _Mascot extends StatelessWidget {
  const _Mascot({this.size = 112});
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final unit = size / 112;
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        PopIn(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: p.plate,
              shape: BoxShape.circle,
              border: Border.all(color: p.premium, width: 5 * unit),
              boxShadow: Pt.shadow(p),
            ),
          ),
        ),
        Sprout(mood: SproutMood.celebrate, size: 78 * unit),
        Positioned(
          top: -10 * unit,
          right: -6 * unit,
          child: PopIn(
            delay: const Duration(milliseconds: 250),
            child: Container(
              width: 38 * unit,
              height: 38 * unit,
              decoration: BoxDecoration(
                gradient: Pt.premiumGradient(p),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.workspace_premium_rounded,
                color: const Color(0xFF3A2606),
                size: 22 * unit,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The Mac's paywall for somebody who has Premium already.
class _Member extends StatelessWidget {
  const _Member();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    return Column(
      children: [
        IconBadge(
          Icons.verified_rounded,
          color: p.primary,
          background: p.freshSoft,
          size: 72,
          iconSize: 38,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.premiumBannerMemberTitle,
          textAlign: TextAlign.center,
          style: PtText.headline(color: p.text),
        ),
        const SizedBox(height: 18),
        const ManageSubscription(),
      ],
    );
  }
}

/// Opens the subscriptions page of the App Store, where a subscription is
/// changed or ended.
class ManageSubscription extends StatelessWidget {
  const ManageSubscription({super.key});

  @override
  Widget build(BuildContext context) => PtButton(
    key: const Key('manage_subscription'),
    label: context.l10n.macManageSubscription,
    icon: Icons.open_in_new_rounded,
    tone: PtButtonTone.outline,
    compact: true,
    onPressed: () => launchUrl(
      Uri.parse('https://apps.apple.com/account/subscriptions'),
      mode: LaunchMode.externalApplication,
    ),
  );
}

class _LegalLink extends StatelessWidget {
  const _LegalLink({required this.label, required this.url});
  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
      link: true,
      child: Pressable(
        onTap: () =>
            launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Text(
              label,
              style: PtText.small(color: p.textMuted).copyWith(
                decoration: TextDecoration.underline,
                decorationColor: p.textFaint,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.isSelected,
    required this.isBestValue,
    required this.onTap,
  });
  final PlanOption plan;
  final bool isSelected, isBestValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    final isYearly = plan.id == SubscriptionService.kYearlyId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        onTap: onTap,
        pressedScale: 0.97,
        haptic: true,
        child: Semantics(
          selected: isSelected,
          child: AnimatedContainer(
            duration: Pt.base,
            curve: Pt.ease,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? p.premiumSoft : p.surface,
              borderRadius: BorderRadius.circular(Pt.rMd),
              border: Border.all(
                color: isSelected ? p.premium : p.border,
                width: isSelected ? 2.5 : 1.2,
              ),
              boxShadow: isSelected ? Pt.shadow(p, 0.7) : null,
            ),
            child: Row(
              children: [
                // Radio
                AnimatedContainer(
                  duration: Pt.base,
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? p.premium : p.border,
                      width: 2,
                    ),
                    color: isSelected ? p.premium : Colors.transparent,
                  ),
                  child: AnimatedScale(
                    scale: isSelected ? 1 : 0,
                    duration: Pt.slow,
                    curve: Pt.spring,
                    child: const Icon(
                      Icons.check_rounded,
                      size: 17,
                      color: Color(0xFF3A2606),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            isYearly ? l10n.planYearly : l10n.planMonthly,
                            style: PtText.headline(
                              color: p.text,
                            ).copyWith(fontSize: 16),
                          ),
                          if (isBestValue)
                            PtTag(
                              label: l10n.bestValue,
                              color: p.primary,
                              filled: true,
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      if (plan.hasFreeTrial) ...[
                        Text(
                          plan.trialDays == null
                              ? l10n.freeTrial
                              : l10n.macTrialDays(plan.trialDays!),
                          style: PtText.small(
                            color: p.primary,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                      ],
                      Text(
                        isYearly ? l10n.billedYearly : l10n.billedMonthly,
                        style: PtText.small(color: p.textMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(plan.price, style: PtText.number(18, color: p.text)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
