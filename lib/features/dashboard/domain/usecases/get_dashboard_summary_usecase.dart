import 'package:injectable/injectable.dart';

import '../../../../core/utils/transaction_type.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../entities/dashboard_summary.dart';

/// Pure dashboard calculation: totals only for the active currency (never
/// summing raw minor units across currencies), recent five across all
/// currencies in the order provided by the repository (newest first).
@injectable
class GetDashboardSummaryUseCase {
  const GetDashboardSummaryUseCase();

  static const int recentLimit = 5;

  DashboardSummary call({
    required List<TransactionEntity> transactions,
    required String currencyCode,
  }) {
    var totalIncome = 0;
    var totalExpense = 0;
    for (final transaction in transactions) {
      if (transaction.currencyCode != currencyCode) continue;
      switch (transaction.type) {
        case TransactionType.income:
          totalIncome += transaction.amountMinor;
        case TransactionType.expense:
          totalExpense += transaction.amountMinor;
      }
    }
    return DashboardSummary(
      currencyCode: currencyCode,
      totalIncomeMinor: totalIncome,
      totalExpenseMinor: totalExpense,
      recentTransactions: transactions
          .take(recentLimit)
          .toList(growable: false),
    );
  }
}
