import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../cross_promo.dart';
import '../../l10n/l10n.dart';
import '../../services/consent_gate.dart';
import '../../ui/kit.dart';
import '../../ui/theme/appearance.dart';

/// PlateSimple's privacy policy, linked from settings and the paywall.
const privacyPolicyUrl =
    'https://zibaentertainment.com/privacy-policy-platesimple.html';

/// The installed version name (pubspec `version:` without the build
/// number), read once. Null where the platform cannot say (tests), and the
/// About text then simply leaves the line out.
final Future<String?> _appVersion = () async {
  try {
    return (await PackageInfo.fromPlatform()).version;
  } catch (_) {
    return null;
  }
}();

/// System, light or dark.
class AppearanceSetting extends StatelessWidget {
  const AppearanceSetting({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appearance = context.watch<AppearanceController>();
    return PtSegmented<ThemeMode>(
      segments: [
        PtSegment(
          ThemeMode.system,
          l10n.themeSystem,
          icon: Icons.brightness_auto_rounded,
        ),
        PtSegment(
          ThemeMode.light,
          l10n.themeLight,
          icon: Icons.light_mode_rounded,
        ),
        PtSegment(
          ThemeMode.dark,
          l10n.themeDark,
          icon: Icons.dark_mode_rounded,
        ),
      ],
      selected: appearance.value,
      onChanged: appearance.set,
    );
  }
}

/// Feedback, the App Store page and the privacy policy.
class FeedbackSetting extends StatelessWidget {
  const FeedbackSetting({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    return PtCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _SettingTile(
            key: const Key('settings_feedback'),
            icon: Icons.feedback_rounded,
            color: p.primary,
            title: l10n.feedbackShare,
            subtitle: 'zibaentertainment.com/feedback',
            opensLink: true,
            onTap: (_) => openZibaLink(kFeedbackUri),
          ),
          const PtDivider(indent: 70),
          _SettingTile(
            key: const Key('settings_rate'),
            icon: Icons.star_rounded,
            color: p.carbs,
            title: l10n.rateApp,
            subtitle: l10n.rateAppSub,
            opensLink: true,
            onTap: (_) => openSelfStoreListing(),
          ),
          const PtDivider(indent: 70),
          _SettingTile(
            icon: Icons.policy_outlined,
            color: p.protein,
            title: l10n.privacyPolicy,
            subtitle: l10n.privacyPolicySubtitle,
            opensLink: true,
            onTap: (_) => launchUrl(
              Uri.parse(privacyPolicyUrl),
              mode: LaunchMode.externalApplication,
            ),
          ),
          // Required by Google wherever the consent form was shown: a way to
          // change or withdraw ad consent later.
          ValueListenableBuilder<bool>(
            valueListenable: ConsentGate.instance.privacyOptionsRequired,
            builder: (context, required, _) => !required
                ? const SizedBox.shrink()
                : Column(
                    children: [
                      const PtDivider(indent: 70),
                      _SettingTile(
                        icon: Icons.privacy_tip_outlined,
                        color: p.protein,
                        title: l10n.privacyOptions,
                        subtitle: l10n.privacyOptionsSubtitle,
                        onTap: (_) => ConsentGate.instance.showPrivacyOptions(),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Backup, restore and export. What they do depends on where files go: a
/// share sheet on a phone, a Save panel on a Mac.
class BackupSetting extends StatelessWidget {
  const BackupSetting({
    super.key,
    required this.onBackUp,
    required this.onRestore,
    required this.onExport,
  });

  /// Called with the context of the row, for the popover on an iPad.
  final ValueChanged<BuildContext> onBackUp;
  final VoidCallback onRestore;
  final ValueChanged<BuildContext> onExport;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    return PtCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _SettingTile(
            key: const Key('settings_backup'),
            icon: Icons.save_alt_rounded,
            color: p.primary,
            title: l10n.backupCreate,
            subtitle: l10n.backupCreateSub,
            onTap: onBackUp,
          ),
          const PtDivider(indent: 70),
          _SettingTile(
            key: const Key('settings_restore'),
            icon: Icons.settings_backup_restore_rounded,
            color: p.carbs,
            title: l10n.backupRestore,
            subtitle: l10n.backupRestoreSub,
            onTap: (_) => onRestore(),
          ),
          const PtDivider(indent: 70),
          _SettingTile(
            key: const Key('settings_export'),
            icon: Icons.table_chart_outlined,
            color: p.fresh,
            title: l10n.exportCsv,
            subtitle: l10n.exportCsvSub,
            onTap: onExport,
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.opensLink = false,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final ValueChanged<BuildContext> onTap;
  final bool opensLink;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return PtTile(
      leading: IconBadge(icon, color: color, size: 40),
      title: title,
      titleStyle: PtText.tile(
        color: p.text,
      ).copyWith(fontWeight: FontWeight.w600),
      subtitle: subtitle,
      subtitleMaxLines: 6,
      trailing: Icon(
        opensLink ? Icons.open_in_new_rounded : Icons.chevron_right_rounded,
        size: opensLink ? 18 : null,
        color: p.textMuted,
      ),
      onTap: () => onTap(context),
    );
  }
}

/// The version, and where the food data comes from.
class AboutPlate extends StatelessWidget {
  const AboutPlate({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    return Row(
      children: [
        const Sprout(mood: SproutMood.happy, size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.aboutTitle.upperFor(context),
                style: PtText.label(color: p.textMuted),
              ),
              const SizedBox(height: 4),
              FutureBuilder<String?>(
                future: _appVersion,
                builder: (context, snap) => Text(
                  [
                    if (snap.data case final version?) l10n.appVersion(version),
                    l10n.foodDataCredit,
                  ].join('\n'),
                  style: PtText.tiny(color: p.textMuted).copyWith(height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
