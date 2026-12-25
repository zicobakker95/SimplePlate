import 'package:flutter/foundation.dart';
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

/// The home screen widget's plus opens the log screen.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadUiFonts);
  setUp(mockPlugins);

  final en = lookupAppLocalizations(const Locale('en'));
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  bool iPhone() => defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> start(WidgetTester t, {String? launchedWith}) async {
    messenger.setMockMethodCallHandler(
      MethodChannel(iPhone() ? 'platesimple/widget' : 'home_widget'),
      (call) async => switch (call.method) {
        'initiallyLaunchedFromHomeWidget' || 'opened' => launchedWith,
        _ => null,
      },
    );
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
    const codec = StandardMethodCodec();
    await messenger.handlePlatformMessage(
      iPhone() ? 'platesimple/widget' : 'home_widget/updates',
      iPhone()
          ? codec.encodeMethodCall(MethodCall('open', link))
          : codec.encodeSuccessEnvelope(link),
      (_) {},
    );
    await settle(t);
  }

  final platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
  });

  testWidgets('starting the app with the plus opens the log screen', (t) async {
    await start(t, launchedWith: 'platesimple://log');
    expect(find.byType(AddFoodScreen), findsOneWidget);
  }, variant: platforms);

  testWidgets('a normal start stays on Today', (t) async {
    await start(t);
    expect(find.byType(AddFoodScreen), findsNothing);
  }, variant: platforms);

  testWidgets('the plus while the app is open; twice is still one', (t) async {
    await start(t);
    await tapWidget(t, 'platesimple://log');
    expect(find.byType(AddFoodScreen), findsOneWidget);
    await tapWidget(t, 'platesimple://log');
    expect(find.byType(AddFoodScreen, skipOffstage: false), findsOneWidget);

    // Closed again, the next tap opens a new one.
    Navigator.of(t.element(find.byType(AddFoodScreen))).pop();
    await settle(t);
    expect(find.byType(AddFoodScreen), findsNothing);
    await tapWidget(t, 'platesimple://log');
    expect(find.byType(AddFoodScreen), findsOneWidget);
  }, variant: platforms);

  testWidgets('a half-filled form on top is not thrown away', (t) async {
    await start(t, launchedWith: 'platesimple://log');
    await t.tap(find.text(en.tabRecentFav));
    await settle(t);
    await t.tap(find.text(en.createCustomFood));
    await settle(t);
    await t.enterText(find.byType(TextField).first, 'Rye crisps');
    await tapWidget(t, 'platesimple://log');
    expect(find.text('Rye crisps'), findsOneWidget);
  });

  testWidgets('any other link just opens the app', (t) async {
    await start(t, launchedWith: '');
    await tapWidget(t, 'platesimple://open');
    expect(find.byType(AddFoodScreen), findsNothing);
  }, variant: platforms);
}
