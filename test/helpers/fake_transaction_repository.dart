import 'dart:async';

import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/repositories/transaction_repository.dart';

/// Hand-written fake that records calls; the project has no Mockito codegen.
class FakeTransactionRepository implements TransactionRepository {
  FakeTransactionRepository({
    this.getAllResult,
    this.saveResult,
    this.deleteResult,
    List<Result<List<TransactionEntity>>>? initialWatchEvents,
  }) : initialWatchEvents = initialWatchEvents ?? [];

  /// Canned responses; null falls back to success.
  Result<List<TransactionEntity>>? getAllResult;
  Result<int>? saveResult;
  Result<void>? deleteResult;

  /// Events pushed when a watch subscription starts.
  List<Result<List<TransactionEntity>>> initialWatchEvents;

  int getAllCallCount = 0;
  int watchCallCount = 0;
  int saveCallCount = 0;
  int deleteCallCount = 0;
  int activeWatchCount = 0;
  int watchCancelCount = 0;
  TransactionEntity? savedTransaction;
  int? deletedId;

  final List<StreamController<Result<List<TransactionEntity>>>> _controllers = [];
  StreamController<Result<List<TransactionEntity>>>? _latestController;

  @override
  Future<Result<List<TransactionEntity>>> getAllTransactions() async {
    getAllCallCount++;
    return getAllResult ?? const Success(<TransactionEntity>[]);
  }

  @override
  Stream<Result<List<TransactionEntity>>> watchTransactions() {
    watchCallCount++;
    late final StreamController<Result<List<TransactionEntity>>> controller;
    controller = StreamController<Result<List<TransactionEntity>>>(
      onListen: () {
        activeWatchCount++;
        for (final event in initialWatchEvents) {
          scheduleMicrotask(() {
            if (!controller.isClosed) controller.add(event);
          });
        }
      },
      onCancel: () {
        activeWatchCount--;
        watchCancelCount++;
      },
    );
    _controllers.add(controller);
    _latestController = controller;
    return controller.stream;
  }

  /// Pushes an event to the most recently created watch stream.
  void emit(Result<List<TransactionEntity>> event) {
    final controller = _latestController;
    if (controller == null) {
      throw StateError('watchTransactions() has not been called');
    }
    if (!controller.isClosed) controller.add(event);
  }

  /// Closes all watch controllers; call in test tearDown.
  void dispose() {
    for (final controller in _controllers) {
      if (!controller.isClosed) {
        unawaited(controller.close());
      }
    }
  }

  @override
  Future<Result<int>> saveTransaction(TransactionEntity transaction) async {
    saveCallCount++;
    savedTransaction = transaction;
    return saveResult ?? const Success(1);
  }

  @override
  Future<Result<void>> deleteTransaction(int id) async {
    deleteCallCount++;
    deletedId = id;
    return deleteResult ?? const Success(null);
  }
}
