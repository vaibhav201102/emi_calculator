import 'package:flutter/services.dart';

/// Groups digits Indian-style while typing: 1000000 → 10,00,000.
///
/// Keeps the caret at the same digit position (counted from the right) so
/// editing in the middle of a number doesn't jump the cursor to the end.
class IndianGroupingFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();

    final trimmed = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final formatted = groupIndian(trimmed);

    final caretFromEnd = newValue.text.length - newValue.selection.end;
    final digitsAfterCaret = newValue.text
        .substring(
          newValue.text.length - caretFromEnd.clamp(0, newValue.text.length),
        )
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;

    var offset = formatted.length;
    var seen = 0;
    while (offset > 0 && seen < digitsAfterCaret) {
      offset--;
      if (formatted[offset] != ',') seen++;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

String groupIndian(String digits) {
  if (digits.length <= 3) return digits;
  final last3 = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '${parts.join(',')},$last3';
}

/// Compact Indian notation for slider labels and axis ticks: ₹5L, ₹1.2Cr.
String compactInr(double v) {
  String trim(double x) =>
      x == x.roundToDouble() ? x.toStringAsFixed(0) : x.toStringAsFixed(1);
  if (v >= 1e7) return '₹${trim(v / 1e7)}Cr';
  if (v >= 1e5) return '₹${trim(v / 1e5)}L';
  if (v >= 1e3) return '₹${trim(v / 1e3)}K';
  return '₹${v.toStringAsFixed(0)}';
}
