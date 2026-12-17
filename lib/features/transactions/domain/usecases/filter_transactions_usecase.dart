import 'package:injectable/injectable.dart';

import '../entities/transaction_entity.dart';
import '../value_objects/transactions_filter.dart';

/// Pure filter over a transaction list; returns a new list without mutating
/// the input.
@injectable
class FilterTransactionsUseCase {
  const FilterTransactionsUseCase();

  List<TransactionEntity> call(
    List<TransactionEntity> transactions,
    TransactionsFilter filter,
  ) {
    final query = (filter.query ?? '').trim().toLowerCase();
    return transactions.where((transaction) {
      if (filter.type != null && transaction.type != filter.type) {
        return false;
      }
      if (query.isEmpty) return true;
      final description = transaction.description?.toLowerCase() ?? '';
      final category = transaction.category.toLowerCase();
      return description.contains(query) || category.contains(query);
    }).toList(growable: false);
  }
}
