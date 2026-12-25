import 'package:flutter/foundation.dart';
import 'l10n/l10n.dart';
import 'platform_caps.dart';
import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';

/// The two ZiBa app families used for in-app cross-promotion.
enum ZibaGroup { games, wellness }

/// One ZiBa app in the cross-promotion registry.
class ZibaApp {
  final String id; // internal key, used to exclude the current app
  final String name;
  final String tagline;
  final String appleId; // App Store numeric id; empty = not on the App Store
  final String androidId; // Play Store package name
  final IconData icon;
  final Color color;
  final ZibaGroup group;
  const ZibaApp(this.id, this.name, this.tagline, this.appleId, this.androidId,
      this.icon, this.color, this.group);

  /// The App Store on iOS and the Mac, Play everywhere else. An app with no
  /// App Store listing is never shown there ([zibaAppsFor]), so the Play
  /// fallback only ever serves Android.
  String get storeUrl =>
      PlatformCaps.appleStore && appleId.isNotEmpty
          ? 'https://apps.apple.com/app/id$appleId'
          : 'https://play.google.com/store/apps/details?id=$androidId';

  /// Bundled App Store icon, shipped in every app under assets/promo/.
  String get iconAsset => 'assets/promo/$id.png';
}

/// PlateSimple's App Store id, for the settings "Rate PlateSimple" row.
const kSelfAppleId = '6781796015';

/// PlateSimple's own entry, for the store link under a shared day.
final kSelfApp = kZibaApps.firstWhere((a) => a.appleId == kSelfAppleId);

/// Where the settings feedback row goes.
final kFeedbackUri =
    Uri.parse('https://zibaentertainment.com/feedback/?app=platesimple');

/// The full ZiBa catalogue. Keep in sync across apps.
const List<ZibaApp> kZibaApps = [
  // Games
  // La Famiglia first: the newest game, and now on both stores.
  ZibaApp('lafamiglia', 'La Famiglia', 'Mafia family saga', '6785994837',
      'com.zibagames.la_famiglia_mobile', Icons.local_bar_rounded,
      Color(0xFF8E1F1F), ZibaGroup.games),
  ZibaApp('deadlight', 'Deadlight', 'Zombie survival', '6780618209',
      'com.deadlight.zibaentertainment', Icons.dark_mode_rounded,
      Color(0xFFB83232), ZibaGroup.games),
  ZibaApp('mandate', 'MANDATE', 'Superhero career RPG', '6824881027',
      'com.zibaentertainment.mandate', Icons.bolt_rounded, Color(0xFFE63946),
      ZibaGroup.games),
  ZibaApp('highseat', 'HIGHSEAT', 'Medieval kingdom strategy', '6826783358',
      'com.zibaentertainment.highseat', Icons.castle_rounded,
      Color(0xFFB08A3E), ZibaGroup.games),
  ZibaApp('ninegates', 'Nine Gates', 'Wuxia kung fu RPG', '6824881326',
      'com.zibaentertainment.ninegates', Icons.sports_martial_arts_rounded,
      Color(0xFFA8261E), ZibaGroup.games),
  // Marked Deck is live on Google Play only (no App Store listing yet), so
  // the empty appleId keeps it off iPhones until it ships there.
  ZibaApp('markeddeck', 'Marked Deck', 'Blackjack roguelike', '',
      'com.zibaentertainment.markeddeck', Icons.style_rounded,
      Color(0xFFFF3B5C), ZibaGroup.games),
  ZibaApp('klacksort', 'Klack Sort', 'Color-sort puzzle', '6786612509',
      'com.zibagames.klack_sort', Icons.view_week_rounded, Color(0xFF8B6BEA),
      ZibaGroup.games),
  // Wellness / self-help
  // ZiBa Habits (formerly "Streaks"; renamed after a trademark claim). The
  // id, store ids and icon file stay as they were: they are internal.
  ZibaApp('streaks', 'ZiBa Habits', 'Habit & goal tracker', '6780628137',
      'com.streaks.zibaentertainment', Icons.local_fire_department_rounded,
      Color(0xFFFF8A34), ZibaGroup.wellness),
  ZibaApp('platesimple', 'PlateSimple', 'Calorie counter', '6781796015',
      'com.zibaentertainment.simple_plate', Icons.restaurant_rounded,
      Color(0xFF2E9B53), ZibaGroup.wellness),
  ZibaApp('medmate', 'MedMate', 'Pill reminder', '6781812196',
      'com.zibaentertainment.medmate', Icons.medication_rounded,
      Color(0xFF2563EB), ZibaGroup.wellness),
  ZibaApp('heroworkout', 'Hero Workout', 'Daily workout routine', '6789347025',
      'com.zibaentertainment.hero_workout', Icons.fitness_center_rounded,
      Color(0xFFFF7A45), ZibaGroup.wellness),
  ZibaApp('wordwaves', 'Word Waves', 'Learn languages', '6743080817',
      'com.wordwave.app', Icons.translate_rounded, Color(0xFF3AA0FF),
      ZibaGroup.wellness),
];

/// The apps to list: everything but [selfId], in [group] when one is given,
/// and on iOS and the Mac only those with an App Store listing (an iPhone
/// user is never sent to Google Play).
List<ZibaApp> zibaAppsFor(
    {required String selfId, ZibaGroup? group, TargetPlatform? platform}) {
  final store = platform ?? defaultTargetPlatform;
  final apple = store == TargetPlatform.iOS || store == TargetPlatform.macOS;
  return [
    for (final a in kZibaApps)
      if (a.id != selfId &&
          (group == null || a.group == group) &&
          (apple ? a.appleId.isNotEmpty : a.androidId.isNotEmpty))
        a,
  ];
}

/// Opens PlateSimple's store page (App Store or Google Play) so the
/// user can leave a review. Never throws.
Future<void> openSelfStoreListing({InAppReview? review}) async {
  try {
    await (review ?? InAppReview.instance)
        .openStoreListing(appStoreId: kSelfAppleId);
  } catch (e) {
    debugPrint('[rate] could not open the store listing: $e');
  }
}

/// Opens [uri] in the browser or the store app. Never throws.
Future<bool> openZibaLink(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (e) {
    debugPrint('[ziba] could not open $uri: $e');
    return false;
  }
}

/// A settings section that cross-promotes the other ZiBa apps in the same
/// [group], excluding [selfId]. Colours are passed so it matches each app.
class MoreFromZiba extends StatelessWidget {
  const MoreFromZiba({
    super.key,
    required this.selfId,
    this.group,
    required this.title,
    required this.textColor,
    required this.mutedColor,
    required this.cardColor,
    required this.borderColor,
  });

  final String selfId;

  /// Which family to show; null lists every ZiBa app.
  final ZibaGroup? group;
  final String title;
  final Color textColor;
  final Color mutedColor;
  final Color cardColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final apps = zibaAppsFor(selfId: selfId, group: group);
    if (apps.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
          child: Text(title.upperFor(context),
              style: TextStyle(
                  color: mutedColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5)),
        ),
        for (final a in apps) _row(a),
      ],
    );
  }

  Widget _row(ZibaApp a) => Padding(
        key: Key('ziba_app_${a.id}'),
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: cardColor,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => openZibaLink(Uri.parse(a.storeUrl)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.asset(
                      a.iconAsset,
                      width: 42,
                      height: 42,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.medium,
                      // Fall back to the tinted glyph if the asset is missing.
                      errorBuilder: (_, _, _) => Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: a.color.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(a.icon, color: Colors.white, size: 24),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.name,
                            style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 15)),
                        const SizedBox(height: 2),
                        Text(a.tagline,
                            style: TextStyle(color: mutedColor, fontSize: 12.5)),
                      ],
                    ),
                  ),
                  Icon(Icons.open_in_new_rounded, color: mutedColor, size: 18),
                ],
              ),
            ),
          ),
        ),
      );
}
