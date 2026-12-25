import 'package:flutter/material.dart';

import '../../platform_caps.dart';
import '../theme/plate_theme.dart';
import 'whole_words.dart';

enum PtToastTone { neutral, success, warning }

/// Floating toast with an icon, built on SnackBar so it stacks, times out and
/// is announced like any other snackbar.
///
/// [onAction] adds a button such as Undo, labelled [actionLabel]; the toast
/// then stays a little longer, but still leaves by itself. With a screen
/// reader on it waits for the button or the next toast.
void showPtToast(
  BuildContext context,
  String message, {
  IconData? icon,
  PtToastTone tone = PtToastTone.neutral,
  Widget? leading,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
}) {
  final hasAction = actionLabel != null && onAction != null;
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final p = context.pal;
  final accent = switch (tone) {
    PtToastTone.success => p.isDark ? p.fresh : const Color(0xFF7FE0A6),
    PtToastTone.warning => p.honey,
    PtToastTone.neutral => p.isDark ? p.textMuted : p.bgDeep,
  };
  final fg = p.isDark ? p.text : p.surface;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: duration ?? Duration(seconds: hasAction ? 5 : 3),
        persist: hasAction && MediaQuery.accessibleNavigationOf(context),
        width: PlatformCaps.desktop
            ? (MediaQuery.sizeOf(context).width - 48).clamp(200, 420)
            : null,
        action: hasAction
            ? SnackBarAction(
                label: actionLabel,
                textColor: accent,
                onPressed: onAction,
              )
            : null,
        content: Row(
          children: [
            if (leading != null) ...[
              leading,
              const SizedBox(width: 10),
            ] else if (icon != null) ...[
              Icon(icon, color: accent, size: 22),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: WholeWords(
                message,
                style: PtText.body(color: fg, weight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
}
