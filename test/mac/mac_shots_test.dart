// Every section of the Mac window at four sizes, light and dark, in the
// longest languages: nothing may overflow. With
//   flutter test --dart-define=UI_SHOTS=true test/mac/mac_shots_test.dart
// it also writes build/mac_shots/*.png.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/services/subscription_service.dart';

import '../helpers/ui_harness.dart';
import 'mac_diary.dart';
import 'mac_harness.dart';

void main() {
  setUpAll(loadMacFonts);
  tearDown(() => SubscriptionService.instance.debugSetPremium(false));

  final search = find.byKey(const Key('mac_search'));

  /// Today and everything that happens next to it.
  Future<void> today(WidgetTester tester, String name) async {
    await macShot(tester, '${name}_today');
    await tester.enterText(search, 'yogh');
    await settle(tester);
    await macShot(tester, '${name}_search');
    await press(tester, LogicalKeyboardKey.enter);
    await macShot(tester, '${name}_amount');
    await press(tester, LogicalKeyboardKey.escape);
    await tester.enterText(search, '4006381333931');
    await settle(tester);
    await macShot(tester, '${name}_barcode');
    await press(tester, LogicalKeyboardKey.escape);
    await press(tester, LogicalKeyboardKey.escape);
    await press(tester, LogicalKeyboardKey.escape);
    await press(tester, LogicalKeyboardKey.bracketLeft, command: true);
    await macShot(tester, '${name}_yesterday');
    await press(tester, LogicalKeyboardKey.keyT, command: true);
  }

  /// History without and with Premium, and the report.
  Future<void> history(WidgetTester tester, String name) async {
    await press(tester, LogicalKeyboardKey.digit2, command: true);
    await settle(tester, frames: 24);
    await macShot(tester, '${name}_history_free');
    SubscriptionService.instance.debugSetPremium(true);
    await settle(tester, frames: 24);
    await macShot(tester, '${name}_history');
    await tester.ensureVisible(find.byKey(const Key('report_tile')));
    await tester.tap(find.byKey(const Key('report_tile')));
    await settle(tester, frames: 30);
    await macShot(tester, '${name}_report');
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byKey(const Key('report_tile')), findsOneWidget);
    SubscriptionService.instance.debugSetPremium(false);
  }

  Future<void> goals(WidgetTester tester, String name) async {
    await press(tester, LogicalKeyboardKey.digit3, command: true);
    await settle(tester, frames: 24);
    await macShot(tester, '${name}_goals_free');
    SubscriptionService.instance.debugSetPremium(true);
    await settle(tester, frames: 24);
    await macShot(tester, '${name}_goals');
  }

  Future<void> settings(WidgetTester tester, String name) async {
    await press(tester, LogicalKeyboardKey.comma, command: true);
    await settle(tester, frames: 24);
    await macShot(tester, '${name}_settings');
    SubscriptionService.instance.debugSetPremium(true);
    await settle(tester);
    await macShot(tester, '${name}_settings_member');
  }

  final sections = {
    'today': today,
    'history': history,
    'goals': goals,
    'settings': settings,
  };

  for (final MapEntry(key: section, value: walk) in sections.entries) {
    group(section, () {
      for (final size in macSizes) {
        final width = size.width.toInt();
        for (final dark in [false, true]) {
          final name = dark ? '${width}_dark' : '$width';
          testWidgets(name, (tester) async {
            await pumpMac(tester, size: size, dark: dark, prefs: diaryPrefs());
            await walk(tester, name);
          }, variant: onMac);
        }
      }
      for (final lang in ['de', 'fr', 'pl', 'pt', 'ja', 'tr']) {
        for (final size in macSizes.take(2)) {
          final name = '${size.width.toInt()}_$lang';
          testWidgets(name, (tester) async {
            await pumpMac(tester, size: size, lang: lang, prefs: diaryPrefs());
            await walk(tester, name);
          }, variant: onMac);
        }
      }
    });
  }

  testWidgets('the first day', (tester) async {
    await pumpMac(tester, prefs: {'onboarding_done': true});
    await macShot(tester, 'first_day');
  }, variant: onMac);
}
