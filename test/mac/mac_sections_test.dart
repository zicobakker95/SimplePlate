// History, Goals, Settings, the dialogs and the first start with the
// keyboard: Return does the main thing, Escape goes back one step.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart' show ProductDetails;
import 'package:provider/provider.dart';
import 'package:simple_plate/l10n/l10n.dart';
import 'package:simple_plate/screens/mac/food_search_panel.dart';
import 'package:simple_plate/screens/mac/mac_desk.dart';
import 'package:simple_plate/screens/mac/mac_files.dart';
import 'package:simple_plate/screens/mac/mac_onboarding.dart';
import 'package:simple_plate/screens/mac/mac_shell.dart';
import 'package:simple_plate/screens/onboarding/onboarding_screen.dart';
import 'package:simple_plate/screens/premium/premium_screen.dart';
import 'package:simple_plate/services/subscription_service.dart';
import 'package:simple_plate/ui/kit.dart';
import 'package:simple_plate/widgets/edit_entry_sheet.dart';
import 'package:simple_plate/widgets/weight_card.dart';
import 'package:simple_plate/widgets/weight_plan_sheet.dart';

import '../helpers/ui_harness.dart';
import 'mac_diary.dart';
import 'mac_harness.dart';

final _search = find.byKey(const Key('mac_search'));

/// What is typed goes to the field that has the focus.
Future<void> type(WidgetTester tester, String text) async {
  tester.testTextInput.enterText(text);
  await settle(tester);
}

EditableText? focusedField() => FocusManager.instance.primaryFocus!.context
    ?.findAncestorWidgetOfExactType<EditableText>();

void main() {
  setUpAll(loadUiFonts);
  tearDown(() => SubscriptionService.instance.debugReset());

  late MacWindow window;
  late BuildContext inside;
  Future<MacDesk> open(WidgetTester tester) async {
    window = await pumpMac(tester, prefs: diaryPrefs());
    inside = tester.element(_search);
    return inside.read<MacDesk>();
  }

  bool dialogOpen() => !ModalRoute.of(inside)!.isCurrent;

  testWidgets('a day in the history opens next to its meals', (tester) async {
    final desk = await open(tester);
    await press(tester, LogicalKeyboardKey.digit2, command: true);
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final total = window.store.caloriesTotalsForDay(yesterday);
    expect(total, isNotNull);
    desk.openDay(yesterday);
    await settle(tester);
    expect(desk.section, MacSection.today);
    expect(desk.isToday, isFalse);
    await press(tester, LogicalKeyboardKey.keyT, command: true);
    expect(desk.isToday, isTrue);
  }, variant: onMac);

  testWidgets('Escape closes the report', (tester) async {
    final desk = await open(tester);
    SubscriptionService.instance.debugSetPremium(true);
    await press(tester, LogicalKeyboardKey.digit2, command: true);
    await tester.ensureVisible(find.byKey(const Key('report_tile')));
    await tester.tap(find.byKey(const Key('report_tile')));
    await settle(tester);
    expect(desk.reportOpen, isTrue);
    await press(tester, LogicalKeyboardKey.escape);
    expect(desk.reportOpen, isFalse);
    expect(desk.section, MacSection.history);
  }, variant: onMac);

  testWidgets('Return in a goal saves the goals', (tester) async {
    await open(tester);
    await press(tester, LogicalKeyboardKey.digit3, command: true);
    final calories = find.widgetWithText(TextField, '2050');
    await tester.tap(calories);
    await settle(tester);
    await tester.enterText(calories, '1900');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(window.store.goals.dailyCalories, 1900);
    await tester.pump(const Duration(seconds: 6));
  }, variant: onMac);

  testWidgets('a weight is typed and saved, or dropped with Escape', (
    tester,
  ) async {
    await open(tester);
    await press(tester, LogicalKeyboardKey.digit3, command: true);
    final card = find.byType(WeightCard).hitTestable();
    Future<void> edit() async {
      await tester.tap(
        find.descendant(of: card, matching: find.byType(PtButton)).first,
      );
      await settle(tester);
    }

    final before = window.store.latestWeight;
    await edit();
    await type(tester, '70');
    await press(tester, LogicalKeyboardKey.escape);
    expect(window.store.latestWeight, before);
    await edit();
    await type(tester, '77.7');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(window.store.latestWeight!.kg, 77.7);
  }, variant: onMac);

  testWidgets('arrows choose a plan and Escape leaves', (tester) async {
    await open(tester);
    final service = SubscriptionService.instance;
    service.debugSetProducts([
      for (final id in [
        SubscriptionService.kMonthlyId,
        SubscriptionService.kYearlyId,
      ])
        ProductDetails(
          id: id,
          title: '',
          description: '',
          price: id == SubscriptionService.kYearlyId ? '€24.99' : '€3.99',
          rawPrice: 1,
          currencyCode: 'EUR',
        ),
    ]);
    PremiumScreen.show(inside);
    await settle(tester);
    bool chosen(String price) => tester
        .widgetList<Semantics>(
          find.ancestor(of: find.text(price), matching: find.byType(Semantics)),
        )
        .any((s) => s.properties.selected ?? false);
    expect(chosen('€24.99'), isTrue);
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(chosen('€3.99'), isTrue);
    expect(chosen('€24.99'), isFalse);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(PremiumScreen), findsNothing);
  }, variant: onMac);

  testWidgets('Return confirms and Escape keeps', (tester) async {
    await open(tester);
    final entry = window.store.todayEntries.first;
    for (final (key, confirmed) in [
      (LogicalKeyboardKey.escape, isNot(isTrue)),
      (LogicalKeyboardKey.enter, isTrue),
    ]) {
      final answer = confirmDeleteEntry(inside, entry);
      await settle(tester);
      expect(dialogOpen(), isTrue);
      await press(tester, key);
      expect(dialogOpen(), isFalse);
      expect(await answer, confirmed);
    }
  }, variant: onMac);

  testWidgets('a changed amount is saved with Return', (tester) async {
    await open(tester);
    final entry = window.store.todayEntries.first;
    showEditEntrySheet(inside, entry);
    await settle(tester);
    await type(tester, '99');
    await press(tester, LogicalKeyboardKey.enter);
    expect(dialogOpen(), isFalse);
    expect(
      window.store.todayEntries
          .singleWhere((e) => e.id == entry.id)
          .servingGrams,
      99,
    );
    await tester.pump(const Duration(seconds: 6));
  }, variant: onMac);

  testWidgets('a dialog is ready to type in', (tester) async {
    final desk = await open(tester);
    final dialogs = [
      () => quickAdd(inside, desk.finder),
      () => showEditEntrySheet(inside, window.store.todayEntries.first),
      () => pickFood(inside, desk.finder.source),
      () => createFood(inside, desk.finder),
      () => openRecipe(inside, desk.finder),
      () => editWeightPlan(inside, startOver: true),
    ];
    for (final (i, show) in dialogs.indexed) {
      show();
      await settle(tester);
      expect(focusedField(), isNotNull, reason: 'dialog $i');
      await type(tester, '12');
      expect(focusedField()!.controller.text, '12');
      await press(tester, LogicalKeyboardKey.escape);
      // A search is emptied first, and work isn't thrown away without a
      // question.
      if (dialogOpen()) {
        await press(
          tester,
          i == 2 ? LogicalKeyboardKey.escape : LogicalKeyboardKey.enter,
        );
      }
      expect(dialogOpen(), isFalse, reason: 'dialog $i');
    }
  }, variant: onMac);

  testWidgets('a recipe with work in it asks before it closes', (tester) async {
    final desk = await open(tester);
    final l10n = inside.l10n;
    final question = find.text(l10n.macUnsavedTitle);
    openRecipe(inside, desk.finder);
    await settle(tester);
    await press(tester, LogicalKeyboardKey.escape);
    expect(dialogOpen(), isFalse);

    openRecipe(inside, desk.finder);
    await settle(tester);
    await type(tester, 'Soup');
    await press(tester, LogicalKeyboardKey.escape);
    expect(question, findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    expect(question, findsNothing);
    expect(focusedField()!.controller.text, 'Soup');

    // Next to the dialog.
    await tester.tapAt(const Offset(12, 400));
    await settle(tester);
    expect(question, findsOneWidget);
    await tester.tap(find.text(l10n.macDontSave));
    await settle(tester);
    expect(dialogOpen(), isFalse);
  }, variant: onMac);

  testWidgets('an ingredient is chosen and its grams are ready', (
    tester,
  ) async {
    final desk = await open(tester);
    openRecipe(inside, desk.finder);
    await settle(tester);
    await tester.tap(find.byIcon(Icons.add_rounded).hitTestable().last);
    await settle(tester);
    await type(tester, 'fage');
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    await press(tester, LogicalKeyboardKey.enter);
    expect(find.byType(FoodPanel).hitTestable(), findsNothing);
    final grams = focusedField()!.controller;
    expect(double.tryParse(grams.text), isNotNull);
    expect(
      grams.selection,
      TextSelection(baseOffset: 0, extentOffset: grams.text.length),
    );
  }, variant: onMac);

  testWidgets('files go where the panel said, and a closed panel saves none', (
    tester,
  ) async {
    await open(tester);
    final folder = Directory.systemTemp.createTempSync('plate');
    addTearDown(() => folder.deleteSync(recursive: true));
    addTearDown(() => debugSavePanel = debugFolderPanel = null);
    List<String> files() => [
      for (final f in folder.listSync(recursive: true).whereType<File>())
        f.path.split(Platform.pathSeparator).last,
    ];
    // The disk answers in real time, the rest runs on the clock of the test.
    Future<void> save(Future<void> Function(BuildContext) what) async {
      var done = false;
      unawaited(what(inside).then((_) => done = true));
      while (!done) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      await settle(tester);
    }

    debugSavePanel = (_) async => null;
    debugFolderPanel = () async => null;
    await save(saveBackupFile);
    await save(saveCsvFiles);
    expect(files(), isEmpty);
    expect(find.byType(SnackBar), findsNothing);

    debugSavePanel = (name) async => '${folder.path}/$name';
    debugFolderPanel = () async => folder.path;
    await save(saveBackupFile);
    await save(saveCsvFiles);
    expect(files(), hasLength(4));
    expect(files().where((f) => f.endsWith('.csv')), hasLength(3));

    // A place that cannot be written to is said, not swallowed.
    debugSavePanel = (_) async => '${folder.path}/not/there.json';
    await save(saveBackupFile);
    expect(files(), hasLength(4));
    await tester.pump(const Duration(seconds: 8));
  }, variant: onMac);

  testWidgets('the first start with Return and Escape', (tester) async {
    final window = await pumpMac(
      tester,
      prefs: {},
      home: const OnboardingScreen(),
    );
    await settle(tester, frames: 40);
    int step() => tester.widget<MacOnboarding>(find.byType(MacOnboarding)).step;
    await press(tester, LogicalKeyboardKey.enter);
    await settle(tester, frames: 40);
    expect(step(), 1);
    final calories = find.byType(TextField).first;
    await tester.enterText(calories, '1850');
    await settle(tester);
    await press(tester, LogicalKeyboardKey.escape);
    await settle(tester, frames: 40);
    expect(step(), 0);
    await press(tester, LogicalKeyboardKey.enter);
    await settle(tester, frames: 40);
    await press(tester, LogicalKeyboardKey.enter);
    await settle(tester, frames: 40);
    expect(find.byType(MacShell), findsOneWidget);
    expect(window.store.goals.dailyCalories, 1850);
  }, variant: onMac);
}
