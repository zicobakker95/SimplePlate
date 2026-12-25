import 'package:flutter/material.dart';

/// Text on one line that gets smaller instead of being cut off, for titles
/// and tags on narrow phones and with large text.
class OneLine extends StatelessWidget {
  const OneLine(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(text, maxLines: 1, softWrap: false, style: style),
  );
}

/// Text that may wrap between words but never inside one: when its longest
/// word is wider than the space it gets (German and Dutch labels, large
/// text), the font shrinks just enough to keep that word in one piece.
class WholeWords extends StatelessWidget {
  const WholeWords(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
  });

  final String text;

  /// Merged with the surrounding [DefaultTextStyle], like [Text] does.
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;

  /// The text as it is measured. A Chinese or Japanese sentence has no spaces
  /// and would count as one endless word, though its lines may break between
  /// any two characters. Short labels do stay in one piece.
  String get _words => text.length > 12
      ? text.replaceAllMapped(_eastAsian, (c) => '${c[0]} ')
      : text;
  static final _eastAsian = RegExp('[\u3000-\u30ff\u4e00-\u9fff\uff00-\uffef]');

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    final scaler = MediaQuery.textScalerOf(context);
    TextStyle scaled(double by) => by == 1
        ? base
        : base.copyWith(
            fontSize: (base.fontSize ?? 14) * by,
            letterSpacing: (base.letterSpacing ?? 0) * by,
          );
    TextPainter painterOf(String text, double by, [int? maxLines]) =>
        TextPainter(
          text: TextSpan(text: text, style: scaled(by)),
          textDirection: Directionality.of(context),
          textScaler: scaler,
          locale: Localizations.maybeLocaleOf(context),
          maxLines: maxLines,
        );
    return LayoutBuilder(
      builder: (context, box) {
        final words = _words;
        final painter = painterOf(words, 1)..layout();
        final longestWord = painter.minIntrinsicWidth;
        painter.dispose();
        final fits = longestWord <= box.maxWidth || longestWord <= 0;
        // A hair less than the exact fit, so rounding never wraps.
        var shrink = fits ? 1.0 : box.maxWidth / longestWord * 0.99;
        // A sentence that may wrap still has to fit on the lines it gets.
        if (maxLines != null && words != text) {
          while (shrink > 0.3) {
            final lines = painterOf(text, shrink, maxLines)
              ..layout(maxWidth: box.maxWidth);
            final tooLong = lines.didExceedMaxLines;
            lines.dispose();
            if (!tooLong) break;
            shrink *= 0.95;
          }
        }
        return Text(
          text,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: maxLines == null ? null : TextOverflow.ellipsis,
          style: scaled(shrink),
        );
      },
    );
  }
}
