import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../emi.dart';
import '../theme.dart';
import '../validators.dart';
import 'donut_chart.dart';

/// Gradient hero showing the monthly EMI, with a count-up when it changes.
class EmiHero extends StatelessWidget {
  const EmiHero({
    super.key,
    required this.result,
    required this.tenureMonths,
    required this.onCopy,
  });

  final EmiResult? result;
  final int? tenureMonths;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final emi = context.emiColors;
    final theme = Theme.of(context);
    final onHero = emi.onHero;
    final r = result;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 22, 16, 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [emi.heroStart, emi.heroEnd],
        ),
        boxShadow: [
          BoxShadow(
            color: emi.heroStart.withValues(alpha: 0.35),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Your monthly EMI',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: onHero.withValues(alpha: 0.85),
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Copy summary',
                onPressed: onCopy,
                color: onHero,
                disabledColor: onHero.withValues(alpha: 0.35),
                icon: const Icon(Icons.copy_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 2),
          if (r == null)
            Text(
              '₹ —',
              style: theme.textTheme.displaySmall?.copyWith(
                color: onHero.withValues(alpha: 0.6),
                fontWeight: FontWeight.w700,
              ),
            )
          else
            TweenAnimationBuilder<double>(
              tween: Tween(end: r.monthlyEmi),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formatInr(v == r.monthlyEmi ? v : v.roundToDouble()),
                  key: const Key('emiValue'),
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: onHero,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            r == null
                ? 'Enter loan details to see your EMI'
                : 'for $tenureMonths months · ${formatInr(r.totalPayment)} in total',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: onHero.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

/// Donut plus principal / interest / total rows.
class BreakdownCard extends StatelessWidget {
  const BreakdownCard({
    super.key,
    required this.result,
    required this.principal,
  });

  final EmiResult result;
  final double principal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.emiColors;
    final share = result.totalPayment == 0
        ? 1.0
        : principal / result.totalPayment;
    final interestPct = ((1 - share) * 100).toStringAsFixed(1);

    final donut = DonutChart(
      principalShare: share,
      principalColor: colors.principal,
      interestColor: colors.interest,
      center: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$interestPct%',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            'interest',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );

    final rows = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Row(
          label: 'Principal amount',
          value: formatInr(principal),
          color: colors.principal,
          valueKey: const Key('principalValue'),
        ),
        const SizedBox(height: 14),
        _Row(
          label: 'Total interest',
          value: formatInr(result.totalInterest),
          color: colors.interest,
          valueKey: const Key('interestValue'),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 14),
          child: Divider(height: 1),
        ),
        _Row(
          label: 'Total payable',
          value: formatInr(result.totalPayment),
          valueKey: const Key('totalValue'),
          emphasise: true,
        ),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: LayoutBuilder(
          builder: (context, c) {
            if (c.maxWidth < 420) {
              return Column(
                children: [donut, const SizedBox(height: 24), rows],
              );
            }
            return Row(
              children: [
                donut,
                const SizedBox(width: 28),
                Expanded(child: rows),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    required this.valueKey,
    this.color,
    this.emphasise = false,
  });

  final String label;
  final String value;
  final Key valueKey;
  final Color? color;
  final bool emphasise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        if (color != null) ...[
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: emphasise ? null : theme.colorScheme.onSurfaceVariant,
              fontWeight: emphasise ? FontWeight.w600 : null,
            ),
          ),
        ),
        Text(
          value,
          key: valueKey,
          style:
              (emphasise
                      ? theme.textTheme.titleMedium
                      : theme.textTheme.bodyLarge)
                  ?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
        ),
      ],
    );
  }
}

/// Copies [text] and confirms with a snackbar.
Future<void> copyWithToast(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(
        content: Text('EMI summary copied to clipboard'),
        behavior: SnackBarBehavior.floating,
        width: 320,
      ),
    );
}
