// The backup file and what restoring it does to the data on the phone.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/models/fast.dart';
import 'package:simple_plate/models/food_entry.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/models/meal_reminders.dart';
import 'package:simple_plate/models/nutrition_goals.dart';
import 'package:simple_plate/models/recipe.dart';
import 'package:simple_plate/models/user_profile.dart';
import 'package:simple_plate/models/weight_plan.dart';
import 'package:simple_plate/services/backup.dart';
import 'package:simple_plate/services/food_store.dart';
import 'package:simple_plate/services/storage_service.dart';
import 'package:simple_plate/utils/weight_math.dart';

import '../helpers/ui_harness.dart';

const _bread = FoodItem(
  id: 'bread',
  name: 'Bread',
  caloriesPer100: 240,
  proteinPer100: 11,
  carbsPer100: 40,
  fatPer100: 3,
);

String _day(DateTime d) => d.toIso8601String().substring(0, 10);

DateTime _daysAgo(int n) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - n, 12);
}

FoodEntry _entry(String id, DateTime at, {double grams = 100}) => FoodEntry(
  id: id,
  foodItemId: 'bread',
  foodName: 'Bread',
  servingGrams: grams,
  caloriesPer100: 240,
  proteinPer100: 11,
  carbsPer100: 40,
  fatPer100: 3,
  meal: MealType.lunch,
  loggedAt: at,
);

/// A phone with [prefs] on it.
Future<FoodStore> _phone([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  return FoodStore(await StorageService.init());
}

/// A well-used phone, with every setting different from the standard.
Future<FoodStore> _oldPhone() async {
  final store = await _phone(seededPrefs());
  await store.saveUserProfile(
    const UserProfile(
      age: 34,
      sex: BiologicalSex.female,
      heightCm: 171,
      weightKg: 68.5,
      activityLevel: ActivityLevel.light,
      weightGoal: WeightGoal.lose,
    ),
  );
  await store.setWeightPlan(
    WeightPlan(
      targetKg: 64,
      startKg: 70.5,
      startedAt: _daysAgo(20),
      weeklyKg: 0.5,
      checkedAt: _daysAgo(6),
    ),
  );
  await store.setWeightUnit(WeightUnit.lb);
  await store.setWaterSettings(enabled: true, goal: 11);
  await store.setReminder(enabled: true, hour: 18, minute: 45);
  await store.setMealReminders(
    MealReminders().change(
      MealType.lunch,
      enabled: true,
      time: (hour: 12, minute: 20),
    ),
  );
  await store.setFasting(
    const FastingSettings(enabled: true, goalHours: 16, notify: true),
  );
  await store.addFast(
    Fast(
      start: _daysAgo(2),
      end: _daysAgo(2).add(const Duration(hours: 15)),
      goalHours: 14,
    ),
  );
  await store.startFast(DateTime.now().subtract(const Duration(hours: 3)));
  await (await StorageService.init()).setThemeMode('dark');
  return store;
}

/// Everything in [backup] except the moment it was made.
Map<String, dynamic> _content(Backup backup) =>
    (jsonDecode(backup.encode()) as Map<String, dynamic>)
      ..remove('exported_at');

BackupProblem? _problem(String text) {
  try {
    Backup.decode(text);
    return null;
  } on BackupException catch (e) {
    return e.problem;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(mockPlugins);

  group('the file', () {
    test('has everything the app keeps', () async {
      final file = _content((await _oldPhone()).backup());
      expect(file['app'], 'PlateSimple');
      expect(file['format'], 1);
      for (final key in [
        'food_entries',
        'weight_log',
        'activities',
        'favourites',
        'recents',
        'custom_foods',
        'recipes',
        'fasts',
      ]) {
        expect(file[key], isNotEmpty, reason: key);
      }
      expect(file['streak'], {'days': 12, 'last_logged': _day(DateTime.now())});
      expect(file['water'], {'day': _day(DateTime.now()), 'glasses': 5});
      expect(file['settings'], {
        'goals': isNotEmpty,
        'profile': containsPair('age', 34),
        'weight_plan': {
          'targetKg': 64.0,
          'startKg': 70.5,
          'startedAt': _daysAgo(20).toIso8601String(),
          'weeklyKg': 0.5,
          'checkedAt': _daysAgo(6).toIso8601String(),
        },
        'weight_unit': 'lb',
        'theme_mode': 'dark',
        'water': {'enabled': true, 'goal': 11},
        'reminder': {'enabled': true, 'hour': 18, 'minute': 45},
        'meal_reminders': {
          'breakfast': {'enabled': false, 'hour': 9, 'minute': 0},
          'lunch': {'enabled': true, 'hour': 12, 'minute': 20},
          'dinner': {'enabled': false, 'hour': 19, 'minute': 0},
        },
        'fasting': {'enabled': true, 'goal_hours': 16, 'notify': true},
      });
    });

    test('comes back the way it was written', () async {
      final backup = (await _oldPhone()).backup();
      final read = Backup.decode(backup.encode());
      expect(_content(read), _content(backup));
      expect(read.createdAt, backup.createdAt);
      expect(read.unreadable, 0);
    });

    test('of a phone without a profile keeps that open', () async {
      final read = Backup.decode((await _phone()).backup().encode());
      expect(read.isEmpty, isTrue);
      expect(read.settings!.goals, isNotNull);
      expect(read.settings!.profile, isNull);
    });

    test('of version 2.3 and older can be read', () {
      final entry = _entry('e1', _daysAgo(3)).toJson()
        ..remove('servingSizeGrams');
      final read = Backup.decode(
        jsonEncode({
          'exported_at': '2026-05-02T09:30:00.000',
          'food_entries': [entry],
          'weight_log': [
            {'id': 'w1', 'kg': 80.5, 'loggedAt': '2026-05-01T08:00:00.000'},
          ],
          'activities': [
            {
              'id': 'a1',
              'name': 'Cycling',
              'caloriesBurned': 260,
              'durationMinutes': 35,
              'loggedAt': '2026-05-01T18:00:00.000',
            },
          ],
        }),
      );
      expect(read.createdAt, DateTime(2026, 5, 2, 9, 30));
      expect(read.entries.single.id, 'e1');
      expect(read.weightLog.single.kg, 80.5);
      expect(read.activities.single.caloriesBurned, 260);
      expect(read.recipes, isEmpty);
      expect(read.settings, isNull);
      expect(read.unreadable, 0);
    });

    test('that is something else is refused', () {
      for (final text in [
        '',
        'not json',
        '[]',
        '42',
        'null',
        '{}',
        '{"food_entries": "none"}',
        '{"name": "another app", "items": []}',
      ]) {
        expect(_problem(text), BackupProblem.notABackup, reason: text);
      }
    });

    test('of a newer format is refused, a newer key is not', () {
      expect(
        _problem('{"format": 2, "food_entries": []}'),
        BackupProblem.tooNew,
      );
      expect(
        _problem('{"format": 1, "food_entries": [], "moods": [1]}'),
        isNull,
      );
    });

    test('with a few broken items keeps the good ones', () {
      final read = Backup.decode(
        jsonEncode({
          'format': 1,
          'food_entries': [
            _entry('e1', _daysAgo(1)).toJson(),
            {'id': 'e2'},
            'three',
            null,
          ],
          'weight_log': 'gone',
          'recipes': [
            {'id': 'r1'},
          ],
          'fasts': [
            {
              'start': '2026-05-01T19:00:00.000Z',
              'end': '2026-05-02T09:00:00.000Z',
              'goal_hours': 14,
            },
            {'start': '2026-05-03T19:00:00.000Z', 'goal_hours': 400},
          ],
          'streak': [1, 2],
          'water': {'day': 'yesterday', 'glasses': -4},
          'settings': {
            'goals': {'dailyCalories': 'many'},
            'weight_plan': {
              'targetKg': 6400,
              'startKg': 70,
              'startedAt': '2026-05-01T08:00:00.000',
              'weeklyKg': 0.5,
            },
            'weight_unit': 'stone',
            'theme_mode': 7,
            'water': {'enabled': true, 'goal': 900},
            'reminder': {'enabled': true, 'hour': 26, 'minute': 0},
            'meal_reminders': ['lunch'],
            'fasting': 'often',
          },
        }),
      );
      expect(read.entries.map((e) => e.id), ['e1']);
      expect(read.fasts, hasLength(1));
      expect(read.unreadable, 5);
      expect(read.streak, 0);
      expect(read.waterDay, isNull);
      expect(read.waterGlasses, 0);
      final s = read.settings!;
      expect([
        s.goals,
        s.weightPlan,
        s.weightUnit,
        s.themeMode,
        s.water,
        s.reminder,
        s.mealReminders,
        s.fasting,
      ], everyElement(isNull));
    });

    test(
      'with numbers and days that cannot be kept leaves those out',
      () async {
        String item(FoodEntry e) => jsonEncode(e.toJson());
        final endless = item(_entry('e2', _daysAgo(1), grams: 777));
        final read = Backup.decode('''
{
  "food_entries": [
    ${item(_entry('e1', _daysAgo(1)))},
    ${endless.replaceFirst('777.0', '1e999')},
    ${item(_entry('e3', DateTime(1, 1, 1)))},
    ${item(_entry('e4', DateTime(12026, 1, 1)))}
  ],
  "recipes": [
    {"id": "r1", "name": "Soup", "servings": 2, "ingredients": [
      {"item": ${jsonEncode(_bread.toJson())}, "grams": 1e999}
    ]}
  ],
  "weight_log": [{"id": "w1", "kg": 1e999, "loggedAt": "2026-05-01T08:00:00.000"}],
  "settings": {
    "profile": {"age": 30, "sex": "male", "heightCm": 1e999, "weightKg": 80,
      "activityLevel": "light", "weightGoal": "lose"}
  }
}''');
        expect(read.entries.map((e) => e.id), ['e1']);
        expect(read.recipes, isEmpty);
        expect(read.weightLog, isEmpty);
        expect(read.settings!.profile, isNull);
        expect(read.unreadable, 5);

        // What is left can be kept, and written again.
        final phone = await _phone();
        await phone.restore(read);
        expect(phone.streak, 1);
        expect(Backup.decode(phone.backup().encode()).unreadable, 0);
      },
    );

    test('with a recipe of 0 servings gives one of 1', () {
      final read = Recipe.fromJson({
        'id': 'r1',
        'name': 'Soup',
        'servings': 0,
        'ingredients': [
          {'item': _bread.toJson(), 'grams': 100},
        ],
      });
      expect(read.servings, 1);
      expect(read.toFoodItem().caloriesPer100.isFinite, isTrue);
    });
  });

  group('restoring', () {
    test('on a new phone brings everything over, for good', () async {
      final backup = (await _oldPhone()).backup();
      final phone = await _phone();
      await phone.restore(Backup.decode(backup.encode()));
      expect(_content(phone.backup()), _content(backup));

      // What was written to the phone, not only what is in memory.
      final again = FoodStore(await StorageService.init());
      expect(_content(again.backup()), _content(backup));
    });

    test('twice changes nothing', () async {
      final backup = (await _oldPhone()).backup();
      final phone = await _phone();
      await phone.restore(backup);
      final once = _content(phone.backup());
      await phone.restore(backup);
      expect(_content(phone.backup()), once);
      expect(backup.newFor(phone.backup()).isEmpty, isTrue);
    });

    test('a file that has an item twice adds it once', () async {
      final phone = await _phone();
      final entry = _entry('e1', _daysAgo(1));
      await phone.restore(Backup(entries: [entry, entry]));
      expect(phone.allEntries, hasLength(1));
    });

    test('keeps what is on the phone, also what was changed since', () async {
      final phone = await _phone();
      await phone.logFood(_bread, 80, MealType.lunch);
      final mine = phone.allEntries.single;
      await phone.restore(
        Backup(
          entries: [
            _entry(mine.id, mine.loggedAt, grams: 500),
            _entry('older', _daysAgo(2)),
          ],
        ),
      );
      expect(phone.allEntries, hasLength(2));
      expect(phone.todayEntries.single.servingGrams, 80);
    });

    test('a fast that overlaps one of the phone is left out', () async {
      DateTime at(int hoursAgo) =>
          DateTime.now().subtract(Duration(hours: hoursAgo));
      Fast fast(int from, [int? to]) =>
          Fast(start: at(from), end: to == null ? null : at(to), goalHours: 14);
      final phone = await _phone();
      await phone.addFast(fast(60, 46));
      await phone.startFast(at(5));
      await phone.restore(
        Backup(
          // Overlaps, fits, was still going on, was going on for ages.
          fasts: [fast(70, 58), fast(90, 75), fast(4), fast(200)],
        ),
      );
      expect(phone.pastFasts, hasLength(2));
      expect(phone.runningFast!.start, isNot(at(4)));
    });

    test('a weight from Health is not added a second time', () async {
      final at = _daysAgo(4).toIso8601String();
      final phone = await _phone({
        'sp.weightLog.v1': [
          jsonEncode({'id': 'here', 'kg': 71.2, 'loggedAt': at}),
        ],
      });
      await phone.restore(
        Backup.decode(
          jsonEncode({
            'food_entries': <Object>[],
            'weight_log': [
              {'id': 'there', 'kg': 71.2, 'loggedAt': at},
              {'id': 'other', 'kg': 70.9, 'loggedAt': at},
            ],
          }),
        ),
      );
      expect(phone.weightLog.map((w) => w.id), ['here', 'other']);
    });

    test('without the settings leaves those of the phone', () async {
      final backup = (await _oldPhone()).backup();
      final phone = await _phone();
      final before = _content(phone.backup())['settings'];
      await phone.restore(backup.newFor(phone.backup(), settings: false));
      expect(_content(phone.backup())['settings'], before);
      expect(phone.allEntries, hasLength(backup.entries.length));
    });

    test('settings the file does not have stay as they are', () async {
      final phone = await _oldPhone();
      await phone.restore(
        const Backup(settings: BackupSettings(weightUnit: 'kg')),
      );
      expect(phone.weightUnit, WeightUnit.kg);
      expect(phone.goals.dailyCalories, 2100);
      expect(phone.userProfile!.age, 34);
      expect(phone.weightPlan!.targetKg, 64);
      expect(phone.waterGoal, 11);
      expect(phone.reminderHour, 18);
      expect(phone.mealReminders!.on, [MealType.lunch]);
    });

    test('takes the higher water count of today only', () async {
      final today = _day(DateTime.now());
      final phone = await _phone();
      await phone.restore(Backup(waterDay: _day(_daysAgo(1)), waterGlasses: 9));
      expect(phone.waterGlasses, 0);
      await phone.restore(Backup(waterDay: today, waterGlasses: 3));
      expect(phone.waterGlasses, 3);
      await phone.restore(Backup(waterDay: today, waterGlasses: 2));
      expect(phone.waterGlasses, 3);
    });

    test('tells the home screen widget', () async {
      final saved = <String, Object?>{};
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('home_widget'), (
            call,
          ) async {
            if (call.method == 'saveWidgetData') {
              final args = call.arguments as Map;
              saved['${args['id']}'] = args['data'];
            }
            return true;
          });
      final phone = await _phone();
      await phone.restore(
        Backup(
          entries: [_entry('e1', DateTime.now())],
          settings: const BackupSettings(
            goals: NutritionGoals(
              dailyCalories: 1850,
              proteinGrams: 120,
              carbsGrams: 200,
              fatGrams: 60,
            ),
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(saved['net'], 240);
      expect(saved['goal_calories'], 1850);
    });
  });

  group('the streak after restoring', () {
    /// A phone with [streak] until [last] and entries on [days] days ago.
    Future<FoodStore> phone(int streak, int? last, List<int> days) => _phone({
      'sp.streak.v1': streak,
      if (last != null) 'sp.lastLogged.v1': _day(_daysAgo(last)),
      'sp.entries.v1': [
        for (final d in days) jsonEncode(_entry('p$d', _daysAgo(d)).toJson()),
      ],
    });

    test('on a new phone is that of the backup', () async {
      final p = await phone(0, null, []);
      await p.restore(
        Backup(
          streak: 40,
          lastLogged: _day(_daysAgo(1)),
          entries: [_entry('b1', _daysAgo(1))],
        ),
      );
      expect(p.streak, 40);
    });

    test('goes on when the phone took over where the backup ended', () async {
      final p = await phone(2, 0, [0, 1]);
      await p.restore(
        Backup(
          streak: 3,
          lastLogged: _day(_daysAgo(2)),
          entries: [
            for (final d in [2, 3, 4]) _entry('b$d', _daysAgo(d)),
          ],
        ),
      );
      expect(p.streak, 5);
    });

    test('of an old backup does not come back to life', () async {
      final p = await phone(0, null, []);
      await p.restore(
        Backup(
          streak: 40,
          lastLogged: _day(_daysAgo(20)),
          entries: [_entry('b1', _daysAgo(20))],
        ),
      );
      expect(p.streak, 0);
    });

    test('never gets shorter', () async {
      final p = await phone(12, 0, [0, 1]);
      await p.restore(
        Backup(
          streak: 3,
          lastLogged: _day(_daysAgo(0)),
          entries: [_entry('b2', _daysAgo(2))],
        ),
      );
      expect(p.streak, 12);
    });

    test('takes no day that is still to come', () async {
      final p = await phone(2, 0, [0, 1]);
      await p.restore(
        Backup(
          streak: 9,
          lastLogged: _day(_daysAgo(-3)),
          entries: [_entry('b1', _daysAgo(-3))],
        ),
      );
      expect(p.streak, 2);
    });

    test('is counted from the diary for an older export', () async {
      final p = await phone(0, null, []);
      await p.restore(
        Backup(
          entries: [
            for (final d in [0, 1, 2]) _entry('b$d', _daysAgo(d)),
          ],
        ),
      );
      expect(p.streak, 3);
    });
  });
}
