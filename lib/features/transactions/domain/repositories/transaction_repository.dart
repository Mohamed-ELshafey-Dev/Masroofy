import '../../../../core/error/result.dart';
import '../entities/transaction_entity.dart';

/// Domain/data contract; every method returns [Result] instead of throwing.
abstract class TransactionRepository {
  /// Returns transactions newest first: date descending, then id descending.
  Future<Result<List<TransactionEntity>>> getAllTransactions();

  /// Watches transactions newest first (date desc, id desc); emits on every
  /// insert or delete.
  Stream<Result<List<TransactionEntity>>> watchTransactions();

  /// Persists [transaction] and returns the new row id.
  Future<Result<int>> saveTransaction(TransactionEntity transaction);

  /// Deletes the transaction identified by [id].
  Future<Result<void>> deleteTransaction(int id);
}
