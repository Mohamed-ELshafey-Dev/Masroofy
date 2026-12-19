import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/value_objects/transactions_filter.dart';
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
      'delete success does not reload manually; stream drives the update',
      build: () => buildCubit(),
      act: (cubit) async {
        await cubit.load();
        repository.emit(
          Success([helpers.cubitTestEntity(), helpers.cubitTestEntity(id: 2)]),
        );
        await helpers.flushCubitEvents();
        await cubit.delete(1);
        repository.emit(Success([helpers.cubitTestEntity(id: 2)]));
        await helpers.flushCubitEvents();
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
        repository.emit(
          Success([helpers.cubitTestEntity(), helpers.cubitTestEntity(id: 2)]),
        );
        await helpers.flushCubitEvents();
        await cubit.delete(1);
        await helpers.flushCubitEvents();
      },
      expect: () => [const TransactionsLoading(), isA<TransactionsLoaded>()],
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
        repository.emit(
          Success([helpers.cubitTestEntity(), helpers.cubitTestEntity(id: 2)]),
        );
        await helpers.flushCubitEvents();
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
            .having((s) => s.failure, 'failure', isA<DatabaseFailure>()),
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
        repository.emit(
          Success([helpers.cubitTestEntity(), helpers.cubitTestEntity(id: 2)]),
        );
        await helpers.flushCubitEvents();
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
        repository.emit(
          Success([helpers.cubitTestEntity(), helpers.cubitTestEntity(id: 2)]),
        );
        await helpers.flushCubitEvents();
        repository.deleteResult = const Failed(
          DatabaseFailure('delete failed'),
        );
        await cubit.delete(1);
        repository.emit(Success([helpers.cubitTestEntity(id: 2)]));
        await helpers.flushCubitEvents();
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
        await helpers.flushCubitEvents();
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
      'delete failure from FilteredEmpty emits '
      'TransactionsFilteredActionFailed preserving the filter',
      build: () => buildCubit(),
      act: (cubit) async {
        await cubit.load();
        repository.emit(Success([helpers.cubitTestEntity(id: 1)]));
        await helpers.flushCubitEvents();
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
        isA<TransactionsFilteredActionFailed>()
            .having(
              (s) => s.filter,
              'filter',
              const TransactionsFilter(query: 'missing'),
            )
            .having((s) => s.failure, 'failure', isA<DatabaseFailure>()),
      ],
    );
  });
}
