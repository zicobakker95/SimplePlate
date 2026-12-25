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

  setUp(() async {
    calls.clear();
    messenger.setMockMethodCallHandler(device, (call) async => _iPhone);
    messenger.setMockMethodCallHandler(health, (call) async {
      calls.add(call);
      final now = DateTime.now();
      return switch (call.method) {
        'hasPermissions' => true,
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
