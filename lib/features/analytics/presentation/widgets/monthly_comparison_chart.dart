import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/monthly_total.dart';
import '../utils/analytics_month_label.dart';
import '../utils/monthly_comparison_tooltip.dart';

/// Grouped four-month income and expense bars with a left-to-right time axis.
class MonthlyComparisonChart extends StatelessWidget {
  final List<MonthlyTotal> monthlyTotals;
  final String currencyCode;
  final String localeName;

  const MonthlyComparisonChart({
    super.key,
    required this.monthlyTotals,
    required this.currencyCode,
    required this.localeName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final maxValue = monthlyTotals.fold<int>(0, (max, total) {
      final localMax = total.incomeMinor > total.expenseMinor
          ? total.incomeMinor
          : total.expenseMinor;
      return localMax > max ? localMax : max;
    });
    final semantics = monthlyTotals
        .map(
          (total) => l10n.monthlyBarSemantics(
            analyticsMonthLabel(total.month, localeName, includeYear: false),
            MoneyFormatter.format(total.incomeMinor, currencyCode),
            MoneyFormatter.format(total.expenseMinor, currencyCode),
          ),
        )
        .join('\n');
    final barRadius = const BorderRadius.vertical(top: Radius.circular(4));

    return Semantics(
      key: const ValueKey('analytics-monthly-chart'),
      container: true,
      label: semantics,
      child: ExcludeSemantics(
        child: SizedBox(
          height: 220,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: BarChart(
              BarChartData(
                maxY: maxValue > 0 ? maxValue * 1.15 : 1,
                minY: 0,
                alignment: BarChartAlignment.spaceAround,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    bottom: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
                barTouchData: buildMonthlyComparisonTouchData(
                  monthlyTotals: monthlyTotals,
                  currencyCode: currencyCode,
                  localeName: localeName,
                  l10n: l10n,
                  theme: theme,
                  scheme: scheme,
                  textDirection: Directionality.of(context),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 34,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= monthlyTotals.length) {
                          return const SizedBox.shrink();
                        }
                        final isCurrent = index == monthlyTotals.length - 1;
                        return SideTitleWidget(
                          meta: meta,
                          space: 8,
                          child: Text(
                            analyticsMonthLabel(
                              monthlyTotals[index].month,
                              localeName,
                              includeYear: false,
                              abbreviated: true,
                            ),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: isCurrent
                                  ? scheme.onSurface
                                  : scheme.onSurfaceVariant,
                              fontWeight: isCurrent ? FontWeight.w600 : null,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < monthlyTotals.length; i++)
                    BarChartGroupData(
                      x: i,
                      barsSpace: 6,
                      barRods: [
                        BarChartRodData(
                          toY: monthlyTotals[i].incomeMinor.toDouble(),
                          color: scheme.primary,
                          width: 12,
                          borderRadius: barRadius,
                        ),
                        BarChartRodData(
                          toY: monthlyTotals[i].expenseMinor.toDouble(),
                          color: scheme.onSurfaceVariant,
                          width: 12,
                          borderRadius: barRadius,
                        ),
                      ],
                    ),
                ],
              ),
              duration: Duration.zero,
            ),
          ),
        ),
      ),
    );
  }
}
