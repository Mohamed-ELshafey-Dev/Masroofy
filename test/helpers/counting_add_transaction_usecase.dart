import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/usecases/add_transaction_usecase.dart';

/// Wraps the real use case while counting calls for cubit tests.
class CountingAddTransactionUseCase extends AddTransactionUseCase {
  int calls = 0;

  CountingAddTransactionUseCase(super.repository);

  @override
  Future<Result<int>> call(TransactionEntity transaction) {
    calls++;
    return super.call(transaction);
  }
}
