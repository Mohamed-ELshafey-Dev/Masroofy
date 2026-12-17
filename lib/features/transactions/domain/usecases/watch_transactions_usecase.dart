import 'package:injectable/injectable.dart';
import '../../../../core/error/result.dart';
import '../entities/transaction_entity.dart';
import '../repositories/transaction_repository.dart';

/// Watches all transactions (newest first) as they change.
@injectable
class WatchTransactionsUseCase {
  final TransactionRepository _repository;

  const WatchTransactionsUseCase(this._repository);

  Stream<Result<List<TransactionEntity>>> call() =>
      _repository.watchTransactions();
}
