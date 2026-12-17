import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/result.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/usecases/delete_transaction_usecase.dart';
import '../../domain/usecases/watch_transactions_usecase.dart';
import 'transactions_state.dart';

/// Maps use-case results to [TransactionsState]; each screen owns its instance.
@injectable
class TransactionsCubit extends Cubit<TransactionsState> {
  final WatchTransactionsUseCase _watchTransactions;
  final DeleteTransactionUseCase _deleteTransaction;

  StreamSubscription<Result<List<TransactionEntity>>>? _subscription;

  TransactionsCubit(this._watchTransactions, this._deleteTransaction)
    : super(const TransactionsInitial());

  Future<void> load() async {
    emit(const TransactionsLoading());
    final previous = _subscription;
    _subscription = null;
    if (previous != null) {
      await previous.cancel();
    }
    if (isClosed) return;
    _subscription = _watchTransactions().listen(_onData);
  }

  void _onData(Result<List<TransactionEntity>> result) {
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        emit(
          data.isEmpty ? const TransactionsEmpty() : TransactionsLoaded(data),
        );
      case Failed(:final failure):
        emit(TransactionsError(failure));
    }
  }

  /// Deletes a transaction; the watch stream emits the updated list on success.
  Future<void> delete(int id) async {
    final result = await _deleteTransaction(id);
    if (isClosed) return;

    switch (result) {
      case Success():
        break;
      case Failed(:final failure):
        final current = switch (state) {
          TransactionsActionFailed(:final transactions) => transactions,
          TransactionsLoaded(:final transactions) => transactions,
          _ => null,
        };
        if (current != null) {
          emit(TransactionsActionFailed(current, failure));
        } else {
          // Deleting from a non-loaded state must not look like an empty
          // loaded list, so reuse TransactionsError to report the failure.
          emit(TransactionsError(failure));
        }
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
