// The main task without a mouse, and the shortcuts of the window.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/serving_unit.dart';
import 'package:simple_plate/screens/mac/mac_desk.dart';
import 'package:simple_plate/screens/mac/mac_meals.dart';
import 'package:simple_plate/screens/mac/mac_today.dart';
import 'package:simple_plate/ui/kit.dart';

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

bool searching(WidgetTester tester) =>
    tester.widget<TextField>(_search).focusNode!.hasFocus;

MacDesk deskOf(WidgetTester tester) =>
    tester.element(find.byType(MacToday, skipOffstage: false)).read<MacDesk>();

void main() {
  setUpAll(loadUiFonts);

  testWidgets('a food is found, weighed and added with the keyboard', (
    tester,
  ) async {
    final window = await pumpMac(tester);
    final before = window.store.todayEntries.length;
    await press(tester, LogicalKeyboardKey.keyF, command: true);
    expect(searching(tester), isTrue);
    await type(tester, 'plain yogh');
    await press(tester, LogicalKeyboardKey.enter);
    final amount = focusedField()!.controller;
    expect(
      amount.selection,
      TextSelection(baseOffset: 0, extentOffset: amount.text.length),
      reason: 'a number replaces the amount of last time',
    );
    // It started on one serving, and 200 of those is no yoghurt.
    await type(tester, '200');
    await press(tester, LogicalKeyboardKey.enter);
    expect(window.store.todayEntries, hasLength(before + 1));
    final entry = window.store.allEntries.last;
    expect(entry.foodName, contains('yoghurt'));
    expect(entry.servingGrams, 200);
    expect(entry.unit, ServingUnit.grams);
    // Ready for the next one.
    expect(searching(tester), isTrue);
    expect(focusedField()!.controller.text, isEmpty);
  }, variant: onMac);

  testWidgets('a letter typed anywhere starts the search', (tester) async {
    await pumpMac(tester);
    expect(searching(tester), isFalse);
    await press(tester, LogicalKeyboardKey.keyB);
    expect(searching(tester), isTrue);
    expect(focusedField()!.controller.text, 'b');
    expect(focusedField()!.controller.selection.baseOffset, 1);
  }, variant: onMac);

  testWidgets('arrows choose, command and Return add as last time', (
    tester,
  ) async {
    final window = await pumpMac(tester);
    await press(tester, LogicalKeyboardKey.keyF, command: true);
    await type(tester, 'yogh');
    final finder = deskOf(tester).finder;
    final first = finder.current!.id;
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(finder.current!.id, isNot(first));
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(finder.current!.id, first);
    final before = window.store.todayEntries.length;
    await press(tester, LogicalKeyboardKey.enter, command: true);
    expect(window.store.todayEntries, hasLength(before + 1));
    expect(window.store.allEntries.last.foodName, 'Greek yoghurt');
    expect(window.store.allEntries.last.servingGrams, 170);
  }, variant: onMac);

  testWidgets('a scanner types the digits and Return', (tester) async {
    final window = await pumpMac(tester);
    await press(tester, LogicalKeyboardKey.digit5);
    expect(focusedField()!.controller.text, '5');
    tester.testTextInput.enterText('5201054017432');
    await press(tester, LogicalKeyboardKey.enter);
    expect(window.foods.lookUps, ['5201054017432']);
    expect(window.foods.searches, isEmpty);
    expect(deskOf(tester).finder.food!.name, 'Total 0% Greek yoghurt');
    await press(tester, LogicalKeyboardKey.enter);
    final entry = window.store.allEntries.last;
    expect(entry.foodName, 'Total 0% Greek yoghurt');
    expect(entry.servingGrams, 170);
  }, variant: onMac);

  testWidgets('"150g" is an amount in grams', (tester) async {
    final window = await pumpMac(tester);
    await press(tester, LogicalKeyboardKey.keyF, command: true);
    await type(tester, 'low-fat yogh');
    await press(tester, LogicalKeyboardKey.enter);
    await type(tester, '15');
    await type(tester, '15g');
    expect(focusedField()!.controller.text, '15');
    await press(tester, LogicalKeyboardKey.enter);
    expect(window.store.allEntries.last.servingGrams, 15);
  }, variant: onMac);

  testWidgets('Escape goes back one step at a time', (tester) async {
    await pumpMac(tester);
    final finder = deskOf(tester).finder;
    await press(tester, LogicalKeyboardKey.keyF, command: true);
    await type(tester, 'yogh');
    await press(tester, LogicalKeyboardKey.enter);
    expect(finder.food, isNotNull);
    await press(tester, LogicalKeyboardKey.escape);
    expect(finder.food, isNull);
    expect(finder.input.text, 'yogh');
    await press(tester, LogicalKeyboardKey.escape);
    expect(finder.input.text, isEmpty);
    expect(finder.open, isTrue);
    await press(tester, LogicalKeyboardKey.escape);
    expect(finder.open, isFalse);
  }, variant: onMac);

  testWidgets('days and sections have their shortcuts', (tester) async {
    await pumpMac(tester);
    final desk = deskOf(tester);
    await press(tester, LogicalKeyboardKey.bracketLeft, command: true);
    await press(tester, LogicalKeyboardKey.bracketLeft, command: true);
    final now = DateTime.now();
    expect(desk.shownDay, DateTime(now.year, now.month, now.day - 2));
    await press(tester, LogicalKeyboardKey.bracketRight, command: true);
    expect(desk.shownDay, DateTime(now.year, now.month, now.day - 1));
    await press(tester, LogicalKeyboardKey.digit2, command: true);
    expect(desk.section, MacSection.history);
    await press(tester, LogicalKeyboardKey.digit3, command: true);
    expect(desk.section, MacSection.goals);
    await press(tester, LogicalKeyboardKey.comma, command: true);
    expect(desk.section, MacSection.settings);
    await press(tester, LogicalKeyboardKey.keyT, command: true);
    expect(desk.section, MacSection.today);
    expect(desk.isToday, isTrue);
    await press(tester, LogicalKeyboardKey.bracketRight, command: true);
    expect(desk.isToday, isTrue, reason: 'tomorrow is not there yet');
  }, variant: onMac);

  testWidgets('food for an earlier day lands on that day', (tester) async {
    final window = await pumpMac(tester);
    await press(tester, LogicalKeyboardKey.bracketLeft, command: true);
    final day = deskOf(tester).shownDay;
    final before = window.store.entriesForDay(day).length;
    await press(tester, LogicalKeyboardKey.keyF, command: true);
    await type(tester, 'banana');
    await press(tester, LogicalKeyboardKey.enter);
    await press(tester, LogicalKeyboardKey.enter);
    expect(window.store.entriesForDay(day), hasLength(before + 1));
  }, variant: onMac);

  testWidgets('Tab reaches the whole window', (tester) async {
    await pumpMac(tester);
    final seen = <String>{};
    for (var i = 0; i < 80; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final context = FocusManager.instance.primaryFocus!.context!;
      final pressable = context.findAncestorWidgetOfExactType<Pressable>();
      if (pressable?.semanticLabel case final label?) seen.add(label);
      if (focusedField() != null) seen.add('search');
    }
    printOnFailure('$seen');
    expect(FocusManager.instance.highlightMode, FocusHighlightMode.traditional);
    expect(seen, containsAll(['History', 'Settings', 'search']));
  }, variant: onMac);

  testWidgets('the menu bar does what its shortcuts do', (tester) async {
    await pumpMac(tester);
    final desk = deskOf(tester);
    Future<void> menu(String command) async {
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'platesimple/mac',
        const StandardMethodCodec().encodeMethodCall(MethodCall(command)),
        (_) {},
      );
      await settle(tester);
    }

    await menu('history');
    expect(desk.section, MacSection.history);
    await menu('previousDay');
    expect(desk.section, MacSection.today);
    expect(desk.isToday, isFalse);
    await menu('goToToday');
    expect(desk.isToday, isTrue);
    await menu('logFood');
    expect(searching(tester), isTrue);
    await menu('quickAdd');
    expect(find.text('Quick add calories'), findsWidgets);
    // A dialog is in front now.
    await menu('goals');
    expect(desk.section, MacSection.today);
    await press(tester, LogicalKeyboardKey.escape);
    await menu('goals');
    expect(desk.section, MacSection.goals);
  }, variant: onMac);

  testWidgets('the meal keeps to the moment it was chosen for', (tester) async {
    final window = await pumpMac(tester);
    final desk = deskOf(tester)..addFood(meal: MealType.dinner);
    await settle(tester);
    expect(searching(tester), isTrue);
    await type(tester, 'banana');
    await press(tester, LogicalKeyboardKey.enter, command: true);
    expect(window.store.allEntries.last.meal, MealType.dinner);
    expect(desk.finder.meal, MealType.dinner);
  }, variant: onMac);

  for (final size in macSizes.take(3)) {
    testWidgets(
      'an added food shows, above its toast, at ${size.width.round()}',
      (tester) async {
        await pumpMac(tester, size: size, prefs: diaryPrefs());
        final desk = deskOf(tester)..step(-1);
        await settle(tester);
        desk.addFood(meal: MealType.snack);
        await settle(tester);
        await type(tester, 'lentil');
        await press(tester, LogicalKeyboardKey.enter, command: true);

        final toast = tester.getRect(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.byType(Material),
          ).first,
        );
        final row = tester.getRect(
          find
              .descendant(
                of: find.byType(MacMealCard),
                matching: find.text('Lentil soup'),
              )
              .last,
        );
        expect(row.bottom, lessThan(toast.top));
        expect(row.top, greaterThan(0));
        final meals = tester.getRect(find.byType(MacMealCard).last);
        expect(toast.left, greaterThanOrEqualTo(meals.left - 1));
        expect(toast.right, lessThanOrEqualTo(meals.right + 1));
      },
      variant: onMac,
    );
  }
}
