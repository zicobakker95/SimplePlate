import 'package:intl/intl.dart';

/// Dates in the order each language writes them. A fixed pattern such as
/// `'MMM d'` keeps the English order everywhere ("Mittwoch, Sept. 23",
/// "9月 23"), so screens use intl's own skeletons, plus the two below.

/// Full weekday with a short month: "Wednesday, Sep 23",
/// "Mittwoch, 23. Sept.", "9月23日水曜日".
DateFormat weekdayAndDate(String locale) => DateFormat(
  DateFormat.MMMMEEEEd(locale).pattern!.replaceFirst('MMMM', 'MMM'),
  locale,
);

/// One-letter weekday for a calendar header. Not the first letter of the
/// short name: in Traditional Chinese that is "週" for all seven days.
String weekdayLetter(DateTime day, String locale) => DateFormat.E(
  locale,
).dateSymbols.STANDALONENARROWWEEKDAYS[day.weekday % DateTime.daysPerWeek];

/// One decimal with the language's own separator: "72.5" or "72,5".
String oneDecimal(double value, String locale) => decimals(value, 1, locale);

/// [value] with [digits] decimals, in the way of the language.
String decimals(double value, int digits, String locale) =>
    withDecimalSign(value.toStringAsFixed(digits), locale);

/// [number], written with a point, with the language's own separator. The
/// app's number fields read both.
String withDecimalSign(String number, String locale) => number.replaceFirst(
  '.',
  NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP,
);

/// A day still to come: "March 14", with the year once the day alone could be
/// taken for one nearby.
String comingDay(DateTime day, String locale, {required DateTime now}) =>
    (day.difference(now).inDays > 300
            ? DateFormat.yMMMMd(locale)
            : DateFormat.MMMMd(locale))
        .format(day);
