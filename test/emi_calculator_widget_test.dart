import 'package:emi_calculator/emi_calculator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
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

  testWidgets('months unit computes monthly tenure', (t) async {
    await _pump(t);
    await t.tap(find.text('Months'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('amountField')), '100000');
    await t.enterText(find.byKey(const Key('rateField')), '12');
    await t.enterText(find.byKey(const Key('tenureField')), '12');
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

  TextField fieldOf(WidgetTester t, String key) => t.widget<TextField>(
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField)),
  );

  testWidgets('amount is grouped Indian-style while typing', (t) async {
    await _pump(t);
    await t.enterText(find.byKey(const Key('amountField')), '1000000');
    await t.pump();
    expect(fieldOf(t, 'amountField').controller!.text, '10,00,000');
  });

  testWidgets('switching years → months keeps the same loan', (t) async {
    await _pump(t);
    await t.enterText(find.byKey(const Key('amountField')), '1000000');
    await t.enterText(find.byKey(const Key('rateField')), '10');
    await t.enterText(find.byKey(const Key('tenureField')), '20');
    await t.pumpAndSettle();
    await t.tap(find.text('Months'));
    await t.pumpAndSettle();
    expect(fieldOf(t, 'tenureField').controller!.text, '240');
    expect(find.text('₹9,650.22'), findsOneWidget);
  });

  testWidgets('dragging the slider updates the field', (t) async {
    await _pump(t);
    final slider = find.descendant(
      of: find.byKey(const Key('rateField')),
      matching: find.byType(Slider),
    );
    await t.tap(slider); // centre of a 1–30 track ≈ 15.5%
    await t.pump();
    final v = double.parse(fieldOf(t, 'rateField').controller!.text);
    expect(v, inInclusiveRange(14, 17));
  });

  testWidgets('schedule expands to one row per year', (t) async {
    await _pump(t);
    await t.enterText(find.byKey(const Key('amountField')), '500000');
    await t.enterText(find.byKey(const Key('rateField')), '10.5');
    await t.enterText(find.byKey(const Key('tenureField')), '5');
    await t.pumpAndSettle();
    expect(find.textContaining('5 years'), findsOneWidget);
    await t.ensureVisible(find.byKey(const Key('scheduleTile')));
    await t.tap(find.text('Repayment schedule'));
    await t.pumpAndSettle();
    expect(find.text('Balance'), findsOneWidget);
    expect(find.text('₹0'), findsOneWidget); // closes at zero in year 5
    expect(find.text('₹80,252'), findsOneWidget); // full rupees at 800px
  });

  testWidgets('copy puts a summary on the clipboard', (t) async {
    String? copied;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await _pump(t);
    await t.enterText(find.byKey(const Key('amountField')), '1000000');
    await t.enterText(find.byKey(const Key('rateField')), '10');
    await t.enterText(find.byKey(const Key('tenureField')), '20');
    await t.pumpAndSettle();
    await t.ensureVisible(find.byTooltip('Copy summary'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Copy summary'));
    await t.pumpAndSettle();
    expect(copied, contains('Monthly EMI: ₹9,650.22'));
    expect(find.text('EMI summary copied to clipboard'), findsOneWidget);
  });
}
