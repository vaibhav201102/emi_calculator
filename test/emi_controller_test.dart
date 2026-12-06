import 'package:emi_calculator/emi_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EmiController', () {
    test('no errors shown until a field is touched', () {
      final c = EmiController();
      expect(c.errorFor(Field.amount), isNull);
      expect(c.hasResult, isFalse);
      c.setAmount('');
      expect(c.errorFor(Field.amount), 'Enter a loan amount');
      expect(c.errorFor(Field.rate), isNull);
    });

    test('computes once all three inputs are valid', () {
      final c = EmiController();
      var notified = 0;
      c.addListener(() => notified++);
      c
        ..setAmount('10,00,000')
        ..setRate('10');
      expect(c.hasResult, isFalse);
      c.setTenure('20');
      expect(c.result!.monthlyEmi, 9650.22);
      expect(c.schedule, hasLength(20));
      expect(notified, 3);
    });

    test('unit switch converts whole years and leaves odd months alone', () {
      final c = EmiController(amount: '100000', rate: '12', tenure: '2');
      c.setUnit(TenureUnit.months);
      expect(c.tenure, '24');
      expect(c.tenureMonths, 24);

      c.setTenure('18');
      c.setUnit(TenureUnit.years);
      // 18 months isn't a whole number of years: keep the text, which now
      // reads as 18 years. That's still a valid loan; user can see it.
      expect(c.tenure, '18');
      expect(c.tenureMonths, 216);
    });

    test('reset clears inputs, errors and result', () {
      final c = EmiController(amount: '100000', rate: '12', tenure: '1')
        ..reset();
      expect(c.amount, isEmpty);
      expect(c.hasResult, isFalse);
      expect(c.errorFor(Field.amount), isNull);
    });

    test('summary text', () {
      final c = EmiController(amount: '100000', rate: '12', tenure: '1');
      expect(c.summary(), contains('Tenure: 1 year\n'));
      expect(c.summary(), contains('Monthly EMI: ₹8,884.88'));
    });
  });

  group('amortizationSchedule', () {
    test('sums back to principal and total interest', () {
      const p = 1000000.0;
      final s = amortizationSchedule(
        principal: p,
        annualRatePercent: 10,
        tenureMonths: 240,
      );
      final r = calculateEmi(
        principal: p,
        annualRatePercent: 10,
        tenureMonths: 240,
      );

      final principalSum = s.fold(0.0, (a, y) => a + y.principalPaid);
      final interestSum = s.fold(0.0, (a, y) => a + y.interestPaid);

      expect(s, hasLength(20));
      expect(principalSum, closeTo(p, 0.05));
      expect(interestSum, closeTo(r.totalInterest, 0.05));
      expect(s.last.closingBalance, 0);
      expect(s.last.progress(p), 1);
    });

    test('interest share falls every year', () {
      final s = amortizationSchedule(
        principal: 500000,
        annualRatePercent: 10.5,
        tenureMonths: 60,
      );
      for (var i = 1; i < s.length; i++) {
        expect(s[i].interestPaid, lessThan(s[i - 1].interestPaid));
        expect(s[i].closingBalance, lessThan(s[i - 1].closingBalance));
      }
    });

    test('partial last year (18 months) has two rows', () {
      final s = amortizationSchedule(
        principal: 100000,
        annualRatePercent: 12,
        tenureMonths: 18,
      );
      expect(s.map((y) => y.year), [1, 2]);
      expect(s.last.closingBalance, 0);
    });

    test('0% interest', () {
      final s = amortizationSchedule(
        principal: 120000,
        annualRatePercent: 0,
        tenureMonths: 24,
      );
      expect(s.every((y) => y.interestPaid == 0), isTrue);
      expect(s.first.principalPaid, 60000);
    });
  });

  group('formatters', () {
    test('compactInr', () {
      expect(compactInr(950), '₹950');
      expect(compactInr(25000), '₹25K');
      expect(compactInr(450000), '₹4.5L');
      expect(compactInr(12000000), '₹1.2Cr');
    });
  });
}
