import 'package:equatable/equatable.dart';

import '../../../transactions/domain/entities/transaction_entity.dart';

/// Dashboard figures for the active currency plus the latest transactions
/// across all currencies (each retaining its own currency code).
class DashboardSummary extends Equatable {
  /// Currency used for [totalIncomeMinor], [totalExpenseMinor] and balance.
  final String currencyCode;

  /// Sum of income transactions in [currencyCode] only.
  final int totalIncomeMinor;

  /// Sum of expense transactions in [currencyCode] only.
  final int totalExpenseMinor;

  /// Up to the five most recent transactions, regardless of currency.
  final List<TransactionEntity> recentTransactions;

  const DashboardSummary({
    required this.currencyCode,
    required this.totalIncomeMinor,
    required this.totalExpenseMinor,
    required this.recentTransactions,
  });

  /// Net balance in [currencyCode] minor units.
  int get balanceMinor => totalIncomeMinor - totalExpenseMinor;

  @override
  List<Object?> get props => [
    currencyCode,
    totalIncomeMinor,
    totalExpenseMinor,
    recentTransactions,
  ];
}
