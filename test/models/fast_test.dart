import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/models/fast.dart';

void main() {
  final evening = DateTime(2026, 5, 11, 20);
  DateTime later(int hours, [int minutes = 0]) =>
      evening.add(Duration(hours: hours, minutes: minutes));

  test('counts from the start until the end, or until now', () {
    final fast = Fast(start: evening, goalHours: 14);
    expect(fast.lengthAt(later(3, 20)), const Duration(hours: 3, minutes: 20));
    expect(fast.goalAt, DateTime(2026, 5, 12, 10));
    expect(fast.reachedGoalAt(later(13, 59)), isFalse);
    expect(fast.reachedGoalAt(later(14)), isTrue);
    final ended = fast.copyWith(end: later(15));
    expect(ended.lengthAt(later(90)), const Duration(hours: 15));
    // The clock of the phone went back.
    expect(fast.lengthAt(later(-2)), Duration.zero);
  });

  test('more than a day was forgotten, unless it is over', () {
    final fast = Fast(start: evening, goalHours: 14);
    expect(fast.isForgottenAt(later(24)), isFalse);
    expect(fast.isForgottenAt(later(24, 1)), isTrue);
    expect(fast.copyWith(end: later(14)).isForgottenAt(later(99)), isFalse);
  });

  test('overlap', () {
    Fast fast(int from, [int? to]) => Fast(
      start: later(from),
      end: to == null ? null : later(to),
      goalHours: 14,
    );
    void check(Fast a, Fast b, bool overlaps) {
      expect(a.overlaps(b), overlaps);
      expect(b.overlaps(a), overlaps);
    }

    check(fast(0, 14), fast(14, 20), false);
    check(fast(0, 14), fast(13, 20), true);
    check(fast(0, 14), fast(2, 4), true);
    check(fast(0, 14), fast(13), true);
    check(fast(0, 14), fast(14), false);
    check(fast(0), fast(5), true);
  });

  group('a time on the clock', () {
    final now = DateTime(2026, 5, 12, 0, 30);

    test('was yesterday evening, seen from just after midnight', () {
      expect(Fast.lastTime(20, 0, now), DateTime(2026, 5, 11, 20));
      expect(Fast.lastTime(0, 10, now), DateTime(2026, 5, 12, 0, 10));
      expect(Fast.lastTime(0, 30, now), now);
    });

    test('is the first one after the start', () {
      expect(Fast.nextTime(9, 15, evening), DateTime(2026, 5, 12, 9, 15));
      expect(Fast.nextTime(21, 0, evening), DateTime(2026, 5, 11, 21));
      expect(Fast.nextTime(20, 0, evening), DateTime(2026, 5, 12, 20));
    });

    test('moves the start to the closest one that has passed', () {
      DateTime move(int h, int m, DateTime from) =>
          Fast.closestTime(h, m, start: from, now: now);
      expect(move(19, 0, evening), DateTime(2026, 5, 11, 19));
      expect(
        move(0, 10, DateTime(2026, 5, 11, 23, 50)),
        DateTime(2026, 5, 12, 0, 10),
      );
      expect(
        move(23, 50, DateTime(2026, 5, 12, 0, 10)),
        DateTime(2026, 5, 11, 23, 50),
      );
      // Not yet twenty to one tonight.
      expect(
        move(0, 40, DateTime(2026, 5, 11, 23, 50)),
        DateTime(2026, 5, 11, 0, 40),
      );
    });

    test('is the last one there was when the clock was put back', () {
      final ahead = DateTime(2026, 5, 20, 20);
      DateTime move(int h, int m) =>
          Fast.closestTime(h, m, start: ahead, now: now);
      expect(move(0, 10), DateTime(2026, 5, 12, 0, 10));
      expect(move(8, 0), DateTime(2026, 5, 11, 8));
    });
  });

  test('is kept in the time of the world, not that of the phone', () {
    final fast = Fast(start: evening, end: later(14), goalHours: 16);
    final json = fast.toJson();
    expect(json['start'], endsWith('Z'));
    expect(json['end'], endsWith('Z'));
    expect(Fast.fromJson(json), fast);
    final running = Fast(start: evening, goalHours: 13);
    expect(running.toJson(), isNot(contains('end')));
    expect(Fast.fromJson(running.toJson()), running);
  });

  test('nonsense is refused', () {
    final good = Fast(start: evening, end: later(14), goalHours: 16).toJson();
    for (final wrong in [
      {'start': 'yesterday'},
      {'start': null},
      {'goal_hours': 0},
      {'goal_hours': 25},
      {'goal_hours': '16'},
      {'end': good['start']},
      {'end': 'soon'},
    ]) {
      expect(
        () => Fast.fromJson({...good, ...wrong}),
        throwsA(anything),
        reason: '$wrong',
      );
    }
  });

  test('settings with an unknown goal get the usual one', () {
    const settings = FastingSettings(enabled: true, goalHours: 18);
    expect(FastingSettings.fromJson(settings.toJson()), settings);
    expect(
      FastingSettings.fromJson({'enabled': true, 'goal_hours': 48}),
      const FastingSettings(enabled: true),
    );
    expect(FastingSettings.fromJson(const {}), const FastingSettings());
    expect(Fast.goals, contains(const FastingSettings().goalHours));
  });
}
