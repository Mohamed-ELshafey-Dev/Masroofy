import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/result.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/usecases/delete_transaction_usecase.dart';
import '../../domain/usecases/filter_transactions_usecase.dart';
import '../../domain/usecases/watch_transactions_usecase.dart';
import '../../domain/value_objects/transactions_filter.dart';
import 'transactions_state.dart';

/// Maps use-case results to [TransactionsState]; each screen owns its instance.
@injectable
class TransactionsCubit extends Cubit<TransactionsState> {
  final WatchTransactionsUseCase _watchTransactions;
  final DeleteTransactionUseCase _deleteTransaction;
  final FilterTransactionsUseCase _filterTransactions;

  StreamSubscription<Result<List<TransactionEntity>>>? _subscription;
  TransactionsFilter _filter = TransactionsFilter.none;
  List<TransactionEntity> _allTransactions = const [];
  bool _hasStreamData = false;

  TransactionsCubit(
    this._watchTransactions,
    this._deleteTransaction,
    this._filterTransactions,
  ) : super(const TransactionsInitial());

  /// The filter currently applied to streamed transactions.
  TransactionsFilter get filter => _filter;

  Future<void> load() async {
    emit(const TransactionsLoading());
    _hasStreamData = false;
    _allTransactions = const [];
    final previous = _subscription;
    _subscription = null;
    if (previous != null) {
      // Cancel the previous subscription without blocking the new one; the
      // cancel callback runs synchronously before the new listen.
      unawaited(previous.cancel());
    }
    if (isClosed) return;
    _subscription = _watchTransactions().listen(_onData);
  }

  /// Applies [filter] to the latest streamed list; matching logic lives in
  /// [FilterTransactionsUseCase].
  void setFilter(TransactionsFilter filter) {
    _filter = filter;
    if (!_hasStreamData) return;
    _emitFiltered();
  }

  void clearFilter() => setFilter(TransactionsFilter.none);

  void _onData(Result<List<TransactionEntity>> result) {
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        _allTransactions = data;
        _hasStreamData = true;
        _emitFiltered();
      case Failed(:final failure):
        _hasStreamData = false;
        _allTransactions = const [];
        emit(TransactionsError(failure));
    }
  }

  void _emitFiltered() {
    if (_allTransactions.isEmpty) {
      emit(const TransactionsEmpty());
      return;
    }
    final filtered = _filterTransactions(_allTransactions, _filter);
    if (filtered.isEmpty && _filter.isActive) {
      emit(TransactionsFilteredEmpty(_filter));
    } else if (filtered.isEmpty) {
      emit(const TransactionsEmpty());
    } else {
      emit(TransactionsLoaded(filtered));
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
        switch (state) {
          case TransactionsFilteredEmpty(:final filter):
            emit(TransactionsFilteredActionFailed(filter, failure));
          case TransactionsActionFailed(:final transactions):
            emit(TransactionsActionFailed(transactions, failure));
          case TransactionsLoaded(:final transactions):
            emit(TransactionsActionFailed(transactions, failure));
          case TransactionsInitial() ||
              TransactionsLoading() ||
              TransactionsEmpty() ||
              TransactionsError():
            // Deleting without a visible data state must not look like an
            // empty loaded list, so report the failure as TransactionsError.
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
