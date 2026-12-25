// The three pages scroll their header away; the clock and the battery of the
// phone must stay readable above them.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/l10n.dart';
import 'package:simple_plate/screens/home/home_shell.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/services/subscription_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/ui/theme/appearance.dart';

import '../helpers/ui_harness.dart';

const _statusBar = 50.0;

Future<void> _pump(WidgetTester t, Brightness brightness) async {
  await usePhoneSurface(t);
  t.view.padding = const FakeViewPadding(top: _statusBar * 3);
  SharedPreferences.setMockInitialValues(seededPrefs());
  final storage = (await t.runAsync(StorageService.init))!;
  await t.pumpWidget(
    RepaintBoundary(
      key: shotKey,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FoodStore(storage)),
          ChangeNotifierProvider(create: (_) => AppearanceController(storage)),
          ChangeNotifierProvider.value(value: SubscriptionService.instance),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildPlateTheme(brightness),
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeShell(),
        ),
      ),
    ),
  );
  await settle(t);
}

/// The colours behind the clock.
Future<Set<int>> _behindTheClock(WidgetTester t) async {
  final boundary =
      t.renderObject(find.byKey(shotKey)) as RenderRepaintBoundary;
  return (await t.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    final pixels = data!.buffer.asUint32List();
    return pixels.sublist(0, image.width * _statusBar.toInt()).toSet();
  }))!;
}

void main() {
  setUpAll(loadUiFonts);
  setUp(mockPlugins);

  for (final brightness in Brightness.values) {
    testWidgets('nothing scrolls behind the clock, ${brightness.name}', (
      t,
    ) async {
      await _pump(t, brightness);
      final empty = await _behindTheClock(t);
      expect(empty, hasLength(1));

      for (final (tab, icon) in [
        (0, null),
        (1, Icons.calendar_month_outlined),
        (2, Icons.flag_outlined),
      ]) {
        if (icon != null) {
          await t.tap(find.byIcon(icon).last);
          await settle(t, frames: 25);
        }
        for (var i = 0; i < 4; i++) {
          await t.dragFrom(const Offset(195, 500), const Offset(0, -130));
          await settle(t);
          expect(await _behindTheClock(t), empty, reason: 'tab $tab, $i');
        }
        await shot(t, 'status_bar_${tab}_${brightness.name}');
      }
    });
  }
}
