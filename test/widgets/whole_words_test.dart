import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/ui/kit.dart';

/// Labels must never break in the middle of a word: "Lichaamsge / wicht" on
/// the weight card and "Syste / m" in the theme switch did.
void main() {
  Future<double> fontSizeAt(
    WidgetTester tester,
    double width, {
    String text = 'Lichaamsgewicht',
    double scale = 1,
    int? maxLines,
  }) async {
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: width,
              child: WholeWords(
                text,
                style: const TextStyle(fontSize: 15),
                maxLines: maxLines,
              ),
            ),
          ),
        ),
      ),
    );
    return tester.widget<Text>(find.text(text)).style!.fontSize!;
  }

  // The test font draws every letter as a square of the font size.
  testWidgets('keeps its size when the longest word fits', (tester) async {
    expect(await fontSizeAt(tester, 15.0 * 15), 15);
    expect(
      await fontSizeAt(tester, 15.0 * 8, text: 'Maintain weight'),
      15,
      reason: 'wrapping between words is fine',
    );
  });

  testWidgets('shrinks until the longest word is on one line', (tester) async {
    for (final scale in [1.0, 1.6, 3.0]) {
      final size = await fontSizeAt(tester, 100, scale: scale);
      expect(size, lessThan(15));
      expect(size * scale * 'Lichaamsgewicht'.length, lessThanOrEqualTo(100));
      expect(
        tester.getSize(find.byType(WholeWords)).height,
        lessThan(size * scale * 2),
        reason: 'one line at scale $scale',
      );
    }
  });

  // The app's own text style spaces its letters, and that space has to shrink
  // along: "Körpergewich / t" on the weight card in German.
  testWidgets('stays on one line with spaced letters', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 60,
            child: WholeWords(
              'Körpergewicht',
              style: TextStyle(fontSize: 15, height: 1, letterSpacing: 0.5),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(WholeWords)).height, lessThan(7));
  });

  // The engine takes a sentence without spaces for one word.
  const sentence = '看看一天下來總共攝取了多少膳食纖維、糖、飽和脂肪和鹽。';
  testWidgets('wraps a Chinese sentence instead of shrinking it',
      (tester) async {
    expect(await fontSizeAt(tester, 200, text: sentence), 15);
    expect(await fontSizeAt(tester, 30, text: '膳食纖維'), lessThan(15));
  });

  testWidgets('shrinks a Chinese sentence only to fit its lines',
      (tester) async {
    // 27 characters: 13 on a line of 200, so two lines are one too few.
    final two = await fontSizeAt(tester, 200, text: sentence, maxLines: 2);
    expect(two, inInclusiveRange(200 / 15, 14.9));
    final one = await fontSizeAt(tester, 200, text: sentence, maxLines: 1);
    expect(one * sentence.length, inInclusiveRange(180, 200));
    expect(await fontSizeAt(tester, 200, text: sentence, maxLines: 3), 15);
  });

  testWidgets('survives no text and no width', (tester) async {
    await fontSizeAt(tester, 0);
    expect(tester.takeException(), isNull);
    await fontSizeAt(tester, 50, text: '');
    expect(tester.takeException(), isNull);
  });
}
