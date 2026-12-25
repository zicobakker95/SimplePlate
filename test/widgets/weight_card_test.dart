import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/widgets/weight_card.dart';

import '../helpers/ui_harness.dart';

/// "Poids corpore / l" and "Pas enreg / istré aujo / urd'hui" stood on the
/// weight card in French: the button left the text too little room.
void main() {
  setUpAll(loadUiFonts);

  Future<void> pump(
    WidgetTester t,
    Locale locale, {
    double width = 328, // the card on a phone of 360
    double scale = 1,
    double? kg,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final store = FoodStore((await t.runAsync(StorageService.init))!);
    if (kg != null) await store.logWeight(kg);
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: store,
        child: MaterialApp(
          key: ValueKey('$locale $width $scale $kg'),
          theme: buildPlateTheme(Brightness.light),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: child!,
          ),
          home: Material(
            child: Center(
              child: SizedBox(width: width, child: const WeightCard()),
            ),
          ),
        ),
      ),
    );
    await settle(t);
  }

  testWidgets('no word is broken in two, in any language', (t) async {
    final broken = <String>[];
    for (final locale in AppLocalizations.supportedLocales) {
      for (final width in [288.0, 328.0]) {
        for (final scale in [1.0, 1.3]) {
          for (final kg in [null, 74.5]) {
            await pump(t, locale, width: width, scale: scale, kg: kg);
            expect(t.takeException(), isNull);
            final texts = find.descendant(
              of: find.byType(WeightCard),
              matching: find.byType(RichText),
            );
            for (final p in t.renderObjectList<RenderParagraph>(texts)) {
              final word = p.getMinIntrinsicWidth(double.infinity);
              if (word > p.constraints.maxWidth + 0.5) {
                broken.add('$locale $width x$scale: ${p.text.toPlainText()}');
              }
            }
          }
        }
      }
    }
    expect(broken, isEmpty);
  });

  testWidgets('the button stands beside the text where there is room', (
    t,
  ) async {
    await pump(t, const Locale('en'), kg: 74.5);
    final text = t.getRect(find.text('Body weight'));
    var button = t.getRect(find.byType(PtButton));
    expect(button.left, greaterThan(text.right));
    expect(button.right, closeTo(t.getRect(find.byType(PtCard)).right, 13));

    await pump(t, const Locale('fr'));
    button = t.getRect(find.byType(PtButton));
    expect(button.top, greaterThan(t.getRect(find.byType(IconBadge)).bottom));
  });
}
