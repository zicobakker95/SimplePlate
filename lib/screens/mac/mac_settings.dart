import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../cross_promo.dart';
import '../../l10n/l10n.dart';
import '../../services/subscription_service.dart';
import '../../ui/kit.dart';
import '../../widgets/reminder_setting.dart';
import '../goals/goals_screen.dart';
import '../goals/settings_cards.dart';
import '../premium/premium_screen.dart';
import 'mac_files.dart';
import 'mac_pane.dart';

/// Everything that is set once: the subscription, the reminders, the looks and
/// the files.
class MacSettings extends StatelessWidget {
  const MacSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final daily = [
      const _PremiumCard(),
      const SizedBox(height: 22),
      MacGroupTitle(l10n.reminderTitle, subtitle: l10n.reminderSubtitle),
      const ReminderSetting(),
      const SizedBox(height: 22),
      MacGroupTitle(l10n.appearanceTitle, subtitle: l10n.macAppearanceSub),
      const AppearanceSetting(),
    ];
    final files = [
      MacGroupTitle(l10n.dataExportTitle, subtitle: l10n.dataExportSubtitle),
      BackupSetting(
        onBackUp: (_) => saveBackupFile(context),
        onRestore: () => restoreBackupFile(context),
        onExport: (_) => saveCsvFiles(context),
      ),
      ...?debugSection(context),
    ];
    final feedback = [
      MacGroupTitle(l10n.feedbackTitle, subtitle: l10n.feedbackBody),
      const FeedbackSetting(),
    ];
    final about = [
      MacGroupTitle(l10n.moreFromZiba),
      const _ZibaApps(),
      const SizedBox(height: 22),
      const AboutPlate(),
    ];
    const space = SizedBox(height: 22);
    return LayoutBuilder(
      builder: (context, box) {
        final room = box.maxWidth - 2 * macGutter(box.maxWidth);
        final gap = box.maxWidth < kMacNarrowPane ? 16.0 : 24.0;
        final wide = box.maxWidth >= kMacThreeColumns;
        final total = room.clamp(0.0, wide ? 1320.0 : 960.0);
        final column = wide ? (total - 2 * gap) / 3 : (total - gap) / 2;
        final columns = wide
            ? [
                daily,
                [...files, space, ...feedback],
                about,
              ]
            : [
                [...daily, space, ...about],
                [...files, space, ...feedback],
              ];
        return MacPane(
          width: total,
          gap: gap,
          title: MacPaneTitle(l10n.macSettings),
          children: [
            for (final children in columns)
              ScrollColumn(width: column, gutter: gap / 2, children: children),
          ],
        );
      },
    );
  }
}

/// What Premium adds and the way to it. Members see that they have it, and
/// where to change it.
class _PremiumCard extends StatelessWidget {
  const _PremiumCard();

  static final _subscriptions = Uri.parse(
    'https://apps.apple.com/account/subscriptions',
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    return ListenableBuilder(
      listenable: SubscriptionService.instance,
      builder: (context, _) {
        final member = SubscriptionService.instance.isPremium;
        const gold = Color(0xFF3A2606);
        final ink = member ? p.text : gold;
        return PtCard(
          onTap: member
              ? null
              : () => PremiumScreen.show(context, source: 'settings'),
          gradient: member ? null : Pt.premiumGradient(p),
          color: member ? p.freshSoft : null,
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: member
                      ? p.fresh.withValues(alpha: 0.2)
                      : Colors.white.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  member
                      ? Icons.verified_rounded
                      : Icons.workspace_premium_rounded,
                  color: member ? p.primary : gold,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member
                          ? l10n.premiumBannerMemberTitle
                          : l10n.premiumBannerUpgradeTitle,
                      style: PtText.headline(color: ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      member
                          ? l10n.macPremiumEverywhere
                          : [
                              l10n.weeklyInsights,
                              l10n.weightTrend,
                              l10n.adaptiveGoal,
                              l10n.reportTitle,
                            ].join(' · '),
                      style: PtText.small(
                        color: member
                            ? p.textMuted
                            : gold.withValues(alpha: 0.8),
                      ),
                    ),
                    if (member) ...[
                      const SizedBox(height: 10),
                      PtButton(
                        key: const Key('manage_subscription'),
                        label: l10n.macManageSubscription,
                        icon: Icons.open_in_new_rounded,
                        tone: PtButtonTone.outline,
                        compact: true,
                        onPressed: () => launchUrl(_subscriptions),
                      ),
                    ],
                  ],
                ),
              ),
              if (!member) const Icon(Icons.chevron_right_rounded, color: gold),
            ],
          ),
        );
      },
    );
  }
}

/// The other apps as a small shelf of icons.
class _ZibaApps extends StatelessWidget {
  const _ZibaApps();

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return PtCard(
      padding: const EdgeInsets.all(8),
      child: LayoutBuilder(
        builder: (context, box) {
          final across = (box.maxWidth / 84).floor();
          return Wrap(
            children: [
              for (final app in zibaAppsFor(selfId: 'platesimple'))
                SizedBox(
                  width: box.maxWidth / across,
                  child: Pressable(
                    key: Key('ziba_app_${app.id}'),
                    shape: PressShape.row,
                    onTap: () => openZibaLink(Uri.parse(app.storeUrl)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 10,
                      ),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              app.iconAsset,
                              width: 42,
                              height: 42,
                              cacheWidth: 126,
                              filterQuality: FilterQuality.medium,
                            ),
                          ),
                          const SizedBox(height: 7),
                          OneLine(app.name, style: PtText.tiny(color: p.text)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
