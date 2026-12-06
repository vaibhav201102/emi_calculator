/// Input limits. Kept in one place so the UI hints, validators and tests
/// agree. Ranges are deliberately generous enough to cover personal, car and
/// home loans in India while rejecting obvious typos.
class EmiLimits {
  static const double minAmount = 1000; // ₹1,000
  static const double maxAmount = 100000000; // ₹10 crore
  static const double minRate = 0; // 0% allowed (e.g. no-cost EMI)
  static const double maxRate = 50; // % per annum
  static const int minTenureMonths = 1;
  static const int maxTenureMonths = 360; // 30 years
}

enum TenureUnit { months, years }

/// Strips grouping commas, spaces and a leading ₹ so users can paste
/// "₹ 5,00,000" or "500000" alike. Returns null if what is left is not a
/// plain decimal number (rejects things like "1e5", "12abc", "--5").
double? parseNumber(String? raw) {
  if (raw == null) return null;
  final cleaned = raw.replaceAll(RegExp(r'[,\s₹]'), '');
  if (cleaned.isEmpty) return null;
  if (!RegExp(r'^-?(\d*\.?\d+|\d+\.)$').hasMatch(cleaned)) return null;
  return double.tryParse(cleaned);
}

String? validateAmount(String? raw) {
  if (raw == null || raw.trim().isEmpty) return 'Enter a loan amount';
  final v = parseNumber(raw);
  if (v == null) return 'Enter a valid number';
  if (v < EmiLimits.minAmount) return 'Minimum amount is ₹1,000';
  if (v > EmiLimits.maxAmount) return 'Maximum amount is ₹10,00,00,000';
  return null;
}

String? validateRate(String? raw) {
  if (raw == null || raw.trim().isEmpty) return 'Enter an interest rate';
  final v = parseNumber(raw);
  if (v == null) return 'Enter a valid number';
  if (v < EmiLimits.minRate) return 'Rate cannot be negative';
  if (v > EmiLimits.maxRate) return 'Maximum rate is 50% p.a.';
  final decimals = raw.contains('.') ? raw.trim().split('.').last.length : 0;
  if (decimals > 2) return 'Use at most 2 decimal places';
  return null;
}

String? validateTenure(String? raw, TenureUnit unit) {
  if (raw == null || raw.trim().isEmpty) return 'Enter a tenure';
  final v = parseNumber(raw);
  if (v == null) return 'Enter a valid number';
  if (v != v.roundToDouble()) return 'Tenure must be a whole number';
  final months = unit == TenureUnit.years ? v * 12 : v;
  if (months < EmiLimits.minTenureMonths) {
    return unit == TenureUnit.years
        ? 'Minimum tenure is 1 year'
        : 'Minimum tenure is 1 month';
  }
  if (months > EmiLimits.maxTenureMonths) {
    return unit == TenureUnit.years
        ? 'Maximum tenure is 30 years'
        : 'Maximum tenure is 360 months';
  }
  return null;
}

/// Formats a rupee amount with Indian digit grouping: 12,34,567.89
String formatInr(double value) {
  final negative = value < 0;
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  var intPart = parts[0];
  final dec = parts[1];

  String grouped;
  if (intPart.length <= 3) {
    grouped = intPart;
  } else {
    final last3 = intPart.substring(intPart.length - 3);
    var rest = intPart.substring(0, intPart.length - 3);
    final buf = <String>[];
    while (rest.length > 2) {
      buf.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) buf.insert(0, rest);
    grouped = '${buf.join(',')},$last3';
  }
  return '${negative ? '-' : ''}₹$grouped.$dec';
}
