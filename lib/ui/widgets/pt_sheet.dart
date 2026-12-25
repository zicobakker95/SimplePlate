import 'package:flutter/material.dart';

import '../../platform_caps.dart';
import '../layout.dart';
import '../theme/plate_theme.dart';
import 'default_action.dart';
import 'pt_button.dart';
import 'whole_words.dart';

/// Width of a dialog on the Mac: most of them, and the ones with a form.
const double kDialogWidth = 480;
const double kWideDialogWidth = 600;

/// Opens a bottom sheet in the app's one sheet style: rounded top, grab
/// handle, optional title, padding that follows the keyboard. On the Mac it
/// is a dialog in the middle of the window, [width] wide.
///
/// [builder] returns the body. Use [scrollable] for forms so a small screen
/// or a large text scale can scroll instead of overflowing.
Future<T?> showPtSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? title,
  String? subtitle,
  bool scrollable = true,
  double width = kDialogWidth,
}) {
  return showPtModal<T>(
    context,
    width: width,
    builder: (ctx) => PtSheetFrame(
      title: title,
      subtitle: subtitle,
      scrollable: scrollable,
      child: Builder(builder: builder),
    ),
  );
}

/// The bare modal under [showPtSheet], for bodies that bring their own
/// [PtSheetFrame]: a bottom sheet, or a dialog on the Mac.
Future<T?> showPtModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  double width = kDialogWidth,
}) {
  if (PlatformCaps.desktop) {
    return showDialog<T>(
      context: context,
      builder: (ctx) => PtDialogFrame(
        width: width,
        child: Builder(builder: builder),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: builder,
  );
}

/// Mac only: the window in the middle that a sheet or a whole phone screen is
/// shown in. Esc, a click next to it and the cross close it; Return presses
/// its main button.
class PtDialogFrame extends StatelessWidget {
  const PtDialogFrame({
    super.key,
    required this.child,
    this.width = kDialogWidth,
    this.height,
  });

  final Widget child;
  final double width;

  /// Null hugs the content.
  final double? height;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final window = MediaQuery.sizeOf(context);
    const margin = 32.0;
    final size = Size(
      width.clamp(0, window.width - 2 * margin),
      (height ?? window.height).clamp(0, window.height - 2 * margin),
    );
    return Dialog(
      insetPadding: const EdgeInsets.all(margin),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Pt.rMd),
        side: p.isDark ? BorderSide(color: p.border) : BorderSide.none,
      ),
      child: DefaultActionScope(
        // What is inside lays itself out for the dialog, not for the window.
        child: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(size: size, padding: EdgeInsets.zero),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: size.width,
              minWidth: size.width,
              maxHeight: size.height,
              minHeight: height == null ? 0 : size.height,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Opens a full screen of its own on a phone. On the Mac nothing covers the
/// window: the same screen opens in a dialog of [width] by [height].
Future<T?> pushPtPage<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  double width = kWideDialogWidth,
  double height = 720,
}) {
  if (!PlatformCaps.desktop) {
    return Navigator.of(context).push<T>(MaterialPageRoute(builder: builder));
  }
  return showDialog<T>(
    context: context,
    builder: (ctx) => PtDialogFrame(
      width: width,
      height: height,
      // A messenger of its own keeps messages inside the dialog.
      child: ScaffoldMessenger(child: Builder(builder: builder)),
    ),
  );
}

/// The cross at the top right of every dialog on the Mac.
class PtCloseButton extends StatelessWidget {
  const PtCloseButton({super.key});

  @override
  Widget build(BuildContext context) => PtIconButton(
    icon: Icons.close_rounded,
    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
    background: context.pal.sunken,
    color: context.pal.textMuted,
    size: 36,
    iconSize: 20,
    onPressed: () => Navigator.maybePop(context),
  );
}

/// The app bar of a screen that [pushPtPage] opens: a back arrow on a phone,
/// a cross on the Mac.
PreferredSizeWidget ptPageBar(
  BuildContext context, {
  required String title,
  List<Widget> actions = const [],
}) {
  if (!PlatformCaps.desktop) {
    return AppBar(title: OneLine(title), actions: actions);
  }
  return AppBar(
    automaticallyImplyLeading: false,
    toolbarHeight: 56,
    titleSpacing: Pt.gutter,
    title: OneLine(title, style: PtText.title(color: context.pal.text)),
    actions: [
      ...actions,
      const SizedBox(width: 8),
      const Center(child: PtCloseButton()),
      const SizedBox(width: 14),
    ],
  );
}

/// The main button that stays put under such a screen.
class PtPageFooter extends StatelessWidget {
  const PtPageFooter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    left: false,
    right: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        Pt.gutter,
        8,
        Pt.gutter,
        12,
      ).capped(context),
      child: PlatformCaps.desktop
          ? Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: child,
              ),
            )
          : child,
    ),
  );
}

/// The frame every sheet uses. Exposed for sheets that need their own
/// scroll controller (draggable sheets).
class PtSheetFrame extends StatelessWidget {
  const PtSheetFrame({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.scrollable = true,
    this.padding = const EdgeInsets.fromLTRB(Pt.gutter, 0, Pt.gutter, 20),
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final bool scrollable;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    if (PlatformCaps.desktop) return _dialog(p);
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final body = Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Text(title!, style: PtText.title(color: p.text)),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!, style: PtText.small(color: p.textMuted)),
            ],
            const SizedBox(height: 18),
          ],
          child,
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PtGrabHandle(),
            Flexible(
              child: scrollable ? SingleChildScrollView(child: body) : body,
            ),
          ],
        ),
      ),
    );
  }

  /// The title and the cross stay put; the body scrolls under them. Without a
  /// title the body starts next to the cross and keeps clear of it.
  Widget _dialog(PlatePalette p) {
    final body = Padding(
      padding: EdgeInsets.fromLTRB(24, title == null ? 24 : 4, 24, 24),
      child: child,
    );
    final scroll = scrollable ? SingleChildScrollView(child: body) : body;
    if (title == null) {
      return Stack(
        children: [
          scroll,
          const Positioned(top: 18, right: 16, child: PtCloseButton()),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 16, 14),
          child: _DialogHeader(title: title!, subtitle: subtitle),
        ),
        Flexible(child: scroll),
      ],
    );
  }
}

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: PtText.title(color: p.text)),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!, style: PtText.small(color: p.textMuted)),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        const PtCloseButton(),
      ],
    );
  }
}

class PtGrabHandle extends StatelessWidget {
  const PtGrabHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 14),
      child: Center(
        child: Container(
          width: 42,
          height: 5,
          decoration: BoxDecoration(
            color: context.pal.border,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}

/// The app's dialog. A header glyph, title, body and up to two actions.
/// [content] replaces the body text for dialogs with fields.
class PtDialog extends StatelessWidget {
  const PtDialog({
    super.key,
    required this.title,
    this.body,
    this.content,
    this.icon,
    this.iconColor,
    required this.actions,
  });

  final String title;
  final String? body;
  final Widget? content;
  final IconData? icon;
  final Color? iconColor;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final accent = iconColor ?? p.primary;
    final desk = PlatformCaps.desktop;
    final glyph = Pt.desk(52, 44);
    final buttons = Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      runSpacing: 8,
      children: actions,
    );
    final dialog = Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      constraints: desk
          ? const BoxConstraints(minWidth: 360, maxWidth: 420)
          : null,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Container(
                width: glyph,
                height: glyph,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accent, size: Pt.desk(28, 24)),
              ),
              const SizedBox(height: 14),
            ],
            Text(
              title,
              style: PtText.headline(
                color: p.text,
              ).copyWith(fontSize: Pt.desk(19, 17)),
            ),
            if (body != null) ...[
              const SizedBox(height: 8),
              Text(body!, style: PtText.body(color: p.textMuted)),
            ],
            if (content != null) ...[const SizedBox(height: 14), content!],
            const SizedBox(height: 20),
            if (desk)
              SizedBox(width: double.infinity, child: buttons)
            else
              buttons,
          ],
        ),
      ),
    );
    return desk ? DefaultActionScope(child: dialog) : dialog;
  }
}

/// Yes/no confirmation in the app style. Returns true on confirm.
Future<bool?> showPtConfirm(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
  IconData? icon,
  bool destructive = false,
  bool barrierDismissible = true,
}) {
  final p = context.pal;
  return showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (ctx) => PtDialog(
      title: title,
      body: body,
      icon: icon,
      iconColor: destructive ? p.danger : null,
      actions: [
        PtButton(
          label: cancelLabel,
          tone: PtButtonTone.ghost,
          compact: true,
          color: destructive ? p.textMuted : null,
          onPressed: () => Navigator.pop(ctx, false),
        ),
        PtButton(
          label: confirmLabel,
          tone: destructive ? PtButtonTone.danger : PtButtonTone.primary,
          compact: true,
          onPressed: () => Navigator.pop(ctx, true),
        ),
      ],
    ),
  );
}
