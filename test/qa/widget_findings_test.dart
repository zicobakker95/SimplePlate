import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/screens/home/home_shell.dart';
import 'package:simple_plate/screens/log/add_food_screen.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/ui/theme/appearance.dart';

import '../helpers/ui_harness.dart';

/// What QA found in the Android widget: failed on pull request #20 as it was
/// opened.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadUiFonts);
  setUp(mockPlugins);

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  Future<void> start(WidgetTester t, {String? launchedWith}) async {
    messenger.setMockMethodCallHandler(const MethodChannel('home_widget'), (
      call,
    ) async {
      return call.method == 'initiallyLaunchedFromHomeWidget'
          ? launchedWith
          : null;
    });
    await usePhoneSurface(t);
    SharedPreferences.setMockInitialValues(seededPrefs());
    final storage = (await t.runAsync(StorageService.init))!;
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FoodStore(storage)),
          ChangeNotifierProvider(create: (_) => AppearanceController(storage)),
        ],
        child: MaterialApp(
          theme: buildPlateTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeShell(),
        ),
      ),
    );
    await settle(t);
  }

  /// A tap on the widget while the app is running.
  Future<void> tapWidget(WidgetTester t, String link) async {
    await messenger.handlePlatformMessage(
      'home_widget/updates',
      const StandardMethodCodec().encodeSuccessEnvelope(link),
      (_) {},
    );
    await settle(t);
  }

  /// What Android really sends for one tap while the app is open: first
  /// home_widget's own event, then Flutter's deep link handling, which passes
  /// the intent's data on as a route (FlutterActivityAndFragmentDelegate
  /// .onNewIntent) unless the manifest switches that off.
  Future<void> tapAsAndroidSendsIt(WidgetTester t) async {
    await tapWidget(t, 'platesimple://log');
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    final deepLinksOff = RegExp(
      r'android:name="flutter_deeplinking_enabled"\s+android:value="false"',
    ).hasMatch(manifest);
    if (deepLinksOff) return;
    await messenger.handlePlatformMessage(
      'flutter/navigation',
      const JSONMethodCodec().encodeMethodCall(
        const MethodCall('pushRouteInformation', {
          'location': 'platesimple://log',
          'state': null,
        }),
      ),
      (_) {},
    );
    await settle(t);
  }

  testWidgets('the plus while the app is open shows the log screen', (t) async {
    await start(t);
    await tapAsAndroidSendsIt(t);
    expect(find.byType(HomeShell, skipOffstage: false), findsOneWidget);
    expect(find.byType(AddFoodScreen), findsOneWidget);
  });
}
