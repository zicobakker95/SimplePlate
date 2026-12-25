// The food search of the Mac without its looks: barcodes, late answers and
// what Return does.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/screens/mac/food_finder.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';

import 'mac_harness.dart';

/// Answers a barcode when the test says so.
class _SlowFoods extends FakeFoods {
  final answers = <Completer<FoodItem?>>[];

  @override
  Future<FoodItem?> lookupBarcode(String code) {
    lookUps.add(code);
    answers.add(Completer());
    return answers.last.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const known = '5201054017432';
  const unknown = '4006381333931';

  late FoodStore store;
  FoodFinder finderWith(FakeFoods foods) {
    final finder = FoodFinder(store, source: foods);
    addTearDown(finder.dispose);
    return finder;
  }

  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    SharedPreferences.setMockInitialValues({});
    store = FoodStore(await StorageService.init());
  });

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('knows a barcode by its length', () {
    for (final code in ['96385074', '036000291452', known, '10012345678902']) {
      expect(FoodFinder.barcodeIn(code), code);
      expect(FoodFinder.hasCheckDigit(code), isTrue, reason: code);
    }
    expect(FoodFinder.barcodeIn('5 201054 017432'), known);
    expect(FoodFinder.barcodeIn('150'), isNull);
    expect(FoodFinder.barcodeIn('150g rice 2026'), isNull);
    expect(FoodFinder.barcodeIn('1234567890'), isNull);
  });

  // An EAN-13 passes through 8 and 12 digits while it is typed.
  test('knows a number that is not finished', () {
    expect(FoodFinder.hasCheckDigit('30176204'), isFalse);
    expect(FoodFinder.hasCheckDigit('301762042200'), isFalse);
    expect(FoodFinder.hasCheckDigit('3017620422003'), isTrue);
  });

  test('a pasted barcode is looked up, not searched', () async {
    final foods = FakeFoods();
    final finder = finderWith(foods);
    finder.input.text = known;
    await Future<void>.delayed(FoodFinder.debounce * 1.5);
    expect(foods.lookUps, [known]);
    expect(foods.searches, isEmpty);
    expect(finder.food?.barcode, known);
  });

  test('Return again after an unknown barcode takes the way out', () async {
    final foods = FakeFoods();
    final finder = finderWith(foods);
    var made = 0;
    finder.input.text = unknown;
    finder.submit();
    await pumpEventQueue();
    expect(finder.outcome, BarcodeOutcome.unknown);
    finder.laidOut([
      ActionPick(
        'create',
        label: '',
        icon: Icons.add_rounded,
        run: () => made++,
      ),
    ]);
    finder.submit();
    expect(made, 1);
    expect(foods.lookUps, [unknown]);
  });

  test('Return again after a lost connection tries again', () async {
    final foods = FakeFoods(offline: true);
    final finder = finderWith(foods);
    finder.input.text = known;
    finder.submit();
    await pumpEventQueue();
    expect(finder.outcome, BarcodeOutcome.unreachable);
    foods.offline = false;
    finder.submit();
    await pumpEventQueue();
    expect(finder.food?.barcode, known);
  });

  test('an answer that comes too late is dropped', () async {
    final foods = _SlowFoods();
    final finder = finderWith(foods);
    finder.input.text = known;
    finder.submit();
    expect(finder.lookingUp, isTrue);
    finder.input.text = 'banana';
    foods.answers.single.complete(FakeFoods.products.first);
    await pumpEventQueue();
    expect(finder.lookingUp, isFalse);
    expect(finder.food, isNull);
  });

  test('a food of your own wins over the database', () async {
    final foods = FakeFoods();
    final finder = finderWith(foods);
    const mine = FoodItem(
      id: 'mine',
      name: 'My yoghurt',
      caloriesPer100: 60,
      proteinPer100: 10,
      carbsPer100: 4,
      fatPer100: 0,
      barcode: known,
      isCustom: true,
    );
    await store.addCustomFood(mine);
    finder.input.text = known;
    finder.submit();
    await pumpEventQueue();
    expect(finder.food?.id, 'mine');
    expect(foods.lookUps, isEmpty);
  });

  test('Return in an untouched list logs nothing', () async {
    final finder = finderWith(FakeFoods());
    finder.start();
    finder.laidOut([
      FoodPick(FakeFoods.products.first, section: 'usual', again: true),
    ]);
    finder.submit();
    finder.submit(again: true);
    await pumpEventQueue();
    expect(finder.food, isNull);
    expect(store.allEntries, isEmpty);
  });
}
