/// The hours somebody ate nothing, from [start] until [end] or still going on.
class Fast {
  const Fast({
    required this.start,
    this.end,
    required this.goalHours,
    this.notEaten = const [],
  });

  /// The goals to choose from. Nothing of a day or longer: that takes a
  /// doctor, not an app.
  static const goals = [12, 13, 14, 16, 18];

  /// A shorter one was started by mistake, or stopped right away.
  static const shortest = Duration(hours: 1);

  /// Whoever goes on for longer than this forgot to stop the timer.
  static const longest = Duration(hours: 24);

  final DateTime start;

  /// Null for the one that is still going on.
  final DateTime? end;
  final int goalHours;

  /// The entries in the diary that somebody said don't end it, by id. Only
  /// means something while it is going on.
  final List<String> notEaten;

  bool get isRunning => end == null;
  DateTime get goalAt => start.add(Duration(hours: goalHours));

  /// How long it took, or has taken at [now]. Never less than nothing, also
  /// when the clock of the phone went back.
  Duration lengthAt(DateTime now) {
    final length = (end ?? now).difference(start);
    return length.isNegative ? Duration.zero : length;
  }

  bool reachedGoalAt(DateTime now) =>
      lengthAt(now) >= Duration(hours: goalHours);

  bool isForgottenAt(DateTime now) => isRunning && lengthAt(now) > longest;

  /// Whether there is a moment that is part of both.
  bool overlaps(Fast other) =>
      (other.end?.isAfter(start) ?? true) &&
      (end?.isAfter(other.start) ?? true);

  Fast copyWith({
    DateTime? start,
    DateTime? end,
    int? goalHours,
    List<String>? notEaten,
  }) => Fast(
    start: start ?? this.start,
    end: end ?? this.end,
    goalHours: goalHours ?? this.goalHours,
    notEaten: notEaten ?? this.notEaten,
  );

  /// The last time the clock showed [hour]:[minute], as seen from [now].
  static DateTime lastTime(int hour, int minute, DateTime now) {
    final today = DateTime(now.year, now.month, now.day, hour, minute);
    return today.isAfter(now)
        ? DateTime(now.year, now.month, now.day - 1, hour, minute)
        : today;
  }

  /// The first time after [start] that the clock showed [hour]:[minute].
  static DateTime nextTime(int hour, int minute, DateTime start) {
    final sameDay = DateTime(start.year, start.month, start.day, hour, minute);
    return sameDay.isAfter(start)
        ? sameDay
        : DateTime(start.year, start.month, start.day + 1, hour, minute);
  }

  /// The moment closest to [start] with [hour]:[minute] on the clock that is
  /// not after [now]. Moves a start to the other side of midnight when that
  /// is what somebody means. With a [start] days ahead, because the clock of
  /// the phone was put back, it is the last such moment there was.
  static DateTime closestTime(
    int hour,
    int minute, {
    required DateTime start,
    required DateTime now,
  }) =>
      [
            for (final day in const [-1, 0, 1])
              DateTime(start.year, start.month, start.day + day, hour, minute),
          ]
          .where((at) => !at.isAfter(now))
          .fold<DateTime?>(
            null,
            (a, b) =>
                a == null ||
                    b.difference(start).abs() < a.difference(start).abs()
                ? b
                : a,
          ) ??
      lastTime(hour, minute, now);

  /// In UTC: somebody who flies home during a fast hasn't fasted an hour more
  /// or less for it.
  Map<String, dynamic> toJson() => {
    'start': start.toUtc().toIso8601String(),
    'end': ?end?.toUtc().toIso8601String(),
    'goal_hours': goalHours,
    if (isRunning && notEaten.isNotEmpty) 'not_eaten': notEaten,
  };

  factory Fast.fromJson(Map<String, dynamic> json) {
    final start = DateTime.parse(json['start'] as String).toLocal();
    final end = switch (json['end']) {
      final String end => DateTime.parse(end).toLocal(),
      _ => null,
    };
    final goal = json['goal_hours'] as int;
    if (goal < 1 || goal > longest.inHours) {
      throw FormatException('No goal: $goal');
    }
    if (end != null && !end.isAfter(start)) {
      throw const FormatException('Ends before it starts');
    }
    return Fast(
      start: start,
      end: end,
      goalHours: goal,
      notEaten: switch (json['not_eaten']) {
        final List<dynamic> ids => [...ids.whereType<String>()],
        _ => const [],
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Fast &&
      other.start == start &&
      other.end == end &&
      other.goalHours == goalHours;

  @override
  int get hashCode => Object.hash(start, end, goalHours);
}

/// How somebody uses the fasting timer.
class FastingSettings {
  const FastingSettings({
    this.enabled = false,
    this.goalHours = 14,
    this.notify = false,
  });

  final bool enabled;
  final int goalHours;

  /// Whether a notification says that the goal is reached.
  final bool notify;

  FastingSettings copyWith({bool? enabled, int? goalHours, bool? notify}) =>
      FastingSettings(
        enabled: enabled ?? this.enabled,
        goalHours: goalHours ?? this.goalHours,
        notify: notify ?? this.notify,
      );

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'goal_hours': goalHours,
    'notify': notify,
  };

  factory FastingSettings.fromJson(Map<String, dynamic> json) {
    final goal = json['goal_hours'];
    const usual = FastingSettings();
    return FastingSettings(
      enabled: json['enabled'] == true,
      goalHours: goal is int && Fast.goals.contains(goal)
          ? goal
          : usual.goalHours,
      notify: json['notify'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FastingSettings &&
      other.enabled == enabled &&
      other.goalHours == goalHours &&
      other.notify == notify;

  @override
  int get hashCode => Object.hash(enabled, goalHours, notify);
}

/// Why the timer isn't there for somebody.
enum FastingBlock { minor, underweight }
