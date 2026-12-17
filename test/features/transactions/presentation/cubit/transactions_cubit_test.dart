import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/usecases/delete_transaction_usecase.dart';
import 'package:masroofy/features/transactions/domain/usecases/get_transactions_usecase.dart';
import 'package:masroofy/features/transactions/presentation/cubit/transactions_cubit.dart';
import 'package:masroofy/features/transactions/presentation/cubit/transactions_state.dart';

import '../../../../helpers/fake_transaction_repository.dart';

void main() {
  late FakeTransactionRepository repository;
  late GetTransactionsUseCase getTransactions;
  late DeleteTransactionUseCase deleteTransaction;

  setUp(() {
    repository = FakeTransactionRepository();
    getTransactions = GetTransactionsUseCase(repository);
    deleteTransaction = DeleteTransactionUseCase(repository);
  });

  TransactionsCubit buildCubit() =>
      TransactionsCubit(getTransactions, deleteTransaction);

  group('TransactionsCubit', () {
    blocTest<TransactionsCubit, TransactionsState>(
      'load emits [Loading, Loaded] when repository returns data',
      build: () {
        repository.getAllResult = Success([_entity()]);
        return buildCubit();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsLoaded>()
            .having((s) => s.transactions, 'transactions', hasLength(1)),
      ],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'load emits [Loading, Empty] when repository returns []',
      build: () => buildCubit(),
      act: (cubit) => cubit.load(),
      expect: () => [
        const TransactionsLoading(),
        const TransactionsEmpty(),
      ],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'load emits [Loading, Error] when repository fails',
      build: () {
        repository.getAllResult =
            const Failed(DatabaseFailure('db is down'));
        return buildCubit();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        const TransactionsLoading(),
        isA<TransactionsError>()
            .having((s) => s.failure, 'failure', isA<DatabaseFailure>()),
      ],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'delete reloads on success without Loading',
      build: () => buildCubit(),
      act: (cubit) => cubit.delete(1),
      expect: () => [
        const TransactionsEmpty(),
      ],
      verify: (_) {
        expect(repository.deleteCallCount, 1);
        expect(repository.deletedId, 1);
        expect(repository.getAllCallCount, 1);
      },
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'delete success reloads a non-empty list without Loading',
      build: () {
        repository.getAllResult = Success([_entity(), _entity(id: 2)]);
        return buildCubit();
      },
      act: (cubit) async {
        await cubit.load();
        repository.getAllResult = Success([_entity(id: 2)]);
        await cubit.delete(1);
      },
      skip: 2,
      expect: () => [
        isA<TransactionsLoaded>()
            .having((s) => s.transactions, 'transactions', hasLength(1)),
      ],
    );

    late List<TransactionEntity> loadedTransactions;

    blocTest<TransactionsCubit, TransactionsState>(
      'delete emits ActionFailed preserving the same list on failure',
      build: () {
        repository.getAllResult = Success([_entity(), _entity(id: 2)]);
        return buildCubit();
      },
      act: (cubit) async {
        await cubit.load();
        loadedTransactions = (cubit.state as TransactionsLoaded).transactions;
        repository.deleteResult =
            const Failed(DatabaseFailure('delete failed'));
        await cubit.delete(1);
      },
      skip: 2,
      expect: () => [
        isA<TransactionsActionFailed>()
            .having((s) => s.transactions, 'transactions',
                same(loadedTransactions))
            .having((s) => s.failure, 'failure', isA<DatabaseFailure>()),
      ],
      verify: (_) {
        expect(repository.deleteCallCount, 1);
        expect(repository.getAllCallCount, 1);
      },
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'delete failure twice emits ActionFailed twice for distinct failures',
      build: () {
        repository.getAllResult = Success([_entity(), _entity(id: 2)]);
        return buildCubit();
      },
      act: (cubit) async {
        await cubit.load();
        repository.deleteResult =
            const Failed(DatabaseFailure('delete failed'));
        await cubit.delete(1);
        // A new Failure per call, as TransactionRepositoryImpl produces.
        repository.deleteResult = Failed(
          DatabaseFailure('delete failed', stackTrace: StackTrace.current),
        );
        await cubit.delete(2);
      },
      skip: 2,
      expect: () => [
        isA<TransactionsActionFailed>()
            .having((s) => s.transactions, 'transactions', hasLength(2)),
        isA<TransactionsActionFailed>()
            .having((s) => s.transactions, 'transactions', hasLength(2)),
      ],
      verify: (_) {
        expect(repository.deleteCallCount, 2);
        expect(repository.getAllCallCount, 1);
      },
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'delete from non-loaded state emits ActionFailed with empty list',
      build: () {
        repository.deleteResult =
            const Failed(DatabaseFailure('delete failed'));
        return buildCubit();
      },
      act: (cubit) => cubit.delete(1),
      expect: () => [
        isA<TransactionsActionFailed>()
            .having((s) => s.transactions, 'transactions', isEmpty)
            .having((s) => s.failure, 'failure', isA<DatabaseFailure>()),
      ],
      verify: (_) {
        expect(repository.getAllCallCount, 0);
      },
    );
  });
}

TransactionEntity _entity({int id = 1, int amountMinor = 5000}) {
  return TransactionEntity(
    id: id,
    amountMinor: amountMinor,
    currencyCode: 'EGP',
    category: 'Food',
    type: TransactionType.expense,
    date: DateTime(2026, 8, 25),
  );
}
