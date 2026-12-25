import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../services/export_service.dart';
import '../../services/food_store.dart';
import '../../ui/kit.dart';
import '../../widgets/reminder_setting.dart';
import '../../widgets/restore_sheet.dart';

/// Stand in for the system's panels in tests: the path that was chosen, or
/// null when the panel was closed.
@visibleForTesting
Future<String?> Function(String name)? debugSavePanel;
@visibleForTesting
Future<String?> Function()? debugFolderPanel;

/// Backs everything up to a file, through the Mac's own Save panel.
Future<void> saveBackupFile(BuildContext context) async {
  final l10n = context.l10n;
  final backup = context.read<FoodStore>().backup();
  await _save(
    context,
    done: l10n.backupSaved,
    failed: l10n.backupNotSaved,
    save: () async {
      final path = await (debugSavePanel ?? _savePanel)(
        ExportService.backupName(backup),
      );
      if (path == null) return false;
      await File(path).writeAsString(backup.encode());
      return true;
    },
  );
}

/// Saves the three tables of the diary in a new folder, in a place of the
/// user's choice.
Future<void> saveCsvFiles(BuildContext context) async {
  final l10n = context.l10n;
  final store = context.read<FoodStore>();
  await _save(
    context,
    done: l10n.macExportSaved,
    failed: l10n.macExportFailed,
    save: () async {
      final place =
          await (debugFolderPanel ??
              () => getDirectoryPath(confirmButtonText: l10n.macSaveHere))();
      if (place == null) return false;
      final folder = await _newFolder(place);
      final files = ExportService.csvFiles(
        entries: store.allEntries,
        weightLog: store.weightLog,
        activities: store.activities,
      );
      for (final MapEntry(key: name, value: csv) in files.entries) {
        await File('${folder.path}/$name').writeAsString(csv);
      }
      return true;
    },
  );
}

/// Restores a backup of the user's choice.
Future<void> restoreBackupFile(BuildContext context) async {
  final restored = await restoreBackup(context);
  if (restored == null || !context.mounted) return;
  if (remindersRefused(restored, context.read<FoodStore>())) {
    showNotificationsOffHint(context);
  }
}

Future<String?> _savePanel(String name) async {
  final location = await getSaveLocation(
    suggestedName: name,
    acceptedTypeGroups: const [
      XTypeGroup(extensions: ['json'], uniformTypeIdentifiers: ['public.json']),
    ],
  );
  return location?.path;
}

/// A folder of its own, so that nothing in [place] is written over.
Future<Directory> _newFolder(String place) async {
  final name =
      'PlateSimple ${DateTime.now().toIso8601String().substring(0, 10)}';
  var folder = Directory('$place/$name');
  for (var i = 2; await folder.exists(); i++) {
    folder = Directory('$place/$name $i');
  }
  return folder.create();
}

/// Closing the panel needs no message; everything else does.
Future<void> _save(
  BuildContext context, {
  required String done,
  required String failed,
  required Future<bool> Function() save,
}) async {
  bool? saved;
  try {
    saved = await save();
  } catch (e) {
    debugPrint('[files] cannot be saved: $e');
  }
  if (saved == false || !context.mounted) return;
  showPtToast(
    context,
    saved == null ? failed : done,
    icon: saved == null
        ? Icons.error_outline_rounded
        : Icons.check_circle_rounded,
    tone: saved == null ? PtToastTone.warning : PtToastTone.success,
  );
}
