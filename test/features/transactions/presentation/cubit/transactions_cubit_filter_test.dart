import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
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
      'setFilter by type narrows the loaded list',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        repository.emit(
          Success([
            helpers.cubitTestEntity(id: 1, category: 'Food'),
            helpers.cubitTestEntity(
              id: 2,
              category: 'Salary',
              type: TransactionType.income,
            ),
          ]),
        );
        await helpers.flushCubitEvents();
        cubit.setFilter(const TransactionsFilter(type: TransactionType.income));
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
            helpers.cubitTestEntity(
              id: 1,
              description: 'Lunch with team',
              category: 'Food',
            ),
            helpers.cubitTestEntity(
              id: 2,
              description: 'Taxi ride',
              category: 'Transport',
            ),
          ]),
        );
        await helpers.flushCubitEvents();
        cubit.setFilter(const TransactionsFilter(query: '  LUNCH '));
        cubit.setFilter(const TransactionsFilter(query: 'TRANSPORT'));
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>().having(
          (s) => s.transactions.length,
          'len',
          2,
        ),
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
        repository.emit(
          Success([
            helpers.cubitTestEntity(id: 1),
            helpers.cubitTestEntity(id: 2),
          ]),
        );
        await helpers.flushCubitEvents();
        cubit.setFilter(const TransactionsFilter(query: 'no such thing'));
        cubit.clearFilter();
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>().having(
          (s) => s.transactions.length,
          'len',
          2,
        ),
        const TransactionsFilteredEmpty(
          TransactionsFilter(query: 'no such thing'),
        ),
        isA<TransactionsLoaded>().having(
          (s) => s.transactions.length,
          'len',
          2,
        ),
      ],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'empty stream stays TransactionsEmpty even with an active filter',
      build: () =>
          buildCubit()
            ..setFilter(const TransactionsFilter(type: TransactionType.income)),
      act: (cubit) async {
        await cubit.load();
        repository.emit(const Success(<TransactionEntity>[]));
        await helpers.flushCubitEvents();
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
            helpers.cubitTestEntity(id: 1),
            helpers.cubitTestEntity(id: 2, type: TransactionType.income),
          ]),
        );
        await helpers.flushCubitEvents();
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
            helpers.cubitTestEntity(id: 1),
            helpers.cubitTestEntity(id: 2, type: TransactionType.income),
          ]),
        );
        await helpers.flushCubitEvents();
        cubit.setFilter(const TransactionsFilter(type: TransactionType.income));
        repository.emit(Success([helpers.cubitTestEntity(id: 1)]));
        await helpers.flushCubitEvents();
        repository.emit(const Success(<TransactionEntity>[]));
        await helpers.flushCubitEvents();
      },
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>().having(
          (s) => s.transactions.length,
          'len',
          2,
        ),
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
  });
}
