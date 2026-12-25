import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/utils/number_input.dart';

void main() {
  test('a decimal comma means the same as a point', () {
    expect(parseDecimal('1,5'), 1.5);
    expect(parseDecimal('1.5'), 1.5);
    expect(parseDecimal(' 72 '), 72);
    expect(parseDecimal(',5'), 0.5);
    expect(parseDecimal('12,'), 12, reason: 'still typing');
    expect(parseDecimal('0'), 0);
  });

  test('what is not a plain number is null, not zero', () {
    for (final t in ['', ' ', '-5', 'abc', '1,2,3', '1e9', 'NaN', 'Infinity']) {
      expect(parseDecimal(t), isNull, reason: '"$t"');
      expect(parseWhole(t), isNull, reason: '"$t"');
    }
  });

  test('a whole number may have a thousands separator', () {
    for (final t in ['2000', '2.000', '2,000', '2 000', '2 000', "2'000"]) {
      expect(parseWhole(t), 2000, reason: '"$t"');
    }
    expect(parseWhole('1850,5'), 1851);
    expect(parseWhole('33.3'), 33);
  });

  test('a field shows no decimals that say nothing', () {
    expect(fieldText(180), '180');
    expect(fieldText(100), '100');
    expect(fieldText(72.5), '72.5');
    expect(fieldText(72.46), '72.5');
    expect(fieldText(12.25, decimals: 2), '12.25');
    expect(fieldText(12.5, decimals: 2), '12.5');
    expect(fieldText(0), '0');
    expect(fieldText(100, decimals: 0), '100');
  });
}
