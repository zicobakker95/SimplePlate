import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../platform_caps.dart';
import 'pt_sheet.dart';

/// Mac only: a dialog closes with Escape or a click next to it, so one with
/// work in it asks first.
class UnsavedWork extends StatefulWidget {
  const UnsavedWork({super.key, required this.work, required this.child});

  /// Everything that was typed, to compare with how the dialog opened.
  final List<String> Function() work;
  final Widget child;

  @override
  State<UnsavedWork> createState() => _UnsavedWorkState();
}

class _UnsavedWorkState extends State<UnsavedWork> {
  late final List<String> _opened;

  @override
  void initState() {
    super.initState();
    _opened = widget.work();
  }

  Future<void> _leave() async {
    final l10n = context.l10n;
    final leave =
        listEquals(widget.work(), _opened) ||
        (await showPtConfirm(
              context,
              title: l10n.macUnsavedTitle,
              body: l10n.macUnsavedBody,
              confirmLabel: l10n.macDontSave,
              cancelLabel: l10n.cancel,
              destructive: true,
            ) ??
            false);
    if (leave && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PlatformCaps.desktop
      ? PopScope(
          canPop: false,
          onPopInvokedWithResult: (popped, _) {
            if (!popped) _leave();
          },
          child: widget.child,
        )
      : widget.child;
}
