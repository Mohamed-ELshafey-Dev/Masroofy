import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/result.dart';
import '../../../../core/utils/constants.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/domain/usecases/watch_transactions_usecase.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../domain/usecases/get_dashboard_summary_usecase.dart';
import 'dashboard_state.dart';

/// Subscribes to the transaction watch stream and maps summary results to
/// [DashboardState]; each screen owns its instance.
@injectable
class DashboardCubit extends Cubit<DashboardState> {
  final WatchTransactionsUseCase _watchTransactions;
  final GetDashboardSummaryUseCase _getSummary;

  StreamSubscription<Result<List<TransactionEntity>>>? _subscription;
  String _currencyCode = AppConstants.defaultCurrency;
  List<TransactionEntity>? _latestTransactions;
  bool _hasStreamData = false;

  DashboardCubit(this._watchTransactions, this._getSummary)
    : super(const DashboardInitial());

  /// The currency used for dashboard totals.
  String get currencyCode => _currencyCode;

  /// Loads the watch stream; [currencyCode] defaults to the current one.
  Future<void> load({String? currencyCode}) async {
    if (currencyCode != null) _currencyCode = currencyCode;
    emit(const DashboardLoading());
    _hasStreamData = false;
    _latestTransactions = null;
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

  /// Recomputes the summary for [currencyCode] without re-subscribing.
  void setCurrencyCode(String currencyCode) {
    if (currencyCode == _currencyCode) return;
    _currencyCode = currencyCode;
    if (_hasStreamData) _emitSummary();
  }

  void _onData(Result<List<TransactionEntity>> result) {
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        _hasStreamData = true;
        _latestTransactions = data;
        _emitSummary();
      case Failed(:final failure):
        _hasStreamData = false;
        _latestTransactions = null;
        emit(DashboardError(failure));
    }
  }

  void _emitSummary() {
    final transactions = _latestTransactions;
    if (transactions == null) return;
    if (transactions.isEmpty) {
      emit(const DashboardEmpty());
      return;
    }
    final DashboardSummary summary = _getSummary(
      transactions: transactions,
      currencyCode: _currencyCode,
    );
    emit(DashboardLoaded(summary));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
