import 'package:injectable/injectable.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../entities/transaction_entity.dart';
import '../repositories/transaction_repository.dart';

/// Validates and persists a transaction; every entry point is guarded here.
@injectable
class AddTransactionUseCase {
  final TransactionRepository _repository;

  const AddTransactionUseCase(this._repository);

  /// Returns the new row id, or a [ValidationFailure].
  Future<Result<int>> call(TransactionEntity transaction) async {
    if (!transaction.amount.isFinite || transaction.amount <= 0) {
      return Failed(
        ValidationFailure(
          'Amount must be greater than zero',
          code: ValidationCode.amountNotPositive,
        ),
      );
    }

    if (transaction.category.trim().isEmpty) {
      return Failed(
        ValidationFailure(
          'Category cannot be empty',
          code: ValidationCode.categoryEmpty,
        ),
      );
    }

    return _repository.saveTransaction(transaction);
  }
}
