import 'package:injectable/injectable.dart';

import '../../../../core/utils/transaction_type.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../entities/analytics_summary.dart';
import '../entities/category_total.dart';
import '../entities/monthly_total.dart';

/// Pure analytics calculation for the active currency only.
@injectable
class GetAnalyticsSummaryUseCase {
  const GetAnalyticsSummaryUseCase();

  /// Number of months in the monthly trend, including the selected month.
  static const int monthlyWindowMonths = 4;

  AnalyticsSummary call({
    required List<TransactionEntity> transactions,
    required String currencyCode,
    required DateTime selectedMonth,
  }) {
    final selected = DateTime(selectedMonth.year, selectedMonth.month);
    final months = List<DateTime>.generate(monthlyWindowMonths, (index) {
      final offset = monthlyWindowMonths - 1 - index;
      return DateTime(selected.year, selected.month - offset);
    });
    final windowKeys = {for (final month in months) (month.year, month.month)};
    final incomeByMonth = <(int, int), int>{};
    final expenseByMonth = <(int, int), int>{};
    final categoryAmounts = <String, int>{};

    for (final transaction in transactions) {
      if (transaction.currencyCode != currencyCode) continue;
      final localDate = transaction.date.toLocal();
      final key = (localDate.year, localDate.month);
      if (!windowKeys.contains(key)) continue;

      switch (transaction.type) {
        case TransactionType.income:
          incomeByMonth[key] =
              (incomeByMonth[key] ?? 0) + transaction.amountMinor;
        case TransactionType.expense:
          expenseByMonth[key] =
              (expenseByMonth[key] ?? 0) + transaction.amountMinor;
          if (key == (selected.year, selected.month)) {
            categoryAmounts[transaction.category] =
                (categoryAmounts[transaction.category] ?? 0) +
                transaction.amountMinor;
          }
      }
    }

    final monthlyTotals = [
      for (final month in months)
        MonthlyTotal(
          month: month,
          incomeMinor: incomeByMonth[(month.year, month.month)] ?? 0,
          expenseMinor: expenseByMonth[(month.year, month.month)] ?? 0,
        ),
    ];
    final categoryTotals =
        [
          for (final entry in categoryAmounts.entries)
            CategoryTotal(category: entry.key, amountMinor: entry.value),
        ]..sort((a, b) {
          final byAmount = b.amountMinor.compareTo(a.amountMinor);
          if (byAmount != 0) return byAmount;
          return a.category.compareTo(b.category);
        });

    return AnalyticsSummary(
      currencyCode: currencyCode,
      selectedMonth: selected,
      monthlyTotals: monthlyTotals,
      categoryTotals: categoryTotals,
    );
  }
}
