// Every section of the Mac window at four sizes, light and dark, in the
// longest languages: nothing may overflow. With
//   flutter test --dart-define=UI_SHOTS=true test/mac/mac_shots_test.dart
// it also writes build/mac_shots/*.png.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/ui_harness.dart';
import 'mac_harness.dart';

void main() {
  setUpAll(loadMacFonts);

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

  for (final size in macSizes) {
    final width = size.width.toInt();
    testWidgets('$width', (tester) async {
      await pumpMac(tester, size: size);
      await today(tester, '$width');
    }, variant: onMac);

    testWidgets('$width dark', (tester) async {
      await pumpMac(tester, size: size, dark: true);
      await today(tester, '${width}_dark');
    }, variant: onMac);
  }

  for (final lang in ['de', 'fr', 'pl', 'pt', 'ja', 'tr']) {
    for (final size in macSizes.take(2)) {
      final width = size.width.toInt();
      testWidgets('$width $lang', (tester) async {
        await pumpMac(tester, size: size, lang: lang);
        await today(tester, '${width}_$lang');
      }, variant: onMac);
    }
  }

  testWidgets('the first day', (tester) async {
    await pumpMac(tester, prefs: {'onboarding_done': true});
    await macShot(tester, 'first_day');
  }, variant: onMac);
}
