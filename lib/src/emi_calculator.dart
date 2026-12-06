import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'emi.dart';
import 'validators.dart';

/// Self-contained, reusable EMI calculator widget.
///
/// Recalculates live as the user types; the result card only shows when all
/// three inputs are valid, so a half-typed value never shows a wrong EMI.
/// [onResult] lets a host screen react to results (analytics, CTA, etc.).
class EmiCalculator extends StatefulWidget {
  const EmiCalculator({
    super.key,
    this.initialAmount = '',
    this.initialRate = '',
    this.initialTenure = '',
    this.initialUnit = TenureUnit.years,
    this.onResult,
  });

  final String initialAmount;
  final String initialRate;
  final String initialTenure;
  final TenureUnit initialUnit;
  final ValueChanged<EmiResult?>? onResult;

  @override
  State<EmiCalculator> createState() => _EmiCalculatorState();
}

class _EmiCalculatorState extends State<EmiCalculator> {
  late final TextEditingController _amount = TextEditingController(
    text: widget.initialAmount,
  );
  late final TextEditingController _rate = TextEditingController(
    text: widget.initialRate,
  );
  late final TextEditingController _tenure = TextEditingController(
    text: widget.initialTenure,
  );
  late TenureUnit _unit = widget.initialUnit;

  // Errors are shown only after the user has touched a field, so the form
  // doesn't open covered in red.
  final Set<String> _touched = {};

  EmiResult? _result;

  @override
  void initState() {
    super.initState();
    if (widget.initialAmount.isNotEmpty) _touched.addAll(['a', 'r', 't']);
    _recalculate(notify: false);
  }

  @override
  void dispose() {
    _amount.dispose();
    _rate.dispose();
    _tenure.dispose();
    super.dispose();
  }

  String? get _amountError => validateAmount(_amount.text);
  String? get _rateError => validateRate(_rate.text);
  String? get _tenureError => validateTenure(_tenure.text, _unit);

  void _recalculate({bool notify = true}) {
    EmiResult? next;
    if (_amountError == null && _rateError == null && _tenureError == null) {
      final months =
          parseNumber(_tenure.text)!.round() *
          (_unit == TenureUnit.years ? 12 : 1);
      next = calculateEmi(
        principal: parseNumber(_amount.text)!,
        annualRatePercent: parseNumber(_rate.text)!,
        tenureMonths: months,
      );
    }
    _result = next;
    if (notify) {
      setState(() {});
      widget.onResult?.call(next);
    }
  }

  void _onChanged(String field) {
    _touched.add(field);
    _recalculate();
  }

  void _reset() {
    _amount.clear();
    _rate.clear();
    _tenure.clear();
    _touched.clear();
    _recalculate();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _NumberField(
          key: const Key('amountField'),
          controller: _amount,
          label: 'Loan amount',
          prefix: '₹ ',
          hint: 'e.g. 5,00,000',
          errorText: _touched.contains('a') ? _amountError : null,
          allowDecimal: false,
          onChanged: (_) => _onChanged('a'),
        ),
        const SizedBox(height: 16),
        _NumberField(
          key: const Key('rateField'),
          controller: _rate,
          label: 'Interest rate',
          suffix: '% p.a.',
          hint: 'e.g. 10.5',
          errorText: _touched.contains('r') ? _rateError : null,
          allowDecimal: true,
          onChanged: (_) => _onChanged('r'),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _NumberField(
                key: const Key('tenureField'),
                controller: _tenure,
                label: 'Tenure',
                hint: _unit == TenureUnit.years ? 'e.g. 5' : 'e.g. 60',
                errorText: _touched.contains('t') ? _tenureError : null,
                allowDecimal: false,
                onChanged: (_) => _onChanged('t'),
              ),
            ),
            const SizedBox(width: 12),
            SegmentedButton<TenureUnit>(
              key: const Key('unitToggle'),
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: TenureUnit.years, label: Text('Years')),
                ButtonSegment(value: TenureUnit.months, label: Text('Months')),
              ],
              selected: {_unit},
              onSelectionChanged: (s) {
                _unit = s.first;
                _recalculate();
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(onPressed: _reset, child: const Text('Reset')),
        ),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          // Default layout centres children loosely; stretch them instead.
          layoutBuilder: (current, previous) => Stack(
            children: [
              ...previous,
              if (current != null)
                SizedBox(width: double.infinity, child: current),
            ],
          ),
          child: _result == null
              ? _Placeholder(key: const ValueKey('empty'), theme: theme)
              : _ResultCard(
                  key: const ValueKey('result'),
                  result: _result!,
                  principal: parseNumber(_amount.text)!,
                ),
        ),
      ],
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    super.key,
    required this.controller,
    required this.label,
    required this.onChanged,
    required this.allowDecimal,
    this.hint,
    this.prefix,
    this.suffix,
    this.errorText,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? prefix;
  final String? suffix;
  final String? errorText;
  final bool allowDecimal;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
      // Block letters at the keyboard level; range checks happen in the
      // validators so the user gets a message instead of a key that "does
      // nothing".
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          allowDecimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9,]'),
        ),
        LengthLimitingTextInputFormatter(15),
      ],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixText: prefix,
        suffixText: suffix,
        errorText: errorText,
        border: const OutlineInputBorder(),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({super.key, required this.theme});
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Enter amount, rate and tenure to see your EMI.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({super.key, required this.result, required this.principal});

  final EmiResult result;
  final double principal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final principalShare = result.totalPayment == 0
        ? 1.0
        : principal / result.totalPayment;

    return Card(
      elevation: 0,
      color: cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Monthly EMI',
              style: theme.textTheme.labelLarge?.copyWith(
                color: cs.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formatInr(result.monthlyEmi),
              key: const Key('emiValue'),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: principalShare,
                minHeight: 8,
                color: cs.primary,
                backgroundColor: cs.tertiary,
                semanticsLabel: 'Principal versus interest share',
              ),
            ),
            const SizedBox(height: 12),
            _row(
              context,
              'Principal',
              formatInr(principal),
              cs.primary,
              const Key('principalValue'),
            ),
            _row(
              context,
              'Total interest',
              formatInr(result.totalInterest),
              cs.tertiary,
              const Key('interestValue'),
            ),
            const Divider(height: 20),
            _row(
              context,
              'Total payable',
              formatInr(result.totalPayment),
              null,
              const Key('totalValue'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String value,
    Color? dot,
    Key valueKey,
  ) {
    final style = Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          if (dot != null) ...[
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(child: Text(label, style: style)),
          Text(
            value,
            key: valueKey,
            style: style?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
