import '../../../../core/error/result.dart';
import '../entities/transaction_entity.dart';

/// Domain/data contract; every method returns [Result] instead of throwing.
abstract class TransactionRepository {
  /// Returns transactions in the order the database yields them.
  Future<Result<List<TransactionEntity>>> getAllTransactions();

  /// Persists [transaction] and returns the new row id.
  Future<Result<int>> saveTransaction(TransactionEntity transaction);

  /// Deletes the transaction identified by [id].
  Future<Result<void>> deleteTransaction(int id);
}
