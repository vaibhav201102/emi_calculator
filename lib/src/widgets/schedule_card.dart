import 'package:material_ui/material_ui.dart';

import '../emi.dart';
import '../formatters.dart';
import '../theme.dart';
import '../validators.dart';

/// Year-by-year amortisation: how each year's payments split between
/// principal and interest, and how much is still owed.
class ScheduleCard extends StatelessWidget {
  const ScheduleCard({
    super.key,
    required this.schedule,
    required this.principal,
  });

  final List<AmortizationYear> schedule;
  final double principal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.emiColors;
    final muted = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    const num = [FontFeature.tabularFigures()];

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: const Key('scheduleTile'),
          tilePadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Icon(
            Icons.table_chart_outlined,
            color: theme.colorScheme.primary,
          ),
          title: Text(
            'Repayment schedule',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            '${schedule.length} year${schedule.length == 1 ? '' : 's'} · principal vs interest each year',
            style: muted,
          ),
          children: [
            LayoutBuilder(
              builder: (context, c) {
                // Full rupees when there's room; compact (₹4.2L) on narrow phones.
                // One format per render, never mixed within a column.
                final String Function(double) fmt = c.maxWidth >= 480
                    ? (v) => formatInr(v).replaceAll(RegExp(r'\.\d\d$'), '')
                    : compactInr;
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 48,
                            child: Text('Year', style: muted),
                          ),
                          Expanded(
                            child: Text(
                              'Principal',
                              style: muted,
                              textAlign: TextAlign.right,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Interest',
                              style: muted,
                              textAlign: TextAlign.right,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Balance',
                              style: muted,
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (final (i, y) in schedule.indexed)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: i.isEven
                              ? theme.colorScheme.primary.withValues(
                                  alpha: 0.04,
                                )
                              : null,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  width: 48,
                                  child: Text(
                                    '${y.year}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    fmt(y.principalPaid),
                                    textAlign: TextAlign.right,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.principal,
                                      fontWeight: FontWeight.w600,
                                      fontFeatures: num,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    fmt(y.interestPaid),
                                    textAlign: TextAlign.right,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.interest,
                                      fontWeight: FontWeight.w600,
                                      fontFeatures: num,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    fmt(y.closingBalance),
                                    textAlign: TextAlign.right,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontFeatures: num,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: y.progress(principal),
                                minHeight: 4,
                                color: colors.principal,
                                backgroundColor: colors.principal.withValues(
                                  alpha: 0.12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
