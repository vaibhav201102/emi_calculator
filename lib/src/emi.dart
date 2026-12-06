import 'dart:math' as math;

/// Result of an EMI calculation. All money values are in rupees, rounded to
/// two decimals (paise) so that what the UI shows is what the tests check.
class EmiResult {
  const EmiResult({
    required this.monthlyEmi,
    required this.totalInterest,
    required this.totalPayment,
  });

  final double monthlyEmi;
  final double totalInterest;
  final double totalPayment;

  @override
  String toString() =>
      'EmiResult(emi: $monthlyEmi, interest: $totalInterest, total: $totalPayment)';
}

/// Standard reducing-balance EMI:
///
///   EMI = P · r · (1 + r)^n / ((1 + r)^n − 1)
///
/// where P = principal, r = monthly rate (annual % / 12 / 100), n = months.
/// When the rate is 0 the formula divides by zero, so EMI = P / n.
///
/// Inputs are expected to be validated already (see `validators.dart`); this
/// function asserts rather than silently returning garbage.
EmiResult calculateEmi({
  required double principal,
  required double annualRatePercent,
  required int tenureMonths,
}) {
  assert(principal > 0, 'principal must be positive');
  assert(annualRatePercent >= 0, 'rate must not be negative');
  assert(tenureMonths > 0, 'tenure must be positive');

  final r = annualRatePercent / 12 / 100;
  final n = tenureMonths;

  final double emi;
  if (r == 0) {
    emi = principal / n;
  } else {
    final growth = math.pow(1 + r, n).toDouble();
    emi = principal * r * growth / (growth - 1);
  }

  final roundedEmi = _round2(emi);
  // Total paid is based on the unrounded EMI so that rounding error does not
  // get multiplied by n (e.g. 360 months × half a paisa).
  final totalPayment = _round2(emi * n);
  final totalInterest = _round2(totalPayment - principal);

  return EmiResult(
    monthlyEmi: roundedEmi,
    totalInterest: totalInterest,
    totalPayment: totalPayment,
  );
}

double _round2(double v) => (v * 100).roundToDouble() / 100;
