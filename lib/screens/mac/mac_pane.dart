import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../ui/kit.dart';

/// The strip at the top of the window that only moves it: the window buttons
/// are there, and a click has to reach the title bar.
const kMacTitleBar = 28.0;

/// Below this a pane has one column less, or smaller margins.
const kMacNarrowPane = 800.0;

/// From this width a pane has three columns.
const kMacThreeColumns = 1180.0;

/// The space around the content of a pane.
double macGutter(double paneWidth) => paneWidth < kMacNarrowPane ? 20 : 28;

/// A section of the window: its title and below it columns that scroll on
/// their own, in the middle of the pane. The scroll bars and the shadows stand
/// in the [gap] between them.
class MacPane extends StatelessWidget {
  const MacPane({
    super.key,
    required this.width,
    required this.gap,
    required this.title,
    required this.children,
  });

  /// The width of the content, without the margins.
  final double width;
  final double gap;
  final Widget title;

  /// [ScrollColumn]s with half of [gap] as their gutter.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: SizedBox(
      width: width + gap,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              gap / 2,
              kMacTitleBar + 4,
              gap / 2,
              14,
            ),
            child: title,
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Tells the cards inside how much room they have. Shared with the phone,
/// they go by the size of the screen, and here that is a column.
class ColumnSize extends StatelessWidget {
  const ColumnSize({super.key, required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        size: Size(width, media.size.height),
        padding: EdgeInsets.zero,
        viewPadding: EdgeInsets.zero,
      ),
      child: SizedBox(width: width, child: child),
    );
  }
}

/// A column of a pane that scrolls on its own, with its scroll bar in the
/// margin beside the cards instead of over them.
class ScrollColumn extends StatefulWidget {
  const ScrollColumn({
    super.key,
    required this.width,
    required this.children,
    this.gutter = 8,
    this.top = 2,
  });

  /// The width of the cards.
  final double width;

  /// Room beside the cards, on both sides, for the bar and the shadows.
  final double gutter;
  final double top;
  final List<Widget> children;

  @override
  State<ScrollColumn> createState() => _ScrollColumnState();
}

class _ScrollColumnState extends State<ScrollColumn> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width + 2 * widget.gutter,
      child: Scrollbar(
        controller: _scroll,
        child: SingleChildScrollView(
          controller: _scroll,
          padding: EdgeInsets.fromLTRB(
            widget.gutter,
            widget.top,
            widget.gutter,
            24,
          ),
          child: ColumnSize(
            width: widget.width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: widget.children,
            ),
          ),
        ),
      ),
    );
  }
}

/// The heading of a group of cards in a column.
class MacGroupTitle extends StatelessWidget {
  const MacGroupTitle(this.title, {super.key, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: PtText.headline(color: p.text)),
                ),
                if (subtitle case final subtitle?) ...[
                  const SizedBox(height: 2),
                  Text(subtitle, style: PtText.small(color: p.textMuted)),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }
}

/// The heading of a section of the app.
class MacPaneTitle extends StatelessWidget {
  const MacPaneTitle(
    this.title, {
    super.key,
    this.over,
    this.trailing,
    this.onBack,
  });

  final String title;

  /// The small line above it.
  final String? over;
  final Widget? trailing;

  /// A page inside a section goes back to it.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 42),
      child: Row(
        children: [
          if (onBack != null) ...[
            PtIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: context.l10n.macBack,
              onPressed: onBack,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (over != null)
                  Text(
                    over!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PtText.small(color: p.textMuted),
                  ),
                Semantics(
                  header: true,
                  child: OneLine(title, style: PtText.title(color: p.text)),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }
}
