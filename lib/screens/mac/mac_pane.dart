import 'package:flutter/material.dart';

import '../../ui/kit.dart';

/// The strip at the top of the window that only moves it: the window buttons
/// are there, and a click has to reach the title bar.
const kMacTitleBar = 28.0;

/// Below this a pane has one column less, or smaller margins.
const kMacNarrowPane = 800.0;

/// The space around the content of a pane.
double macGutter(double paneWidth) => paneWidth < kMacNarrowPane ? 20 : 28;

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

/// The heading of a section of the app.
class MacPaneTitle extends StatelessWidget {
  const MacPaneTitle(this.title, {super.key, this.over, this.trailing});

  final String title;

  /// The small line above it.
  final String? over;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 42),
      child: Row(
        children: [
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
