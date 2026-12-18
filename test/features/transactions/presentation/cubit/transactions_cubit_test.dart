import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/presentation/cubit/transactions_cubit.dart';
import 'package:masroofy/features/transactions/presentation/cubit/transactions_state.dart';

import '../../../../helpers/fake_transaction_repository.dart';
import '../../../../helpers/transactions_cubit_test_helpers.dart' as helpers;

void main() {
  late helpers.TransactionsCubitHarness harness;
  late FakeTransactionRepository repository;

  setUp(() {
    harness = helpers.TransactionsCubitHarness();
    repository = harness.repository;
  });

  TransactionsCubit buildCubit() => harness.buildCubit();

  group('TransactionsCubit', () {
    blocTest<TransactionsCubit, TransactionsState>(
      'load emits [Loading, Loaded] when the stream emits data',
      build: () => buildCubit(),
      act: (cubit) async {
        await cubit.load();
        repository.emit(Success([helpers.cubitTestEntity()]));
        await helpers.flushCubitEvents();
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>().having(
          (s) => s.transactions,
          'transactions',
          hasLength(1),
        ),
      ],
      verify: (_) {
        expect(repository.watchCallCount, 1);
      },
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'load emits [Loading, Empty] when the stream emits []',
      build: () => buildCubit(),
      act: (cubit) async {
        await cubit.load();
        repository.emit(const Success(<TransactionEntity>[]));
        await helpers.flushCubitEvents();
      },
      expect: () => [const TransactionsLoading(), const TransactionsEmpty()],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'load emits [Loading, Error] when the stream emits a failure',
      build: () => buildCubit(),
      act: (cubit) async {
        await cubit.load();
        repository.emit(const Failed(DatabaseFailure('db is down')));
        await helpers.flushCubitEvents();
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsError>().having(
          (s) => s.failure,
          'failure',
          isA<DatabaseFailure>(),
        ),
      ],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'load cancels the previous subscription and resubscribes',
      build: () => buildCubit(),
      act: (cubit) async {
        await cubit.load();
        repository.emit(Success([helpers.cubitTestEntity()]));
        await helpers.flushCubitEvents();
        expect(repository.activeWatchCount, 1);
        await cubit.load();
        expect(repository.watchCancelCount, 1);
        expect(repository.activeWatchCount, 1);
        repository.emit(Success([helpers.cubitTestEntity(id: 2)]));
        await helpers.flushCubitEvents();
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>().having(
          (s) => s.transactions.single.id,
          'id',
          1,
        ),
        const TransactionsLoading(),
        isA<TransactionsLoaded>().having(
          (s) => s.transactions.single.id,
          'id',
          2,
        ),
      ],
      verify: (_) {
        expect(repository.watchCallCount, 2);
      },
    );

    test('close cancels the watch subscription', () async {
      final cubit = buildCubit();
      await cubit.load();
      expect(repository.activeWatchCount, 1);

      await cubit.close();

      expect(repository.activeWatchCount, 0);
      expect(repository.watchCancelCount, 1);
    });

    test('does not emit after close while delete is in flight', () async {
      final cubit = buildCubit();
      await cubit.load();
      repository.pendingDelete = Completer<Result<void>>();

      final deleteFuture = cubit.delete(1);
      await cubit.close();
      repository.pendingDelete!.complete(
        const Failed(DatabaseFailure('late failure')),
      );

      await deleteFuture;
      expect(repository.deleteCallCount, 1);
    });
  });
}
