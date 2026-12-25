// Names, titles and labels on a narrow phone with large text, in languages
// with long words. They used to be cut off ("Kohle…") or broken inside a word
// ("PlateSim/ple").
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/l10n/l10n.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/user_profile.dart';
import 'package:simple_plate/screens/goals/goals_screen.dart';
import 'package:simple_plate/screens/goals/tdee_calculator_sheet.dart';
import 'package:simple_plate/screens/home/home_shell.dart';
import 'package:simple_plate/screens/log/add_food_screen.dart';
import 'package:simple_plate/screens/log/create_custom_food_screen.dart';
import 'package:simple_plate/screens/log/create_recipe_screen.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/ui/theme/appearance.dart';
import 'package:simple_plate/widgets/quick_add_sheet.dart';

import '../helpers/ui_harness.dart';

const _languages = ['en', 'de', 'fr', 'pl'];

final _word = RegExp(r'\p{L}+', unicode: true);

/// Texts on screen that are cut off or break inside a word. The hint in a
/// search field may lose its end; it ends in "…" anyway.
List<String> _cutOff(WidgetTester t) => [
  for (final p in t.renderObjectList<RenderParagraph>(find.byType(RichText)))
    if (!p.text.toPlainText().endsWith('…') &&
        (p.didExceedMaxLines || _breaksAWord(p)))
      p.text.toPlainText(),
];

bool _breaksAWord(RenderParagraph p) =>
    _word.allMatches(p.text.toPlainText()).any((m) {
      final boxes = p.getBoxesForSelection(
        TextSelection(baseOffset: m.start, extentOffset: m.end),
      );
      return boxes.isNotEmpty && boxes.last.top > boxes.first.bottom - 1;
    });

Future<void> _pump(
  WidgetTester t,
  String language,
  Widget home, {
  double width = 320,
  double scale = 1.3,
}) async {
  t.view.devicePixelRatio = 3;
  // High enough to have the whole page laid out at once.
  t.view.physicalSize = Size(width, 4000) * 3;
  t.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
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
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await settle(t, frames: 8);
}

void main() {
  setUpAll(() async {
    await loadUiFonts();
    mockPlugins();
  });

  final screens = <String, Widget>{
    'today': const HomeShell(),
    'goals': const GoalsScreen(),
    'add food': const AddFoodScreen(defaultMeal: MealType.lunch),
    'custom food': const CreateCustomFoodScreen(defaultMeal: MealType.lunch),
    'recipe': const CreateRecipeScreen(),
  };
  for (final language in _languages) {
    for (final MapEntry(key: name, value: home) in screens.entries) {
      testWidgets('$name shows its words whole ($language)', (t) async {
        await _pump(t, language, home);
        expect(_cutOff(t), isEmpty);
      });
    }

    // Already cut off with normal text on a normal phone.
    for (final (width, scale) in [(320.0, 1.3), (390.0, 1.0)]) {
      testWidgets('quick add names every field ($language, $width)', (t) async {
        final semantics = t.ensureSemantics();
        await _pump(
          t,
          language,
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () =>
                    showQuickAddSheet(context, defaultMeal: MealType.lunch),
                child: const Text('+'),
              ),
            ),
          ),
          width: width,
          scale: scale,
        );
        await t.tap(find.text('+'));
        await settle(t, frames: 12);
        expect(_cutOff(t), isEmpty);

        // The name stands above the field and is read with it.
        final l10n = lookupAppLocalizations(Locale(language));
        for (final name in [
          l10n.macroProtein,
          l10n.macroCarbs,
          l10n.macroFat,
        ]) {
          expect(find.text(name), findsOneWidget);
          expect(
            find.semantics.byPredicate(
              (n) => n.flagsCollection.isTextField && n.label.contains(name),
            ),
            findsOne,
          );
        }
        semantics.dispose();
      });

      testWidgets('every activity level is whole ($language, $width)', (
        t,
      ) async {
        await _pump(
          t,
          language,
          const Scaffold(body: TdeeCalculatorSheet()),
          width: width,
          scale: scale,
        );
        final l10n = lookupAppLocalizations(Locale(language));
        final field = find.byType(DropdownButtonFormField<ActivityLevel>);
        expect(_cutOff(t), isEmpty);
        for (final level in ActivityLevel.values) {
          await t.tap(field);
          await settle(t);
          expect(_cutOff(t), isEmpty, reason: 'the list');
          await t.tap(find.text(level.localizedLabel(l10n)).last);
          await settle(t);
          expect(find.text(level.localizedLabel(l10n)), findsOneWidget);
          expect(_cutOff(t), isEmpty, reason: level.name);
        }
      });
    }
  }
}
