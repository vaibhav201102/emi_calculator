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

  final n = tenureMonths;
  final emi = _rawEmi(principal, annualRatePercent, n);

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

double _rawEmi(double principal, double annualRatePercent, int n) {
  final r = annualRatePercent / 12 / 100;
  if (r == 0) return principal / n;
  final growth = math.pow(1 + r, n).toDouble();
  return principal * r * growth / (growth - 1);
}

double _round2(double v) => (v * 100).roundToDouble() / 100;

/// One row of a yearly amortisation schedule.
class AmortizationYear {
  const AmortizationYear({
    required this.year,
    required this.principalPaid,
    required this.interestPaid,
    required this.closingBalance,
  });

  final int year;
  final double principalPaid;
  final double interestPaid;
  final double closingBalance;

  /// Share of the loan repaid by the end of this year, 0–1.
  double progress(double principal) =>
      principal == 0 ? 1 : 1 - closingBalance / principal;
}

/// Month-by-month reducing-balance schedule, rolled up into loan years
/// (12-month blocks from disbursement, not calendar years).
///
/// The final month absorbs any rounding residue so the balance closes at
/// exactly zero instead of ±a few paise.
List<AmortizationYear> amortizationSchedule({
  required double principal,
  required double annualRatePercent,
  required int tenureMonths,
}) {
  final r = annualRatePercent / 12 / 100;
  // Same unrounded EMI as calculateEmi's totals, so the schedule's interest
  // column sums to the headline "Total interest" figure.
  final emi = _rawEmi(principal, annualRatePercent, tenureMonths);

  final years = <AmortizationYear>[];
  var balance = principal;
  var yearPrincipal = 0.0;
  var yearInterest = 0.0;

  for (var m = 1; m <= tenureMonths; m++) {
    final interest = balance * r;
    var principalPart = emi - interest;
    if (m == tenureMonths || principalPart > balance) principalPart = balance;
    balance -= principalPart;
    yearPrincipal += principalPart;
    yearInterest += interest;

    if (m % 12 == 0 || m == tenureMonths) {
      years.add(
        AmortizationYear(
          year: (m + 11) ~/ 12,
          principalPaid: _round2(yearPrincipal),
          interestPaid: _round2(yearInterest),
          closingBalance: _round2(balance.abs() < 0.005 ? 0 : balance),
        ),
      );
      yearPrincipal = 0;
      yearInterest = 0;
    }
  }
  return years;
}
