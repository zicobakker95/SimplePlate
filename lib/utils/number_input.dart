/// Reads the numbers people type into the app's fields.
///
/// Half of the app's languages write a decimal comma, and the iOS decimal pad
/// only offers the separator of the phone's region, so "1,5" has to mean the
/// same as "1.5" in every field.
library;

/// A decimal amount ("1,5", "1.5", " 72 "), or null when it isn't a plain,
/// positive or zero number.
double? parseDecimal(String text) {
  final t = text.trim().replaceAll(',', '.');
  if (!RegExp(r'^(\d+\.?\d*|\.\d+)$').hasMatch(t)) return null;
  final v = double.parse(t);
  return v.isFinite ? v : null;
}

/// A whole number for fields such as calories. "2.000", "2,000" and "2 000"
/// are two thousand here: nobody sets a goal of two calories to three
/// decimals. A real fraction is rounded, so "1850,5" is 1851 and not an error.
int? parseWhole(String text) {
  final t = text.trim();
  final grouped = RegExp(r"^\d{1,3}(?:[.,'\s  ]\d{3})+$").hasMatch(t);
  if (grouped) return int.parse(t.replaceAll(RegExp(r'\D'), ''));
  return parseDecimal(t)?.round();
}

/// [value] as it would be typed into a field: at most [decimals] decimals and
/// no trailing zeros, so 180.0 reads "180" and 72.5 stays "72.5".
String fieldText(double value, {int decimals = 1}) {
  final s = value.toStringAsFixed(decimals);
  return s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;
}
