import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/food_entry.dart';
import '../models/nutrient_facts.dart';
import '../models/weight_entry.dart';
import '../models/activity_entry.dart';
import 'backup.dart';

class ExportService {
  /// Where the share sheet should point from: the global rect of the widget
  /// behind [context] (the tapped row or button).
  ///
  /// iPad presents the share sheet as a popover and crashes without an
  /// anchor; phones ignore it. Null when the widget has no size yet, which
  /// share_plus then treats as "no anchor".
  static Rect? shareOriginOf(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    return origin.isEmpty ? null : origin;
  }

  /// The food table: a heading and a row for each of [entries].
  @visibleForTesting
  static List<List<dynamic>> foodRows(List<FoodEntry> entries) {
    final rows = <List<dynamic>>[
      ['date', 'meal', 'food', 'brand', 'grams', 'calories', 'protein_g', 'carbs_g', 'fat_g', 'fiber_g', 'sugar_g', 'saturated_fat_g', 'salt_g'],
    ];
    for (final e in entries) {
      rows.add([
        e.loggedAt.toIso8601String(),
        e.meal.name,
        e.foodName,
        e.foodBrand,
        e.servingGrams,
        e.calories.toStringAsFixed(1),
        e.protein.toStringAsFixed(1),
        e.carbs.toStringAsFixed(1),
        e.fat.toStringAsFixed(1),
        // Empty where the food doesn't say, which is not the same as 0.
        for (final n in Nutrient.values)
          e.gramsOf(n)?.toStringAsFixed(n == Nutrient.salt ? 2 : 1) ?? '',
      ]);
    }
    return rows;
  }

  static Future<void> exportCsv({
    required List<FoodEntry> entries,
    required List<WeightEntry> weightLog,
    required List<ActivityEntry> activities,
    Rect? sharePositionOrigin,
  }) async {
    final csv = const ListToCsvConverter().convert(foodRows(entries));
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/platesimple_food_log.csv');
    await file.writeAsString(csv);

    final weightCsv = _buildWeightCsv(weightLog);
    final weightFile = File('${dir.path}/platesimple_weight_log.csv');
    await weightFile.writeAsString(weightCsv);

    final activityCsv = _buildActivityCsv(activities);
    final activityFile = File('${dir.path}/platesimple_activities.csv');
    await activityFile.writeAsString(activityCsv);

    await SharePlus.instance.share(ShareParams(
      files: [
        XFile(file.path),
        XFile(weightFile.path),
        XFile(activityFile.path),
      ],
      // The same in every language, and no text next to it, for the reason
      // [shareBackup] gives.
      subject: 'PlateSimple (CSV)',
      sharePositionOrigin: sharePositionOrigin,
    ));
  }

  /// Shares [backup] as one file, to save or to send to another phone.
  ///
  /// No text next to it: "Save to Files" on iPhone would write that as a
  /// second file.
  static Future<void> shareBackup(
    Backup backup, {
    required String subject,
    Rect? sharePositionOrigin,
  }) async {
    final file = await _backupFile(backup);
    await SharePlus.instance.share(ShareParams(
      files: [XFile(file.path, mimeType: 'application/json')],
      subject: subject,
      sharePositionOrigin: sharePositionOrigin,
    ));
  }

  static const _android = MethodChannel('platesimple/backup');

  /// Opens Android's own window to keep [backup] on the phone or in a cloud
  /// (BackupSaver.kt). False when it was closed without saving.
  static Future<bool> saveBackup(Backup backup) async {
    final file = await _backupFile(backup);
    return await _android.invokeMethod<bool>('save', file.path) ?? false;
  }

  static Future<File> _backupFile(Backup backup) async {
    final day = (backup.createdAt ?? DateTime.now())
        .toIso8601String()
        .substring(0, 10);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/platesimple_backup_$day.json');
    return file.writeAsString(backup.encode());
  }

  static String _buildWeightCsv(List<WeightEntry> log) {
    final rows = <List<dynamic>>[
      ['date', 'weight_kg'],
      ...log.map((w) => [w.loggedAt.toIso8601String(), w.kg]),
    ];
    return const ListToCsvConverter().convert(rows);
  }

  static String _buildActivityCsv(List<ActivityEntry> acts) {
    final rows = <List<dynamic>>[
      ['date', 'activity', 'duration_min', 'calories_burned'],
      ...acts.map((a) => [
        a.loggedAt.toIso8601String(),
        a.name,
        a.durationMinutes,
        a.caloriesBurned,
      ]),
    ];
    return const ListToCsvConverter().convert(rows);
  }
}
