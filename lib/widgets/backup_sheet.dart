import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../ui/kit.dart';

/// Asks where a backup should go: true for a place on this phone, false for
/// another app, null when the sheet was closed.
Future<bool?> showBackupSheet(BuildContext context) => showPtSheet<bool>(
  context,
  title: context.l10n.backupCreate,
  builder: (_) => const _BackupSheet(),
);

class _BackupSheet extends StatelessWidget {
  const _BackupSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.pal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PtCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (key, icon, color, title, here) in [
                (
                  'backup_save_here',
                  Icons.save_alt_rounded,
                  p.primary,
                  l10n.backupSaveHere,
                  true,
                ),
                (
                  'backup_send',
                  Icons.ios_share_rounded,
                  p.carbs,
                  l10n.backupSend,
                  false,
                ),
              ]) ...[
                if (!here) const PtDivider(indent: 70),
                PtTile(
                  key: Key(key),
                  leading: IconBadge(icon, color: color, size: 40),
                  title: title,
                  titleMaxLines: 3,
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: p.textMuted,
                  ),
                  onTap: () => Navigator.of(context).pop(here),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}
