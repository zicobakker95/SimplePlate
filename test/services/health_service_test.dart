import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/services/health_service.dart';

/// What the app asks Apple Health / Health Connect, seen at the plugin's
/// channel.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const health = MethodChannel('flutter_health');
  const device = MethodChannel('dev.fluttercommunity.plus/device_info');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  Map<String, Object?> burned(double kcal, String source, DateTime at) => {
    'uuid': '$source-${at.millisecondsSinceEpoch}',
    'value': kcal,
    'date_from': at.millisecondsSinceEpoch,
    'date_to': at.millisecondsSinceEpoch,
    'source_id': source,
    'source_name': source,
  };

  var allowed = (MethodCall call) => true;
  var granted = true;

  setUp(() async {
    calls.clear();
    allowed = (_) => true;
    granted = true;
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    messenger.setMockMethodCallHandler(device, (call) async => _iPhone);
    messenger.setMockMethodCallHandler(health, (call) async {
      calls.add(call);
      final now = DateTime.now();
      return switch (call.method) {
        'hasPermissions' => allowed(call),
        'requestAuthorization' => granted,
        'writeMeal' => true,
        // The same walk, recorded by the phone and by the watch.
        'getData' => [
          burned(280, 'iPhone', now),
          burned(300, 'Apple Watch', now),
        ],
        // The day's total as Health itself shows it.
        'getIntervalData' => [burned(300, 'Apple Watch', now)],
        'delete' || 'writeData' => true,
        _ => null,
      };
    });
    expect(await HealthService.instance.restoreAuthorisation(), isTrue);
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(health, null);
    messenger.setMockMethodCallHandler(device, null);
  });

  test('a walk that phone and watch both recorded counts once', () async {
    expect(await HealthService.instance.fetchCaloriesBurnedToday(), 300);
  });

  test('a day is replaced from midnight to midnight, also when the clock '
      'goes back', () async {
    // 25 October 2026 has 25 hours in most of Europe.
    await HealthService.instance.writeDayNutrition(DateTime(2026, 10, 25), [
      NutritionSample(
        at: DateTime(2026, 10, 25, 23, 30),
        calories: 120,
        protein: 0,
        carbs: 30,
        fat: 0,
      ),
    ]);
    final deleted = calls.where((c) => c.method == 'delete').toList();
    expect(deleted, hasLength(4));
    for (final c in deleted) {
      expect(
        DateTime.fromMillisecondsSinceEpoch(c.arguments['startTime'] as int),
        DateTime(2026, 10, 25),
      );
      expect(
        DateTime.fromMillisecondsSinceEpoch(c.arguments['endTime'] as int),
        DateTime(2026, 10, 26),
      );
    }
    // Only what has a value is written.
    expect(calls.where((c) => c.method == 'writeData'), hasLength(2));
  });

  group('Health Connect', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.android);

    test('is asked for whole meals, not for the types of Apple Health', () async {
      expect(await HealthService.instance.requestPermissions(), isTrue);
      final asked = calls.singleWhere((c) => c.method == 'requestAuthorization');
      final types = (asked.arguments['types'] as List).cast<String>();
      expect(types.where((t) => t.startsWith('DIETARY')), isEmpty);
      final access = Map.fromIterables(
        types,
        asked.arguments['permissions'] as List,
      );
      // 0 reads, 1 writes, 2 does both. The manifest has no permission to
      // read meals.
      expect(access, {
        'ACTIVE_ENERGY_BURNED': 0,
        'WEIGHT': 2,
        'NUTRITION': 1,
      });
    });

    test('gets one record for each food, inside its own day', () async {
      NutritionSample food(DateTime at, double kcal, {double fat = 0}) =>
          NutritionSample(
            at: at,
            calories: kcal,
            protein: 0,
            carbs: 30,
            fat: fat,
          );
      final midnight = DateTime(2026, 12, 25);
      final done = await HealthService.instance.writeDayNutrition(midnight, [
        food(midnight, 120),
        food(DateTime(2026, 12, 25, 23, 59, 59), 300, fat: 12),
        NutritionSample(
          at: midnight,
          calories: 0,
          protein: 0,
          carbs: 0,
          fat: 0,
        ),
      ]);
      expect(done, isTrue);
      final deleted = calls.where((c) => c.method == 'delete');
      expect(deleted.map((c) => c.arguments['dataTypeKey']), ['NUTRITION']);
      expect(calls.where((c) => c.method == 'writeData'), isEmpty);
      // Water or black coffee is no record.
      final meals = calls.where((c) => c.method == 'writeMeal').toList();
      expect(meals.map((c) => c.arguments['calories']), [120, 300]);
      expect(meals.map((c) => c.arguments['fat']), [null, 12]);
      for (final c in meals) {
        final start = c.arguments['start_time'] as int;
        expect(c.arguments['end_time'], greaterThan(start));
        expect(
          DateUtils.dateOnly(DateTime.fromMillisecondsSinceEpoch(start)),
          midnight,
        );
      }
    });

    test('allowing only the meals is enough', () async {
      final health = HealthService.instance;
      allowed = (c) => (c.arguments['types'] as List).single == 'NUTRITION';
      expect(await health.restoreAuthorisation(), isTrue);
      // Asked again, and the rest declined.
      granted = false;
      expect(await health.requestPermissions(), isTrue);

      allowed = (_) => false;
      expect(await health.restoreAuthorisation(), isFalse);
      expect(await health.requestPermissions(), isFalse);
    });
  });
}

/// The plugin wants to know the device before it answers.
const _iPhone = {
  'name': 'iPhone',
  'systemName': 'iOS',
  'systemVersion': '27.1',
  'model': 'iPhone',
  'modelName': 'iPhone',
  'localizedModel': 'iPhone',
  'identifierForVendor': 'test',
  'freeDiskSize': 1,
  'totalDiskSize': 1,
  'isPhysicalDevice': false,
  'physicalRamSize': 1,
  'availableRamSize': 1,
  'isiOSAppOnMac': false,
  'isiOSAppOnVision': false,
  'utsname': {
    'sysname': 'Darwin',
    'nodename': 'iPhone',
    'release': '27',
    'version': '27',
    'machine': 'iPhone',
  },
};
