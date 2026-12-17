import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/usecases/delete_transaction_usecase.dart';
import 'package:masroofy/features/transactions/domain/usecases/filter_transactions_usecase.dart';
import 'package:masroofy/features/transactions/domain/usecases/watch_transactions_usecase.dart';
import 'package:masroofy/features/transactions/domain/value_objects/transactions_filter.dart';
import 'package:masroofy/features/transactions/presentation/cubit/transactions_cubit.dart';
import 'package:masroofy/features/transactions/presentation/cubit/transactions_state.dart';

import '../../../../helpers/fake_transaction_repository.dart';

Future<void> _flush() => Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  late FakeTransactionRepository repository;
  late WatchTransactionsUseCase watchTransactions;
  late DeleteTransactionUseCase deleteTransaction;
  late FilterTransactionsUseCase filterTransactions;

  setUp(() {
    repository = FakeTransactionRepository();
    addTearDown(repository.dispose);
    watchTransactions = WatchTransactionsUseCase(repository);
    deleteTransaction = DeleteTransactionUseCase(repository);
    filterTransactions = const FilterTransactionsUseCase();
  });

  TransactionsCubit buildCubit() => TransactionsCubit(
    watchTransactions,
    deleteTransaction,
    filterTransactions,
  );

  group('TransactionsCubit', () {
    blocTest<TransactionsCubit, TransactionsState>(
      'load emits [Loading, Loaded] when the stream emits data',
      build: () => buildCubit(),
      act: (cubit) async {
        await cubit.load();
        repository.emit(Success([_entity()]));
        await _flush();
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>()
            .having((s) => s.transactions, 'transactions', hasLength(1)),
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
        await _flush();
      },
      expect: () => [const TransactionsLoading(), const TransactionsEmpty()],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'load emits [Loading, Error] when the stream emits a failure',
      build: () => buildCubit(),
      act: (cubit) async {
        await cubit.load();
        repository.emit(const Failed(DatabaseFailure('db is down')));
        await _flush();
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
        repository.emit(Success([_entity()]));
        await _flush();
        expect(repository.activeWatchCount, 1);
        await cubit.load();
        expect(repository.watchCancelCount, 1);
        expect(repository.activeWatchCount, 1);
        repository.emit(Success([_entity(id: 2)]));
        await _flush();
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

    blocTest<TransactionsCubit, TransactionsState>(
      'delete success does not reload manually; stream drives the update',
      build: () => buildCubit(),
      act: (cubit) async {
        await cubit.load();
        repository.emit(Success([_entity(), _entity(id: 2)]));
        await _flush();
        await cubit.delete(1);
        repository.emit(Success([_entity(id: 2)]));
        await _flush();
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>().having(
          (s) => s.transactions.length,
          'length',
          2,
        ),
        isA<TransactionsLoaded>()
            .having((s) => s.transactions.length, 'length', 1)
            .having((s) => s.transactions.single.id, 'id', 2),
      ],
      verify: (_) {
        expect(repository.deleteCallCount, 1);
        expect(repository.deletedId, 1);
        expect(repository.watchCallCount, 1);
      },
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'delete success alone emits no state until the stream updates',
      build: () => buildCubit(),
      act: (cubit) async {
        await cubit.load();
        repository.emit(Success([_entity(), _entity(id: 2)]));
        await _flush();
        await cubit.delete(1);
        await _flush();
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>(),
      ],
      verify: (_) {
        expect(repository.deleteCallCount, 1);
        expect(repository.watchCallCount, 1);
      },
    );

    late List<TransactionEntity> loadedTransactions;

    blocTest<TransactionsCubit, TransactionsState>(
      'delete failure emits ActionFailed preserving the same list',
      build: () => buildCubit(),
      act: (cubit) async {
        await cubit.load();
        repository.emit(Success([_entity(), _entity(id: 2)]));
        await _flush();
        loadedTransactions = (cubit.state as TransactionsLoaded).transactions;
        repository.deleteResult = const Failed(
          DatabaseFailure('delete failed'),
        );
        await cubit.delete(1);
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>(),
        isA<TransactionsActionFailed>()
            .having(
              (s) => s.transactions,
              'transactions',
              same(loadedTransactions),
            )
            .having(
              (s) => s.failure,
              'failure',
              isA<DatabaseFailure>(),
            ),
      ],
      verify: (_) {
        expect(repository.deleteCallCount, 1);
        expect(repository.watchCallCount, 1);
      },
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'delete failure twice emits ActionFailed twice for distinct failures',
      build: () => buildCubit(),
      act: (cubit) async {
        await cubit.load();
        repository.emit(Success([_entity(), _entity(id: 2)]));
        await _flush();
        repository.deleteResult = const Failed(
          DatabaseFailure('delete failed'),
        );
        await cubit.delete(1);
        // A new Failure per call, as TransactionRepositoryImpl produces.
        repository.deleteResult = Failed(
          DatabaseFailure('delete failed', stackTrace: StackTrace.current),
        );
        await cubit.delete(2);
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>(),
        isA<TransactionsActionFailed>().having(
          (s) => s.transactions,
          'transactions',
          hasLength(2),
        ),
        isA<TransactionsActionFailed>().having(
          (s) => s.transactions,
          'transactions',
          hasLength(2),
        ),
      ],
      verify: (_) {
        expect(repository.deleteCallCount, 2);
        expect(repository.watchCallCount, 1);
      },
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'stream event after ActionFailed emits the updated loaded list',
      build: () => buildCubit(),
      act: (cubit) async {
        await cubit.load();
        repository.emit(Success([_entity(), _entity(id: 2)]));
        await _flush();
        repository.deleteResult = const Failed(
          DatabaseFailure('delete failed'),
        );
        await cubit.delete(1);
        repository.emit(Success([_entity(id: 2)]));
        await _flush();
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>(),
        isA<TransactionsActionFailed>(),
        isA<TransactionsLoaded>().having(
          (s) => s.transactions.single.id,
          'id',
          2,
        ),
      ],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'delete failure from a non-loaded state emits TransactionsError, '
      'never an empty ActionFailed loaded list',
      build: () {
        repository.deleteResult = const Failed(
          DatabaseFailure('delete failed'),
        );
        return buildCubit();
      },
      act: (cubit) => cubit.delete(1),
      expect: () => [
        isA<TransactionsError>()
            .having((s) => s.failure, 'failure', isA<DatabaseFailure>())
            .having((s) => s, 'type', isNot(isA<TransactionsActionFailed>())),
      ],
      verify: (_) {
        expect(repository.watchCallCount, 0);
      },
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'delete failure from Empty emits TransactionsError',
      build: () => buildCubit(),
      act: (cubit) async {
        await cubit.load();
        repository.emit(const Success(<TransactionEntity>[]));
        await _flush();
        repository.deleteResult = const Failed(
          DatabaseFailure('delete failed'),
        );
        await cubit.delete(1);
      },
      expect: () => [
        const TransactionsLoading(),
        const TransactionsEmpty(),
        isA<TransactionsError>(),
      ],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'setFilter by type narrows the loaded list',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        repository.emit(
          Success([
            _entity(id: 1, category: 'Food'),
            _entity(
              id: 2,
              category: 'Salary',
              type: TransactionType.income,
            ),
          ]),
        );
        await _flush();
        cubit.setFilter(
          const TransactionsFilter(type: TransactionType.income),
        );
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>().having(
          (s) => s.transactions.map((t) => t.id),
          'ids',
          [1, 2],
        ),
        isA<TransactionsLoaded>().having(
          (s) => s.transactions.map((t) => t.id),
          'ids',
          [2],
        ),
      ],
      verify: (_) {
        expect(repository.watchCallCount, 1);
      },
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'setFilter matches query in description and category ignoring case',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        repository.emit(
          Success([
            _entity(id: 1, description: 'Lunch with team', category: 'Food'),
            _entity(id: 2, description: 'Taxi ride', category: 'Transport'),
          ]),
        );
        await _flush();
        cubit.setFilter(const TransactionsFilter(query: '  LUNCH '));
        cubit.setFilter(const TransactionsFilter(query: 'TRANSPORT'));
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>().having((s) => s.transactions.length, 'len', 2),
        isA<TransactionsLoaded>().having(
          (s) => s.transactions.map((t) => t.id),
          'ids',
          [1],
        ),
        isA<TransactionsLoaded>().having(
          (s) => s.transactions.map((t) => t.id),
          'ids',
          [2],
        ),
      ],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'emits FilteredEmpty when nothing matches and clearFilter restores all',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        repository.emit(Success([_entity(id: 1), _entity(id: 2)]));
        await _flush();
        cubit.setFilter(const TransactionsFilter(query: 'no such thing'));
        cubit.clearFilter();
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>().having((s) => s.transactions.length, 'len', 2),
        const TransactionsFilteredEmpty(
          TransactionsFilter(query: 'no such thing'),
        ),
        isA<TransactionsLoaded>().having((s) => s.transactions.length, 'len', 2),
      ],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'empty stream stays TransactionsEmpty even with an active filter',
      build: () => buildCubit()..setFilter(
        const TransactionsFilter(type: TransactionType.income),
      ),
      act: (cubit) async {
        await cubit.load();
        repository.emit(const Success(<TransactionEntity>[]));
        await _flush();
      },
      expect: () => [const TransactionsLoading(), const TransactionsEmpty()],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'setFilter before data arrives applies to the next stream event',
      build: buildCubit,
      act: (cubit) async {
        cubit.setFilter(const TransactionsFilter(type: TransactionType.income));
        await cubit.load();
        repository.emit(
          Success([
            _entity(id: 1),
            _entity(id: 2, type: TransactionType.income),
          ]),
        );
        await _flush();
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>().having(
          (s) => s.transactions.map((t) => t.id),
          'ids',
          [2],
        ),
      ],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'subsequent stream events honour the active filter',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        repository.emit(
          Success([
            _entity(id: 1),
            _entity(id: 2, type: TransactionType.income),
          ]),
        );
        await _flush();
        cubit.setFilter(const TransactionsFilter(type: TransactionType.income));
        repository.emit(Success([_entity(id: 1)]));
        await _flush();
        repository.emit(const Success(<TransactionEntity>[]));
        await _flush();
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>().having((s) => s.transactions.length, 'len', 2),
        isA<TransactionsLoaded>().having(
          (s) => s.transactions.map((t) => t.id),
          'ids',
          [2],
        ),
        const TransactionsFilteredEmpty(
          TransactionsFilter(type: TransactionType.income),
        ),
        const TransactionsEmpty(),
      ],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'setFilter emits nothing before any stream data arrives',
      build: buildCubit,
      act: (cubit) => cubit.setFilter(
        const TransactionsFilter(type: TransactionType.income),
      ),
      expect: () => const <TransactionsState>[],
    );

    test('filter getter reflects the applied filter', () {
      final cubit = buildCubit();
      addTearDown(cubit.close);
      expect(cubit.filter, TransactionsFilter.none);

      const filter = TransactionsFilter(
        type: TransactionType.income,
        query: 'pay',
      );
      cubit.setFilter(filter);
      expect(cubit.filter, filter);

      cubit.clearFilter();
      expect(cubit.filter, TransactionsFilter.none);
    });

    blocTest<TransactionsCubit, TransactionsState>(
      'delete failure from FilteredEmpty emits TransactionsError',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        repository.emit(Success([_entity(id: 1)]));
        await _flush();
        cubit.setFilter(const TransactionsFilter(query: 'missing'));
        repository.deleteResult = const Failed(
          DatabaseFailure('delete failed'),
        );
        await cubit.delete(1);
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>(),
        const TransactionsFilteredEmpty(TransactionsFilter(query: 'missing')),
        isA<TransactionsError>(),
      ],
    );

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

TransactionEntity _entity({
  int id = 1,
  int amountMinor = 5000,
  String? description,
  String category = 'Food',
  TransactionType type = TransactionType.expense,
}) {
  return TransactionEntity(
    id: id,
    amountMinor: amountMinor,
    currencyCode: 'EGP',
    description: description,
    category: category,
    type: type,
    date: DateTime(2026, 8, 25),
  );
}
