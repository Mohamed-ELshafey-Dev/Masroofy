import 'package:injectable/injectable.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../repositories/transaction_repository.dart';

/// Deletes a transaction; rejects non-positive ids.
@injectable
class DeleteTransactionUseCase {
  final TransactionRepository _repository;

  const DeleteTransactionUseCase(this._repository);

  Future<Result<void>> call(int id) async {
    if (id <= 0) {
      return Failed(
        ValidationFailure(
          'Invalid transaction id: $id',
          code: ValidationCode.invalidId,
        ),
      );
    }

    return _repository.deleteTransaction(id);
  }
}
