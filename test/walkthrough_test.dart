// The walk through the main screens (test/helpers/walkthrough.dart), headless:
// on a normal and a narrow phone, with large text, in light and dark and in
// every language. Fails on an exception and on anything that doesn't fit.
//
//   flutter test --dart-define=UI_SHOTS=true test/walkthrough_test.dart
//
// also writes every stop to build/ui_shots/walk_<name>/.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/screens/onboarding/onboarding_screen.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/ui/theme/appearance.dart';
import 'package:simple_plate/ui/theme/plate_theme.dart';

import 'helpers/ui_harness.dart';
import 'helpers/walkthrough.dart';

void main() {
  setUpAll(() async {
    await loadUiFonts();
    mockPlugins();
  });

  Future<void> walk(
    WidgetTester tester,
    String name, {
    Size size = const Size(390, 844),
    double textScale = 1,
    Locale? locale,
  }) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = size * 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Report every screen that doesn't fit, not only the first.
    final problems = <String>[];
    var stop = 'start';
    final onError = FlutterError.onError;
    FlutterError.onError = (details) => problems.add(
      'after $stop: ${details.exceptionAsString().split('\n').first}',
    );

    SharedPreferences.setMockInitialValues({});
    final storage = (await tester.runAsync(StorageService.init))!;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FoodStore(storage)),
          ChangeNotifierProvider(create: (_) => AppearanceController(storage)),
        ],
        child: RepaintBoundary(
          key: shotKey,
          child: Consumer<AppearanceController>(
            builder: (context, appearance, _) => MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: buildPlateTheme(Brightness.light),
              darkTheme: buildPlateTheme(Brightness.dark),
              themeMode: appearance.value,
              locale: locale ?? const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const OnboardingScreen(),
            ),
          ),
        ),
      ),
    );
    // Put the handler back before anything can fail: the test framework
    // reports through it.
    Object? failure;
    StackTrace? trace;
    try {
      await settle(tester);
      await walkMainScreens(
        tester,
        capture: (screen) async {
          stop = screen;
          await shot(tester, 'walk_$name/$screen');
        },
      );
    } catch (e, s) {
      failure = e;
      trace = s;
    } finally {
      FlutterError.onError = onError;
    }
    if (failure != null) {
      fail('stopped after $stop: $failure\n$problems\n$trace');
    }
    expect(problems, isEmpty);
  }

  testWidgets('a normal phone', (t) => walk(t, 'phone'));

  testWidgets(
    'a narrow phone',
    (t) => walk(t, 'narrow', size: const Size(320, 640)),
  );

  testWidgets(
    'large text on a normal phone',
    (t) => walk(t, 'large_text', textScale: 1.6),
  );

  testWidgets(
    'large text on a narrow phone',
    (t) => walk(t, 'narrow_large', size: const Size(320, 640), textScale: 1.3),
  );

  for (final locale in AppLocalizations.supportedLocales) {
    if (locale.languageCode == 'en') continue;
    testWidgets(
      'a small phone in $locale',
      (t) => walk(t, '$locale', size: const Size(360, 740), locale: locale),
    );
  }
}
