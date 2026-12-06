import 'package:material_ui/material_ui.dart';

import 'emi.dart';
import 'emi_controller.dart';
import 'formatters.dart';
import 'validators.dart';
import 'widgets/result_panel.dart';
import 'widgets/schedule_card.dart';
import 'widgets/slider_field.dart';

/// Drop-in EMI calculator.
///
/// Pass a [controller] to prefill or observe it from outside; otherwise the
/// widget owns one. Lays out in two columns at ≥ 900 px wide and stacks
/// on phones.
class EmiCalculator extends StatefulWidget {
  const EmiCalculator({super.key, this.controller, this.onResult});

  final EmiController? controller;
  final ValueChanged<EmiResult?>? onResult;

  static const wideBreakpoint = 900.0;

  @override
  State<EmiCalculator> createState() => _EmiCalculatorState();
}

class _EmiCalculatorState extends State<EmiCalculator> {
  late EmiController _c = widget.controller ?? EmiController();
  bool get _ownsController => widget.controller == null;
  EmiResult? _lastReported;

  @override
  void initState() {
    super.initState();
    _c.addListener(_onChange);
  }

  @override
  void didUpdateWidget(covariant EmiCalculator old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      _c.removeListener(_onChange);
      if (old.controller == null) _c.dispose();
      _c = widget.controller ?? EmiController();
      _c.addListener(_onChange);
    }
  }

  @override
  void dispose() {
    _c.removeListener(_onChange);
    if (_ownsController) _c.dispose();
    super.dispose();
  }

  void _onChange() {
    setState(() {});
    // Report only real changes, not every keystroke that keeps it invalid.
    if (!identical(_c.result, _lastReported)) {
      _lastReported = _c.result;
      widget.onResult?.call(_c.result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= EmiCalculator.wideBreakpoint;
        final inputs = _InputsCard(controller: _c);
        final results = _Results(controller: _c);

        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: inputs),
              const SizedBox(width: 24),
              Expanded(flex: 6, child: results),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [inputs, const SizedBox(height: 20), results],
        );
      },
    );
  }
}

class _InputsCard extends StatelessWidget {
  const _InputsCard({required this.controller});
  final EmiController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final theme = Theme.of(context);
    final years = c.unit == TenureUnit.years;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  'Loan details',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: c.reset,
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  label: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SliderField(
              key: const Key('amountField'),
              label: 'Loan amount',
              icon: Icons.account_balance_wallet_outlined,
              text: c.amount,
              onChanged: c.setAmount,
              prefix: '₹ ',
              hint: 'e.g. 5,00,000',
              errorText: c.errorFor(Field.amount),
              inputFormatters: [IndianGroupingFormatter()],
              parse: parseNumber,
              min: 10000,
              max: 10000000,
              divisions: 999,
              formatSliderValue: (v) => groupIndian(v.round().toString()),
              minLabel: '₹10K',
              maxLabel: '₹1Cr',
            ),
            const SizedBox(height: 24),
            SliderField(
              key: const Key('rateField'),
              label: 'Interest rate',
              icon: Icons.percent_rounded,
              text: c.rate,
              onChanged: c.setRate,
              suffix: '% p.a.',
              hint: 'e.g. 10.5',
              decimal: true,
              errorText: c.errorFor(Field.rate),
              parse: parseNumber,
              min: 1,
              max: 30,
              divisions: 290,
              formatSliderValue: (v) {
                final s = v.toStringAsFixed(1);
                return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
              },
              minLabel: '1%',
              maxLabel: '30%',
            ),
            const SizedBox(height: 24),
            SliderField(
              key: const Key('tenureField'),
              label: 'Loan tenure',
              icon: Icons.calendar_month_outlined,
              text: c.tenure,
              onChanged: c.setTenure,
              suffix: years ? 'years' : 'months',
              hint: years ? 'e.g. 5' : 'e.g. 60',
              errorText: c.errorFor(Field.tenure),
              parse: parseNumber,
              min: 1,
              max: years ? 30 : 360,
              divisions: years ? 29 : 359,
              formatSliderValue: (v) => v.round().toString(),
              minLabel: years ? '1 yr' : '1 mo',
              maxLabel: years ? '30 yrs' : '360 mo',
              trailing: SegmentedButton<TenureUnit>(
                key: const Key('unitToggle'),
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: TenureUnit.years, label: Text('Years')),
                  ButtonSegment(
                    value: TenureUnit.months,
                    label: Text('Months'),
                  ),
                ],
                selected: {c.unit},
                onSelectionChanged: (s) => c.setUnit(s.first),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.controller});
  final EmiController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final r = c.result;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmiHero(
          result: r,
          tenureMonths: c.tenureMonths,
          onCopy: r == null ? null : () => copyWithToast(context, c.summary()),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: r == null
              ? const _EmptyHint()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    BreakdownCard(result: r, principal: c.principal!),
                    const SizedBox(height: 20),
                    ScheduleCard(schedule: c.schedule, principal: c.principal!),
                  ],
                ),
        ),
      ],
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Row(
            children: [
              Icon(
                Icons.insights_rounded,
                size: 36,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Enter amount, rate and tenure to see your EMI, '
                  'the principal vs interest split and a year-by-year schedule.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
