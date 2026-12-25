import 'dart:async';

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
  final content = Row(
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
  );
  final lasts = duration ?? Duration(seconds: hasAction ? 5 : 3);
  // A sheet is a dialog on the Mac, and the snack bar of the window would sit
  // behind its shade.
  if (PlatformCaps.desktop &&
      !hasAction &&
      ModalRoute.of(context) is PopupRoute &&
      Scaffold.maybeOf(context) == null) {
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastOverDialog(
        lasts: lasts,
        onGone: () => entry.remove(),
        child: content,
      ),
    );
    _overDialog?._leave();
    Overlay.of(context, rootOverlay: true).insert(entry);
    return;
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: lasts,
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
        content: content,
      ),
    );
}

/// The one toast that is showing over a dialog.
_ToastOverDialogState? _overDialog;

/// Looks and behaves like the snack bar, in front of everything.
class _ToastOverDialog extends StatefulWidget {
  const _ToastOverDialog({
    required this.lasts,
    required this.onGone,
    required this.child,
  });

  final Duration lasts;
  final VoidCallback onGone;
  final Widget child;

  @override
  State<_ToastOverDialog> createState() => _ToastOverDialogState();
}

class _ToastOverDialogState extends State<_ToastOverDialog>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(vsync: this, duration: Pt.base)
    ..forward();
  late final _timer = Timer(widget.lasts, _leave);

  @override
  void initState() {
    super.initState();
    _timer;
    _overDialog = this;
  }

  void _leave() {
    _timer.cancel();
    if (_overDialog == this) _overDialog = null;
    _fade.reverse().whenComplete(widget.onGone);
  }

  @override
  void dispose() {
    _timer.cancel();
    if (_overDialog == this) _overDialog = null;
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = Theme.of(context).snackBarTheme;
    return Positioned(
      left: 24,
      right: 24,
      bottom: 16,
      child: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Semantics(
              container: true,
              liveRegion: true,
              child: Material(
                color: look.backgroundColor,
                shape: look.shape,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
