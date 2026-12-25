// The fasting timer in the store: starting, moving, ending and what the
// diary says about it.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/models/fast.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/models/user_profile.dart';
import 'package:simple_plate/services/backup.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';

import '../helpers/ui_harness.dart';

FoodItem _food(String id, double kcal) => FoodItem(
  id: id,
  name: id,
  caloriesPer100: kcal,
  proteinPer100: 0,
  carbsPer100: 0,
  fatPer100: 0,
);

DateTime _ago(int hours, [int minutes = 0]) =>
    DateTime.now().subtract(Duration(hours: hours, minutes: minutes));

UserProfile _person({int age = 30, double kg = 70}) => UserProfile(
  age: age,
  sex: BiologicalSex.female,
  heightCm: 170,
  weightKg: kg,
  activityLevel: ActivityLevel.light,
  weightGoal: WeightGoal.maintain,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FoodStore store;

  /// The same phone after a restart.
  Future<FoodStore> again() async => FoodStore(await StorageService.init());

  setUp(() async {
    mockPlugins();
    SharedPreferences.setMockInitialValues({});
    store = await again();
    await store.setFasting(const FastingSettings(enabled: true));
  });

  test('is off until somebody turns it on', () async {
    SharedPreferences.setMockInitialValues({});
    store = await again();
    expect(store.showFasting, isFalse);
    expect(store.plansReminders, isFalse);
    expect(store.backup().settings!.fasting, isNull);
  });

  test('a fast that is going on survives a restart', () async {
    expect(await store.startFast(_ago(3)), isTrue);
    final fast = store.runningFast!;
    expect(fast.goalHours, 14);
    store = await again();
    expect(store.runningFast, fast);
    expect(store.showFasting, isTrue);
  });

  test('the start can be moved, but not into the last fast', () async {
    await store.startFast(_ago(30));
    await store.endFast(_ago(16));
    await store.startFast(_ago(10));
    expect(await store.startFast(_ago(12)), isTrue);
    expect(store.runningFast!.lengthAt(DateTime.now()).inHours, 12);
    expect(await store.startFast(_ago(17)), isFalse);
    expect(store.runningFast!.lengthAt(DateTime.now()).inHours, 12);
    expect(store.pastFasts, hasLength(1));
  });

  test('ending keeps it, the last one first', () async {
    await store.startFast(_ago(40));
    await store.endFast(_ago(26));
    await store.startFast(_ago(15));
    final kept = await store.endFast(DateTime.now());
    expect(kept!.lengthAt(DateTime.now()).inHours, 15);
    expect(store.runningFast, isNull);
    store = await again();
    expect(store.pastFasts.map((f) => f.lengthAt(DateTime.now()).inHours), [
      15,
      14,
    ]);
  });

  test('less than an hour is not kept, nor more than a day', () async {
    await store.startFast(_ago(0, 40));
    expect(await store.endFast(DateTime.now()), isNull);
    await store.startFast(_ago(50));
    expect(await store.endFast(DateTime.now()), isNull);
    expect(store.pastFasts, isEmpty);
    expect(store.runningFast, isNull);
  });

  test('ending can be taken back, also when nothing was kept', () async {
    for (final hours in [15, 0]) {
      await store.startFast(_ago(hours, 5));
      final running = store.runningFast!;
      await store.endFast(DateTime.now());
      await store.resumeFast(running);
      expect(store.runningFast, running);
      expect(store.pastFasts, isEmpty);
      await store.deleteFast(running);
    }
    // Not when the next one has started in the meantime.
    await store.startFast(_ago(15));
    final first = store.runningFast!;
    await store.endFast(DateTime.now());
    await store.startFast(DateTime.now());
    final second = store.runningFast!;
    await store.resumeFast(first);
    expect(store.runningFast, second);
    expect(store.pastFasts, hasLength(1));
  });

  test('deleting can be taken back', () async {
    await store.startFast(_ago(40));
    await store.endFast(_ago(26));
    final fast = store.pastFasts.single;
    await store.deleteFast(fast);
    expect(store.pastFasts, isEmpty);
    await store.addFast(fast);
    expect((await again()).pastFasts, [fast]);
  });

  test('another goal also counts for the fast that is going on', () async {
    await store.startFast(_ago(3));
    await store.setFastGoal(16);
    expect(store.runningFast!.goalHours, 16);
    expect(store.fasting.goalHours, 16);
    await store.endFast(DateTime.now());
    await store.setFastGoal(12);
    expect(store.pastFasts.single.goalHours, 16);
  });

  test('turning it off ends the fast', () async {
    await store.startFast(_ago(15));
    await store.setFasting(store.fasting.copyWith(enabled: false));
    expect(store.runningFast, isNull);
    expect(store.pastFasts, hasLength(1));
    expect(store.showFasting, isFalse);
  });

  group('food in the diary', () {
    Future<FoodEntry> log(DateTime at, {double kcal = 200}) async {
      await store.logFood(
        _food('$kcal', kcal),
        100,
        MealType.snack,
        at: at,
        promptReview: false,
      );
      return store.allEntries.firstWhere((e) => e.loggedAt == at);
    }

    setUp(() => store.startFast(_ago(10)));

    test('during the fast is noticed, the first time first', () async {
      expect(store.eatenDuringFast, isNull);
      await log(_ago(2));
      final first = await log(_ago(4));
      expect(store.eatenDuringFast, first.loggedAt);
      expect(store.runningFast, isNotNull, reason: 'only the person ends it');
      await store.endFast(first.loggedAt);
      expect(store.pastFasts.single.lengthAt(DateTime.now()).inHours, 6);
      expect(store.eatenDuringFast, isNull);
    });

    test('of dinner, a black coffee or tomorrow does not count', () async {
      await log(_ago(11));
      await log(_ago(9, 20));
      await log(_ago(3), kcal: 2);
      await log(DateTime.now().add(const Duration(hours: 5)));
      expect(store.eatenDuringFast, isNull);
    });

    test('can be waved away, until the next time', () async {
      await log(_ago(4));
      store.goOnFasting();
      expect(store.eatenDuringFast, isNull);
      final next = await log(_ago(1));
      expect(store.eatenDuringFast, next.loggedAt);
    });

    test('stays waved away after a restart and on another phone', () async {
      await log(_ago(4));
      await store.goOnFasting();
      store = await again();
      expect(store.runningFast, isNotNull);
      expect(store.eatenDuringFast, isNull);

      final backup = Backup.decode(store.backup().encode());
      SharedPreferences.setMockInitialValues({});
      store = await again();
      await store.restore(backup);
      expect(store.eatenDuringFast, isNull);

      // Somebody who moves the start is asked again.
      await store.startFast(_ago(8));
      expect(store.eatenDuringFast, isNotNull);
    });
  });

  group('is not there for', () {
    test('children', () async {
      await store.saveUserProfile(_person(age: 16));
      expect(store.fastingBlock, FastingBlock.minor);
      expect(store.showFasting, isFalse);
      await store.saveUserProfile(_person(age: 18));
      expect(store.fastingBlock, isNull);
    });

    test('people who weigh too little, going by the last weigh-in', () async {
      await store.saveUserProfile(_person());
      expect(store.showFasting, isTrue);
      await store.logWeight(50);
      expect(store.fastingBlock, FastingBlock.underweight);
      expect(store.showFasting, isFalse);
      await store.logWeight(60);
      expect(store.showFasting, isTrue);
    });

    test('but a fast that is going on can still be ended', () async {
      await store.startFast(_ago(5));
      await store.saveUserProfile(_person(kg: 50));
      expect(store.showFasting, isTrue);
      await store.endFast(DateTime.now());
      expect(store.showFasting, isFalse);
    });
  });
}
