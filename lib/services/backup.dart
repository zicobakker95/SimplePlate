import 'dart:convert';

import '../models/activity_entry.dart';
import '../models/fast.dart';
import '../models/food_entry.dart';
import '../models/food_item.dart';
import '../models/meal_reminders.dart';
import '../models/nutrition_goals.dart';
import '../models/recipe.dart';
import '../models/user_profile.dart';
import '../models/weight_entry.dart';
import '../models/weight_plan.dart';

/// Why a file cannot be restored.
enum BackupProblem { notABackup, tooNew }

class BackupException implements Exception {
  const BackupException(this.problem);
  final BackupProblem problem;

  @override
  String toString() => 'BackupException(${problem.name})';
}

/// Everything the app keeps, as one file to take to another phone.
///
/// Two things stay out on purpose: whether Health sync is on, because the
/// permission for it belongs to the phone, and when the app last asked for a
/// review.
class Backup {
  const Backup({
    this.createdAt,
    this.entries = const [],
    this.weightLog = const [],
    this.activities = const [],
    this.favourites = const [],
    this.recents = const [],
    this.customFoods = const [],
    this.recipes = const [],
    this.fasts = const [],
    this.streak = 0,
    this.lastLogged,
    this.waterDay,
    this.waterGlasses = 0,
    this.settings,
    this.unreadable = 0,
  });

  /// The version of the file. Raise it only when an older app would read the
  /// file wrongly; a new key alone does no harm.
  static const format = 1;

  final DateTime? createdAt;
  final List<FoodEntry> entries;
  final List<WeightEntry> weightLog;
  final List<ActivityEntry> activities;
  final List<FoodItem> favourites;
  final List<FoodItem> recents;
  final List<FoodItem> customFoods;
  final List<Recipe> recipes;
  final List<Fast> fasts;

  final int streak;

  /// The last day of [streak], and the day of [waterGlasses], as yyyy-MM-dd.
  final String? lastLogged;
  final String? waterDay;
  final int waterGlasses;

  /// Null in an export of version 2.3 and older, which had none.
  final BackupSettings? settings;

  /// How many items of the file made no sense and were left out.
  final int unreadable;

  /// Whether there is anything here worth telling the user about. The recent
  /// foods only fill up a list that fills itself.
  bool get isEmpty =>
      entries.isEmpty &&
      weightLog.isEmpty &&
      activities.isEmpty &&
      favourites.isEmpty &&
      customFoods.isEmpty &&
      recipes.isEmpty &&
      fasts.isEmpty;

  /// What this backup has and [phone] does not. An item that is on both
  /// stays as it is on the phone, so restoring twice changes nothing.
  /// [settings] false leaves those out.
  Backup newFor(Backup phone, {bool settings = true}) => Backup(
    createdAt: createdAt,
    entries: _missing(entries, phone.entries, (e) => [e.id]),
    // A weight read from Health has another id on every phone.
    weightLog: _missing(
      weightLog,
      phone.weightLog,
      (w) => [w.id, '${w.loggedAt.toIso8601String()} ${w.kg}'],
    ),
    activities: _missing(activities, phone.activities, (a) => [a.id]),
    favourites: _missing(favourites, phone.favourites, (f) => [f.id]),
    recents: _missing(recents, phone.recents, (f) => [f.id]),
    customFoods: _missing(customFoods, phone.customFoods, (f) => [f.id]),
    recipes: _missing(recipes, phone.recipes, (r) => [r.id]),
    fasts: _fitting(fasts, phone.fasts),
    streak: streak,
    lastLogged: lastLogged,
    waterDay: waterDay,
    waterGlasses: waterGlasses,
    settings: settings ? this.settings : null,
    unreadable: unreadable,
  );

  /// The fasts of [from] that go together with those already [there]: nobody
  /// does two at once. One that was going on when the file was made still is,
  /// unless that is too long ago to be true.
  static List<Fast> _fitting(List<Fast> from, List<Fast> there) {
    final out = <Fast>[];
    for (final fast in from) {
      if (fast.isForgottenAt(DateTime.now())) continue;
      if (![...there, ...out].any(fast.overlaps)) out.add(fast);
    }
    return out;
  }

  /// The items of [from] that share no key with one of [there], or with an
  /// earlier one of [from] itself.
  static List<T> _missing<T>(
    List<T> from,
    List<T> there,
    List<String> Function(T) keysOf,
  ) {
    final seen = {for (final t in there) ...keysOf(t)};
    final out = <T>[];
    for (final item in from) {
      final keys = keysOf(item);
      if (!keys.any(seen.contains)) out.add(item);
      seen.addAll(keys);
    }
    return out;
  }

  String encode() => const JsonEncoder.withIndent('  ').convert({
    'app': 'PlateSimple',
    'format': format,
    'exported_at': (createdAt ?? DateTime.now()).toIso8601String(),
    // The first three keep the names they had in the older export.
    'food_entries': [for (final e in entries) e.toJson()],
    'weight_log': [for (final w in weightLog) w.toJson()],
    'activities': [for (final a in activities) a.toJson()],
    'favourites': [for (final f in favourites) f.toJson()],
    'recents': [for (final f in recents) f.toJson()],
    'custom_foods': [for (final f in customFoods) f.toJson()],
    'recipes': [for (final r in recipes) r.toJson()],
    'fasts': [for (final f in fasts) f.toJson()],
    'streak': {'days': streak, 'last_logged': lastLogged},
    'water': {'day': waterDay, 'glasses': waterGlasses},
    'settings': ?settings?.toJson(),
  });

  /// Reads a file made by [encode], or by the export of version 2.3 and
  /// older. One item that makes no sense never costs the rest: it is left
  /// out and counted in [unreadable].
  factory Backup.decode(String text) {
    final Object? file;
    try {
      file = jsonDecode(text);
    } on FormatException {
      throw const BackupException(BackupProblem.notABackup);
    }
    if (file is! Map<String, dynamic> || file['food_entries'] is! List) {
      throw const BackupException(BackupProblem.notABackup);
    }
    final json = file;
    final version = json['format'];
    if (version is num && version > format) {
      throw const BackupException(BackupProblem.tooNew);
    }

    var unreadable = 0;
    List<T> list<T>(String key, T Function(Map<String, dynamic>) read) {
      final out = <T>[];
      final raw = json[key];
      for (final item in raw is List ? raw : const []) {
        try {
          if (!_makesSense(item)) throw const FormatException();
          out.add(read(item as Map<String, dynamic>));
        } catch (_) {
          unreadable++;
        }
      }
      return out;
    }

    final streak = _map(json['streak']);
    final water = _map(json['water']);
    final settings = json['settings'];
    return Backup(
      createdAt: DateTime.tryParse('${json['exported_at']}'),
      entries: list('food_entries', FoodEntry.fromJson),
      weightLog: list('weight_log', WeightEntry.fromJson),
      activities: list('activities', ActivityEntry.fromJson),
      favourites: list('favourites', FoodItem.fromJson),
      recents: list('recents', FoodItem.fromJson),
      customFoods: list('custom_foods', FoodItem.fromJson),
      recipes: list('recipes', Recipe.fromJson),
      fasts: list('fasts', Fast.fromJson),
      streak: _whole(streak['days'], 0, 100000) ?? 0,
      lastLogged: _day(streak['last_logged']),
      waterDay: _day(water['day']),
      waterGlasses: _whole(water['glasses'], 0, 100) ?? 0,
      settings: settings is Map<String, dynamic>
          ? BackupSettings.fromJson(settings)
          : null,
      unreadable: unreadable,
    );
  }
}

/// The choices in a [Backup]. Null for one the file does not have, or has
/// wrong: the phone keeps its own then.
class BackupSettings {
  const BackupSettings({
    this.goals,
    this.profile,
    this.weightPlan,
    this.weightUnit,
    this.themeMode,
    this.water,
    this.reminder,
    this.mealReminders,
    this.fasting,
  });

  final NutritionGoals? goals;
  final UserProfile? profile;
  final WeightPlan? weightPlan;

  /// 'kg' or 'lb'.
  final String? weightUnit;

  /// 'system', 'light' or 'dark'.
  final String? themeMode;
  final ({bool enabled, int goal})? water;
  final ({bool enabled, int hour, int minute})? reminder;
  final MealReminders? mealReminders;
  final FastingSettings? fasting;

  Map<String, dynamic> toJson() => {
    'goals': ?goals?.toJson(),
    'profile': ?profile?.toJson(),
    'weight_plan': ?weightPlan?.toJson(),
    'weight_unit': ?weightUnit,
    'theme_mode': ?themeMode,
    if (water case final w?) 'water': {'enabled': w.enabled, 'goal': w.goal},
    if (reminder case final r?)
      'reminder': {'enabled': r.enabled, 'hour': r.hour, 'minute': r.minute},
    'meal_reminders': ?mealReminders?.toJson(),
    'fasting': ?fasting?.toJson(),
  };

  factory BackupSettings.fromJson(Map<String, dynamic> j) {
    final goals = _try(j['goals'], NutritionGoals.fromJson);
    final profile = _try(j['profile'], UserProfile.fromJson);
    final water = _map(j['water']);
    final waterGoal = _whole(water['goal'], 1, 30);
    final reminder = _map(j['reminder']);
    final hour = _whole(reminder['hour'], 0, 23);
    final minute = _whole(reminder['minute'], 0, 59);
    return BackupSettings(
      goals: goals != null && goals.isPlausible ? goals : null,
      profile:
          profile != null &&
              profile.age > 0 &&
              profile.heightCm > 0 &&
              profile.weightKg > 0
          ? profile
          : null,
      weightPlan: _try(j['weight_plan'], WeightPlan.fromJson),
      weightUnit: _oneOf(j['weight_unit'], const ['kg', 'lb']),
      themeMode: _oneOf(j['theme_mode'], const ['system', 'light', 'dark']),
      water: waterGoal == null
          ? null
          : (enabled: water['enabled'] == true, goal: waterGoal),
      reminder: hour == null || minute == null
          ? null
          : (enabled: reminder['enabled'] == true, hour: hour, minute: minute),
      mealReminders: _try(j['meal_reminders'], MealReminders.fromJson),
      fasting: _try(j['fasting'], FastingSettings.fromJson),
    );
  }

  static T? _try<T>(Object? json, T Function(Map<String, dynamic>) read) {
    try {
      return _makesSense(json) ? read(json as Map<String, dynamic>) : null;
    } catch (_) {
      return null;
    }
  }

  static String? _oneOf(Object? value, List<String> allowed) =>
      allowed.contains(value) ? value as String : null;
}

/// Whether everything in [json] can be kept. An endless number (1e999) can
/// be read but never written again, and a day is only a day of the diary
/// when its year has four digits.
bool _makesSense(Object? json) => switch (json) {
  final num n => n.isFinite,
  final List<dynamic> l => l.every(_makesSense),
  final Map<String, dynamic> m =>
    m.values.every(_makesSense) && _hasUsualYear(m['loggedAt']),
  _ => true,
};

bool _hasUsualYear(Object? loggedAt) {
  final at = loggedAt is String ? DateTime.tryParse(loggedAt) : null;
  return at == null || at.year >= 1000 && at.year <= 9999;
}

Map<String, dynamic> _map(Object? json) =>
    json is Map<String, dynamic> ? json : const {};

int? _whole(Object? value, int min, int max) =>
    value is num && value >= min && value <= max ? value.toInt() : null;

/// A day as the app writes it (yyyy-MM-dd), or null for anything else.
String? _day(Object? value) =>
    value is String && RegExp(r'^\d{4}-\d\d-\d\d$').hasMatch(value)
    ? value
    : null;
