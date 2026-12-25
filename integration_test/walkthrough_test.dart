// Walks a new user through the main screens on a real simulator or emulator
// (the steps are in test/helpers/walkthrough.dart) and saves a screenshot of
// every stop.
//
//   flutter test integration_test/walkthrough_test.dart -d <device-id> \
//     --dart-define=SHOTS_DIR=/absolute/folder
//
// SHOTS_DIR must be writable from the device, which the iOS simulator is for
// any folder on the Mac; without it nothing is saved. TEST_LANG=nl (or
// another language) runs it in that language, TEXT_SCALE=1.6 with large text.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/main.dart';
import 'package:simple_plate/services/storage_service.dart';

import '../test/helpers/ui_harness.dart';
import '../test/helpers/walkthrough.dart';

const _shotsDir = String.fromEnvironment('SHOTS_DIR');
const _textScale = String.fromEnvironment('TEXT_SCALE');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('walk through the main screens', (tester) async {
    tester.platformDispatcher.localesTestValue = [
      testLocale ?? const Locale('en'),
    ];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    if (_textScale.isNotEmpty) {
      tester.platformDispatcher.textScaleFactorTestValue = double.parse(
        _textScale,
      );
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }

    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.init();
    await tester.pumpWidget(SimplePlateApp(storage: storage));
    await settle(tester);
    final view = tester.view;
    debugPrint(
      'Screen ${view.physicalSize / view.devicePixelRatio}, '
      'safe area ${view.padding} / ${view.devicePixelRatio}',
    );

    var surfaceConverted = false;
    await walkMainScreens(
      tester,
      capture: (name) async {
        if (_shotsDir.isEmpty) return;
        if (Platform.isAndroid && !surfaceConverted) {
          await binding.convertFlutterSurfaceToImage();
          await tester.pump();
          surfaceConverted = true;
        }
        final png = await binding.takeScreenshot(name);
        final file = File('$_shotsDir/$name.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(png);
      },
    );
  });
}
