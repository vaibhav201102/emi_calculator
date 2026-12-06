import 'package:flutter/foundation.dart';

import 'emi.dart';
import 'validators.dart';

/// Holds the calculator's input and derived state.
///
/// The UI is a thin view over this class: it pushes raw text in and renders
/// what comes out. That keeps all the rules (validation, when to show a
/// result, unit conversion) unit-testable without pumping widgets, and lets a
/// host screen own or observe the controller (e.g. to prefill from an offer).
class EmiController extends ChangeNotifier {
  EmiController({
    String amount = '',
    String rate = '',
    String tenure = '',
    TenureUnit unit = TenureUnit.years,
  }) : _amount = amount,
       _rate = rate,
       _tenure = tenure,
       _unit = unit {
    if (amount.isNotEmpty || rate.isNotEmpty || tenure.isNotEmpty) {
      _touched.addAll(Field.values);
    }
    _recompute();
  }

  String _amount;
  String _rate;
  String _tenure;
  TenureUnit _unit;
  final Set<Field> _touched = {};

  EmiResult? _result;
  List<AmortizationYear> _schedule = const [];

  String get amount => _amount;
  String get rate => _rate;
  String get tenure => _tenure;
  TenureUnit get unit => _unit;

  EmiResult? get result => _result;
  List<AmortizationYear> get schedule => _schedule;
  bool get hasResult => _result != null;

  double? get principal => parseNumber(_amount);
  double? get annualRate => parseNumber(_rate);

  int? get tenureMonths {
    final v = parseNumber(_tenure);
    if (v == null) return null;
    return v.round() * (_unit == TenureUnit.years ? 12 : 1);
  }

  /// Errors are surfaced only for fields the user has interacted with, so the
  /// form doesn't open covered in red.
  String? errorFor(Field f) {
    if (!_touched.contains(f)) return null;
    return switch (f) {
      Field.amount => validateAmount(_amount),
      Field.rate => validateRate(_rate),
      Field.tenure => validateTenure(_tenure, _unit),
    };
  }

  void setAmount(String v) => _update(Field.amount, () => _amount = v);
  void setRate(String v) => _update(Field.rate, () => _rate = v);
  void setTenure(String v) => _update(Field.tenure, () => _tenure = v);

  /// Switching units keeps the loan length the same where it converts
  /// cleanly (5 years ⇄ 60 months) instead of silently changing the loan.
  void setUnit(TenureUnit next) {
    if (next == _unit) return;
    final v = parseNumber(_tenure);
    if (v != null && v == v.roundToDouble()) {
      final n = v.round();
      if (next == TenureUnit.months) {
        _tenure = '${n * 12}';
      } else if (n % 12 == 0) {
        _tenure = '${n ~/ 12}';
      }
    }
    _unit = next;
    _recompute();
    notifyListeners();
  }

  void reset() {
    _amount = _rate = _tenure = '';
    _touched.clear();
    _recompute();
    notifyListeners();
  }

  void _update(Field f, VoidCallback apply) {
    apply();
    _touched.add(f);
    _recompute();
    notifyListeners();
  }

  void _recompute() {
    final valid =
        validateAmount(_amount) == null &&
        validateRate(_rate) == null &&
        validateTenure(_tenure, _unit) == null;
    if (!valid) {
      _result = null;
      _schedule = const [];
      return;
    }
    final p = principal!, r = annualRate!, n = tenureMonths!;
    _result = calculateEmi(principal: p, annualRatePercent: r, tenureMonths: n);
    _schedule = amortizationSchedule(
      principal: p,
      annualRatePercent: r,
      tenureMonths: n,
    );
  }

  /// Plain-text summary for the "Copy" action.
  String summary() {
    final r = _result;
    if (r == null) return '';
    final months = tenureMonths!;
    final tenureText = months % 12 == 0
        ? '${months ~/ 12} year${months == 12 ? '' : 's'}'
        : '$months months';
    return [
      'Loan EMI summary',
      'Loan amount: ${formatInr(principal!)}',
      'Interest rate: ${_rate.trim()}% p.a.',
      'Tenure: $tenureText',
      'Monthly EMI: ${formatInr(r.monthlyEmi)}',
      'Total interest: ${formatInr(r.totalInterest)}',
      'Total payable: ${formatInr(r.totalPayment)}',
    ].join('\n');
  }
}

enum Field { amount, rate, tenure }
