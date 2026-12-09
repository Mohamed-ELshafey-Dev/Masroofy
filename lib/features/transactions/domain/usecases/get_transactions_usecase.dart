import 'package:injectable/injectable.dart';
import '../../../../core/error/result.dart';
import '../entities/transaction_entity.dart';
import '../repositories/transaction_repository.dart';

/// Fetches all transactions; the only path Blocs use to read them.
@injectable
class GetTransactionsUseCase {
  final TransactionRepository _repository;

  const GetTransactionsUseCase(this._repository);

  Future<Result<List<TransactionEntity>>> call() =>
      _repository.getAllTransactions();
}
