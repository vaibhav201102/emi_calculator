import 'package:emi_calculator/emi_calculator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester t, {ValueChanged<EmiResult?>? onResult}) =>
    t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: EmiCalculator(onResult: onResult)),
        ),
      ),
    );

void main() {
  testWidgets('shows placeholder and no errors before input', (t) async {
    await _pump(t);
    expect(
      find.textContaining('Enter amount, rate and tenure'),
      findsOneWidget,
    );
    expect(find.text('Enter a loan amount'), findsNothing);
  });

  testWidgets('computes EMI live from valid input', (t) async {
    EmiResult? last;
    await _pump(t, onResult: (r) => last = r);

    await t.enterText(find.byKey(const Key('amountField')), '10,00,000');
    await t.enterText(find.byKey(const Key('rateField')), '10');
    await t.enterText(find.byKey(const Key('tenureField')), '20');
    await t.pumpAndSettle();

    expect(find.text('₹9,650.22'), findsOneWidget);
    expect(find.text('₹13,16,051.95'), findsOneWidget);
    expect(last?.monthlyEmi, 9650.22);
  });

  testWidgets('switching to months recalculates', (t) async {
    await _pump(t);
    await t.enterText(find.byKey(const Key('amountField')), '100000');
    await t.enterText(find.byKey(const Key('rateField')), '12');
    await t.enterText(find.byKey(const Key('tenureField')), '12');
    await t.tap(find.text('Months'));
    await t.pumpAndSettle();
    expect(find.text('₹8,884.88'), findsOneWidget);
  });

  testWidgets('invalid input shows error and hides result', (t) async {
    await _pump(t);
    await t.enterText(find.byKey(const Key('amountField')), '500');
    await t.enterText(find.byKey(const Key('rateField')), '60');
    await t.enterText(find.byKey(const Key('tenureField')), '40');
    await t.pumpAndSettle();

    expect(find.text('Minimum amount is ₹1,000'), findsOneWidget);
    expect(find.text('Maximum rate is 50% p.a.'), findsOneWidget);
    expect(find.text('Maximum tenure is 30 years'), findsOneWidget);
    expect(find.byKey(const Key('emiValue')), findsNothing);
  });

  testWidgets('letters are blocked at the keyboard', (t) async {
    await _pump(t);
    await t.enterText(find.byKey(const Key('amountField')), 'abc');
    await t.pump();
    final field = t.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('amountField')),
        matching: find.byType(TextField),
      ),
    );
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('reset clears everything', (t) async {
    await _pump(t);
    await t.enterText(find.byKey(const Key('amountField')), '100000');
    await t.enterText(find.byKey(const Key('rateField')), '12');
    await t.enterText(find.byKey(const Key('tenureField')), '1');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('emiValue')), findsOneWidget);

    await t.tap(find.text('Reset'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('emiValue')), findsNothing);
    expect(find.text('Enter a loan amount'), findsNothing);
  });
}
