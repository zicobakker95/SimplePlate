import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:simple_plate/utils/locale_text.dart';
import 'package:simple_plate/utils/weight_math.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final wednesday = DateTime(2026, 9, 23);

  test('the day header follows the order of the language', () {
    String day(String locale) => weekdayAndDate(locale).format(wednesday);
    expect(day('en'), 'Wednesday, Sep 23');
    expect(day('de'), 'Mittwoch, 23. Sept.');
    expect(day('nl'), 'woensdag 23 sep');
    expect(day('pl'), 'środa, 23 wrz');
    expect(day('ja'), '9月23日水曜日');
    expect(day('zh_TW'), '9月23日 星期三');
  });

  test('every weekday has its own letter in the calendar header', () {
    String week(String locale) => [
      for (var i = 0; i < 7; i++) weekdayLetter(DateTime(2024, 1, 7 + i), locale),
    ].join();
    expect(week('en'), 'SMTWTFS');
    expect(week('nl'), 'ZMDWDVZ');
    expect(week('ja'), '日月火水木金土');
    // The first letter of the short name was 週 for all seven days.
    expect(week('zh_TW'), '日一二三四五六');
  });

  test('a coming day has the year once it is far away', () {
    final now = DateTime(2026, 12, 25);
    String day(DateTime d, [String locale = 'en']) =>
        comingDay(d, locale, now: now);
    expect(day(DateTime(2027, 3, 14)), 'March 14');
    expect(day(DateTime(2027, 3, 14), 'de'), '14. März');
    expect(day(DateTime(2027, 3, 14), 'nl'), '14 maart');
    expect(day(DateTime(2027, 3, 14), 'pl'), '14 marca');
    expect(day(DateTime(2027, 3, 14), 'ja'), '3月14日');
    expect(day(DateTime(2027, 12, 14)), 'December 14, 2027');
    expect(day(DateTime(2027, 12, 14), 'zh_TW'), '2027年12月14日');
  });

  test('weights use the decimal separator of the language', () {
    expect(WeightUnit.kg.format(72.46), '72.5 kg');
    expect(WeightUnit.kg.format(72.46, locale: 'de'), '72,5 kg');
    expect(WeightUnit.kg.format(-0.8, signed: true, locale: 'nl'), '−0,8 kg');
    expect(WeightUnit.kg.format(72, locale: 'de'), '72 kg');
    expect(oneDecimal(22.9, 'zh_TW'), '22.9');
  });

  test('a number only changes where the language writes it differently', () {
    expect(withDecimalSign('1.25', 'fr'), '1,25');
    expect(withDecimalSign('1.25', 'zh_Hant'), '1.25');
    expect(withDecimalSign('100', 'de'), '100');
  });
}
