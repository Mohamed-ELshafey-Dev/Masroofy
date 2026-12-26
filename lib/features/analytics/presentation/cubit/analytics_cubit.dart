import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/result.dart';
import '../../../../core/utils/constants.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/domain/usecases/watch_transactions_usecase.dart';
import '../../domain/usecases/get_analytics_summary_usecase.dart';
import 'analytics_state.dart';

/// Subscribes to the transaction watch stream and maps analytics summaries to
/// [AnalyticsState]; each screen owns its instance.
@injectable
class AnalyticsCubit extends Cubit<AnalyticsState> {
  final WatchTransactionsUseCase _watchTransactions;
  final GetAnalyticsSummaryUseCase _getAnalyticsSummary;

  StreamSubscription<Result<List<TransactionEntity>>>? _subscription;
  String _currencyCode = AppConstants.defaultCurrency;
  DateTime? _selectedMonth;
  List<TransactionEntity>? _latestTransactions;
  bool _hasStreamData = false;

  AnalyticsCubit(this._watchTransactions, this._getAnalyticsSummary)
    : super(const AnalyticsInitial());

  /// The currency used for analytics totals.
  String get currencyCode => _currencyCode;

  /// The selected month, or null before [load] has been called.
  DateTime? get selectedMonth => _selectedMonth;

  /// Loads the watch stream for [currencyCode] and [month].
  Future<void> load({
    required String currencyCode,
    required DateTime month,
  }) async {
    _currencyCode = currencyCode;
    _selectedMonth = month;
    emit(const AnalyticsLoading());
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

  /// Reloads using the current currency and selected month.
  ///
  /// Does nothing if [load] has never been called.
  Future<void> retry() async {
    final month = _selectedMonth;
    if (month == null) return;
    await load(currencyCode: _currencyCode, month: month);
  }

  /// Recomputes the summary for [month] without re-subscribing.
  void selectMonth(DateTime month) {
    if (month == _selectedMonth) return;
    _selectedMonth = month;
    if (_hasStreamData) _emitSummary();
  }

  /// Recomputes the summary for [currencyCode] without re-subscribing.
  void setCurrency(String currencyCode) {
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
        emit(AnalyticsError(failure));
    }
  }

  void _emitSummary() {
    final transactions = _latestTransactions;
    final month = _selectedMonth;
    if (transactions == null || month == null) return;
    if (transactions.isEmpty) {
      emit(const AnalyticsEmpty());
      return;
    }
    final summary = _getAnalyticsSummary(
      transactions: transactions,
      currencyCode: _currencyCode,
      selectedMonth: month,
    );
    emit(AnalyticsLoaded(summary));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
