import 'package:equatable/equatable.dart';

/// Income and expense totals for one calendar month in a single currency.
class MonthlyTotal extends Equatable {
  /// First day of the month in local time.
  final DateTime month;

  /// Sum of income transactions in the active currency, in minor units.
  final int incomeMinor;

  /// Sum of expense transactions in the active currency, in minor units.
  final int expenseMinor;

  const MonthlyTotal({
    required this.month,
    required this.incomeMinor,
    required this.expenseMinor,
  });

  @override
  List<Object?> get props => [month, incomeMinor, expenseMinor];
}
