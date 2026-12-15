import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/result.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/usecases/delete_transaction_usecase.dart';
import '../../domain/usecases/get_transactions_usecase.dart';
import 'transactions_state.dart';

/// Maps use-case results to [TransactionsState]; each screen owns its instance.
@injectable
class TransactionsCubit extends Cubit<TransactionsState> {
  final GetTransactionsUseCase _getTransactions;
  final DeleteTransactionUseCase _deleteTransaction;

  TransactionsCubit(this._getTransactions, this._deleteTransaction)
      : super(const TransactionsInitial());

  Future<void> load() async {
    emit(const TransactionsLoading());
    await _fetch();
  }

  Future<void> _fetch() async {
    final result = await _getTransactions();

    switch (result) {
      case Success(:final data):
        emit(data.isEmpty
            ? const TransactionsEmpty()
            : TransactionsLoaded(data));
      case Failed(:final failure):
        emit(TransactionsError(failure));
    }
  }

  /// Deletes and reloads without a spinner; a failed delete keeps the list.
  Future<void> delete(int id) async {
    final current = switch (state) {
      TransactionsLoaded(:final transactions) => transactions,
      _ => const <TransactionEntity>[],
    };

    final result = await _deleteTransaction(id);

    switch (result) {
      case Success():
        await _fetch();
      case Failed(:final failure):
        emit(TransactionsActionFailed(current, failure));
    }
  }
}
