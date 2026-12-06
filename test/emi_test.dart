import 'package:emi_calculator/emi_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('calculateEmi', () {
    // Reference values cross-checked against standard bank EMI calculators.
    test('₹10,00,000 at 10% for 20 years', () {
      final r = calculateEmi(
        principal: 1000000,
        annualRatePercent: 10,
        tenureMonths: 240,
      );
      expect(r.monthlyEmi, 9650.22);
      expect(r.totalPayment, 2316051.95);
      expect(r.totalInterest, 1316051.95);
    });

    test('₹5,00,000 at 10.5% for 5 years', () {
      final r = calculateEmi(
        principal: 500000,
        annualRatePercent: 10.5,
        tenureMonths: 60,
      );
      expect(r.monthlyEmi, 10746.95);
      expect(r.totalInterest, 144817.01);
    });

    test('₹1,00,000 at 12% for 12 months', () {
      final r = calculateEmi(
        principal: 100000,
        annualRatePercent: 12,
        tenureMonths: 12,
      );
      expect(r.monthlyEmi, 8884.88);
      expect(r.totalInterest, 6618.55);
    });

    test('0% interest splits principal evenly (no divide-by-zero)', () {
      final r = calculateEmi(
        principal: 120000,
        annualRatePercent: 0,
        tenureMonths: 12,
      );
      expect(r.monthlyEmi, 10000);
      expect(r.totalInterest, 0);
    });

    test('single-month tenure repays principal plus one month interest', () {
      final r = calculateEmi(
        principal: 100000,
        annualRatePercent: 12,
        tenureMonths: 1,
      );
      expect(r.monthlyEmi, 101000);
      expect(r.totalInterest, 1000);
    });

    test('upper limits stay finite', () {
      final r = calculateEmi(
        principal: EmiLimits.maxAmount,
        annualRatePercent: EmiLimits.maxRate,
        tenureMonths: EmiLimits.maxTenureMonths,
      );
      expect(r.monthlyEmi.isFinite, isTrue);
      expect(r.totalInterest, greaterThan(0));
    });
  });

  group('parseNumber', () {
    test('accepts grouping and rupee symbol', () {
      expect(parseNumber('₹ 5,00,000'), 500000);
      expect(parseNumber('10.5'), 10.5);
      expect(parseNumber('.5'), 0.5);
    });
    test('rejects junk', () {
      for (final s in ['', 'abc', '1e5', '1.2.3', '--5', '12a']) {
        expect(parseNumber(s), isNull, reason: s);
      }
    });
  });

  group('validators', () {
    test('amount', () {
      expect(validateAmount(''), 'Enter a loan amount');
      expect(validateAmount('abc'), 'Enter a valid number');
      expect(validateAmount('999'), contains('Minimum'));
      expect(validateAmount('100000001'), contains('Maximum'));
      expect(validateAmount('-5000'), contains('Minimum'));
      expect(validateAmount('1,000'), isNull);
      expect(validateAmount('10,00,00,000'), isNull);
    });

    test('rate', () {
      expect(validateRate(''), 'Enter an interest rate');
      expect(validateRate('-1'), 'Rate cannot be negative');
      expect(validateRate('50.01'), contains('Maximum'));
      expect(validateRate('10.555'), contains('2 decimal'));
      expect(validateRate('0'), isNull);
      expect(validateRate('10.75'), isNull);
    });

    test('tenure in years and months', () {
      expect(validateTenure('', TenureUnit.years), 'Enter a tenure');
      expect(validateTenure('0', TenureUnit.months), contains('Minimum'));
      expect(validateTenure('2.5', TenureUnit.years), contains('whole'));
      expect(validateTenure('31', TenureUnit.years), contains('30 years'));
      expect(validateTenure('361', TenureUnit.months), contains('360'));
      expect(validateTenure('30', TenureUnit.years), isNull);
      expect(validateTenure('360', TenureUnit.months), isNull);
    });
  });

  group('formatInr', () {
    test('uses Indian grouping', () {
      expect(formatInr(0), '₹0.00');
      expect(formatInr(999), '₹999.00');
      expect(formatInr(1000), '₹1,000.00');
      expect(formatInr(100000), '₹1,00,000.00');
      expect(formatInr(12345678.9), '₹1,23,45,678.90');
    });
  });
}
