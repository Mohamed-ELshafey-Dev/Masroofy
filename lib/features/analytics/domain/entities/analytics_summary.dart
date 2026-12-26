import 'package:equatable/equatable.dart';

import 'category_total.dart';
import 'monthly_total.dart';

/// Analytics figures for one currency and selected month.
class AnalyticsSummary extends Equatable {
  /// Currency used for all totals.
  final String currencyCode;

  /// First day of the selected month in local time.
  final DateTime selectedMonth;

  /// The last `GetAnalyticsSummaryUseCase.monthlyWindowMonths` months ending
  /// at [selectedMonth], oldest first.
  final List<MonthlyTotal> monthlyTotals;

  /// Selected-month expense totals by category, largest first.
  final List<CategoryTotal> categoryTotals;

  const AnalyticsSummary({
    required this.currencyCode,
    required this.selectedMonth,
    required this.monthlyTotals,
    required this.categoryTotals,
  });

  @override
  List<Object?> get props => [
    currencyCode,
    selectedMonth,
    monthlyTotals,
    categoryTotals,
  ];
}
