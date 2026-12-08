// A network failure during food search must show the friendly retry state and
// never surface as an uncaught error (it reached Crashlytics as a fatal in
// 2.1.0: 18 events from one user, "Request timed out").
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/screens/log/add_food_screen.dart';
import 'package:simple_plate/services/food_search_service.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/openfoodfacts_service.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/ui/theme/appearance.dart';
import 'package:simple_plate/ui/theme/plate_theme.dart';

import 'helpers/ui_harness.dart';

/// Search that fails the way the real one does when every mirror times out,
/// and counts how often it was asked.
class _TimingOutSearch extends FoodSearchService {
  int calls = 0;

  @override
  Stream<FoodSearchResult> search(String query, {Locale? locale}) {
    calls++;
    return Stream<FoodSearchResult>.error(OpenFoodFactsException(
        'Request timed out. Check your connection and try again.'));
  }
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  setUpAll(() async {
    await loadUiFonts();
    mockPlugins();
  });

  testWidgets('a timed-out search shows the retry state, no uncaught error',
      (tester) async {
    await useShotsSurface(tester);
    SharedPreferences.setMockInitialValues({});
    final storage = (await tester.runAsync(StorageService.init))!;
    final search = _TimingOutSearch();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: FoodStore(storage)),
          ChangeNotifierProvider(create: (_) => AppearanceController(storage)),
        ],
        child: MaterialApp(
          theme: buildPlateTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: AddFoodScreen(searchService: search),
        ),
      ),
    );
    await settle(tester);

    await tester.enterText(find.byType(TextField).first, 'banana');
    await tester.pump(const Duration(milliseconds: 700)); // debounce
    await settle(tester);

    expect(search.calls, 1);
    expect(find.text(en.foodSearchUnreachable), findsOneWidget);
    expect(find.text(en.retry), findsOneWidget);
    // The raw English exception text must not leak into the UI.
    expect(find.textContaining('Request timed out'), findsNothing);
    expect(tester.takeException(), isNull);

    // Retry asks again instead of dead-ending.
    await tester.tap(find.text(en.retry));
    await settle(tester);
    expect(search.calls, 2);
    expect(tester.takeException(), isNull);
  });
}
