import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/repositories/transaction_repository.dart';

/// Hand-written fake that records calls; the project has no Mockito codegen.
class FakeTransactionRepository implements TransactionRepository {
  FakeTransactionRepository({
    this.getAllResult,
    this.saveResult,
    this.deleteResult,
  });

  /// Canned responses; null falls back to success.
  Result<List<TransactionEntity>>? getAllResult;
  Result<int>? saveResult;
  Result<void>? deleteResult;

  int getAllCallCount = 0;
  int saveCallCount = 0;
  int deleteCallCount = 0;
  TransactionEntity? savedTransaction;
  int? deletedId;

  @override
  Future<Result<List<TransactionEntity>>> getAllTransactions() async {
    getAllCallCount++;
    return getAllResult ?? const Success(<TransactionEntity>[]);
  }

  @override
  Future<Result<int>> saveTransaction(TransactionEntity transaction) async {
    saveCallCount++;
    savedTransaction = transaction;
    return saveResult ?? const Success(1);
  }

  @override
  Future<Result<void>> deleteTransaction(int id) async {
    deleteCallCount++;
    deletedId = id;
    return deleteResult ?? const Success(null);
  }
}
