// Open Food Facts is filled in by volunteers and scanners: values are missing,
// in kilojoules, or plain wrong. None of that may end up in somebody's day.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/services/database.dart';
import 'package:simple_plate/services/food_cache.dart';
import 'package:simple_plate/services/food_search_service.dart';
import 'package:simple_plate/services/openfoodfacts_service.dart';

const _full = {
  'energy-kcal_100g': 89,
  'proteins_100g': 1.1,
  'carbohydrates_100g': 23,
  'fat_100g': 0.3,
};

FoodItem _parse(Map<String, dynamic> nutriments) =>
    OpenFoodFactsService.parseProduct('1', {
      'product_name': 'Thing',
      'nutriments': nutriments,
    });

OpenFoodFactsService _answering(String body, [int status = 200]) =>
    OpenFoodFactsService(
      client: MockClient(
        (_) async => http.Response(
          body,
          status,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      ),
    );

void main() {
  group('nutrition values', () {
    test('a product that only states kilojoules gets its calories', () {
      final kj = _parse({..._full, 'energy-kj_100g': 1046}
        ..remove('energy-kcal_100g'));
      expect(kj.caloriesPer100, closeTo(250, 0.1));
      expect(kj.hasCompleteNutrition, isTrue);

      final plain = _parse({'energy_100g': '1046'});
      expect(plain.caloriesPer100, closeTo(250, 0.1));
      expect(plain.hasCompleteNutrition, isFalse);
    });

    test('stated calories win over kilojoules', () {
      final item = _parse({..._full, 'energy-kj_100g': 9999});
      expect(item.caloriesPer100, 89);
    });

    test('impossible values count as not stated', () {
      final item = _parse({
        'energy-kcal_100g': 25000,
        'proteins_100g': -4,
        'carbohydrates_100g': 900,
        'fat_100g': 'NaN',
      });
      expect(item.caloriesPer100, 0);
      expect(item.proteinPer100, 0);
      expect(item.carbsPer100, 0);
      expect(item.fatPer100, 0);
      expect(item.hasCompleteNutrition, isFalse);
      expect(item.hasKnownCalories, isFalse);
    });

    test('pure oil and water are both fine', () {
      final oil = _parse({
        'energy-kcal_100g': 900,
        'proteins_100g': 0,
        'carbohydrates_100g': 0,
        'fat_100g': 100,
      });
      expect(oil.caloriesPer100, 900);
      expect(oil.fatPer100, 100);

      final water = _parse({
        'energy-kcal_100g': 0,
        'proteins_100g': 0,
        'carbohydrates_100g': 0,
        'fat_100g': 0,
      });
      expect(water.hasKnownCalories, isTrue);
    });
  });

  group('search', () {
    test('one malformed product does not take the others down', () async {
      final svc = _answering(jsonEncode({
        'products': [
          {'code': 123, 'product_name': 5, 'brands': [], 'nutriments': []},
          'nonsense',
          {'code': '2', 'product_name': 'Banana', 'nutriments': _full},
          {'code': '3', 'brands': 'No name', 'nutriments': _full},
        ],
      }));
      final items = await svc.search('banana');
      expect(items.map((i) => i.name), contains('Banana'));
      expect(items.map((i) => i.name), isNot(contains('')));
      expect(items.map((i) => i.name), isNot(contains('Unknown')));
    });
  });

  group('barcode', () {
    test('an unknown barcode is "not found", although that is a 404', () async {
      // The live answer for 8710400000006 on 25 December 2026.
      final svc = _answering(
        '{"code":"8710400000006","status":0,"status_verbose":"product not found"}',
        404,
      );
      expect(await svc.fetchByBarcode('8710400000006'), isNull);
    });

    test('any other 404 is an error, so nobody hears "not found"', () {
      expect(
        _answering('<html>Not Found</html>', 404).fetchByBarcode('1'),
        throwsA(isA<OpenFoodFactsException>()),
      );
    });

    test('a product without a name shows its brand, or else its code', () async {
      final brand = await _answering(jsonEncode({
        'status': 1,
        'product': {'brands': 'Calvé', 'nutriments': _full},
      })).fetchByBarcode('123');
      expect(brand!.name, 'Calvé');

      final code = await _answering(jsonEncode({
        'status': 1,
        'product': {'product_name': ' ', 'nutriments': _full},
      })).fetchByBarcode('123');
      expect(code!.name, '123');
    });
  });

  group('barcode cache', () {
    late AppDatabase db;
    late FoodCache cache;
    setUp(() {
      db = AppDatabase.withExecutor(NativeDatabase.memory());
      cache = FoodCache(db);
    });
    tearDown(() => db.close());

    FoodSearchService service(http.Response Function() answer) =>
        FoodSearchService(
          api: OpenFoodFactsService(client: MockClient((_) async => answer())),
          cache: cache,
        );

    String product(Map<String, Object> nutriments) => jsonEncode({
      'status': 1,
      'product': {'product_name': 'Soup', 'nutriments': nutriments},
    });

    test('a product without calories is asked for again next time', () async {
      var body = product({});
      final svc = service(() => http.Response(body, 200));
      expect((await svc.lookupBarcode('123'))!.hasKnownCalories, isFalse);

      body = product(_full);
      expect((await svc.lookupBarcode('123'))!.caloriesPer100, 89);
    });

    test('an old "0 kcal" from the cache is still used offline', () async {
      const empty = FoodItem(
        id: '123',
        name: 'Soup',
        caloriesPer100: 0,
        proteinPer100: 0,
        carbsPer100: 0,
        fatPer100: 0,
        hasCompleteNutrition: false,
      );
      await cache.putBarcode('123', empty);

      final offline = service(() => http.Response('boom', 503));
      expect((await offline.lookupBarcode('123'))!.name, 'Soup');

      final online = service(() => http.Response(product(_full), 200));
      expect((await online.lookupBarcode('123'))!.caloriesPer100, 89);
    });

    test('a known product is not looked up twice', () async {
      var asked = 0;
      final svc = service(() {
        asked++;
        return http.Response(product(_full), 200);
      });
      await svc.lookupBarcode('123');
      await svc.lookupBarcode('123');
      expect(asked, 1);
    });
  });
}
