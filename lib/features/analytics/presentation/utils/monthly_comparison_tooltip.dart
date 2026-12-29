import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/monthly_total.dart';
import 'analytics_month_label.dart';

/// Touch configuration for monthly comparison bars with on-screen tooltips.
BarTouchData buildMonthlyComparisonTouchData({
  required List<MonthlyTotal> monthlyTotals,
  required String currencyCode,
  required String localeName,
  required AppLocalizations l10n,
  required ThemeData theme,
  required ColorScheme scheme,
  required TextDirection textDirection,
}) {
  final tooltipTextStyle =
      theme.textTheme.labelMedium?.copyWith(
        color: scheme.onInverseSurface,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ) ??
      TextStyle(color: scheme.onInverseSurface, fontWeight: FontWeight.w600);

  return BarTouchData(
    enabled: true,
    handleBuiltInTouches: true,
    touchTooltipData: BarTouchTooltipData(
      tooltipBorderRadius: BorderRadius.circular(8),
      tooltipPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      tooltipMargin: 8,
      maxContentWidth: 200,
      tooltipBorder: BorderSide(color: scheme.outlineVariant),
      getTooltipColor: (_) => scheme.inverseSurface,
      fitInsideHorizontally: true,
      fitInsideVertically: true,
      getTooltipItem: (group, groupIndex, rod, rodIndex) {
        if (groupIndex < 0 || groupIndex >= monthlyTotals.length) return null;
        final total = monthlyTotals[groupIndex];
        final isIncome = rodIndex == 0;
        final amount = MoneyFormatter.format(
          isIncome ? total.incomeMinor : total.expenseMinor,
          currencyCode,
        );
        final month = analyticsMonthLabel(total.month, localeName);
        final series = isIncome ? l10n.monthlyIncome : l10n.expenses;
        return BarTooltipItem(
          '$month\n$series\n$amount',
          tooltipTextStyle,
          textAlign: TextAlign.center,
          textDirection: textDirection,
        );
      },
    ),
  );
}
