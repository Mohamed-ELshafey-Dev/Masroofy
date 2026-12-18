import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/dashboard/domain/usecases/get_dashboard_summary_usecase.dart';
import 'package:masroofy/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:masroofy/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/usecases/watch_transactions_usecase.dart';

import '../../../../helpers/fake_transaction_repository.dart';

Future<void> _flush() => Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  late FakeTransactionRepository repository;
  late WatchTransactionsUseCase watchTransactions;

  setUp(() {
    repository = FakeTransactionRepository();
    addTearDown(repository.dispose);
    watchTransactions = WatchTransactionsUseCase(repository);
  });

  DashboardCubit buildCubit() =>
      DashboardCubit(watchTransactions, const GetDashboardSummaryUseCase());

  group('DashboardCubit', () {
    blocTest<DashboardCubit, DashboardState>(
      'load emits [Loading, Empty] when the stream emits []',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        repository.emit(const Success(<TransactionEntity>[]));
        await _flush();
      },
      expect: () => [const DashboardLoading(), const DashboardEmpty()],
    );

    blocTest<DashboardCubit, DashboardState>(
      'load emits [Loading, Loaded] with active-currency totals and recent',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(currencyCode: 'EGP');
        repository.emit(
          Success([
            _entity(
              id: 1,
              amountMinor: 500000,
              type: TransactionType.income,
            ),
            _entity(id: 2, amountMinor: 123450),
            _entity(id: 3, amountMinor: 10000, currencyCode: 'USD'),
          ]),
        );
        await _flush();
      },
      expect: () => [
        const DashboardLoading(),
        isA<DashboardLoaded>()
            .having((s) => s.summary.currencyCode, 'currency', 'EGP')
            .having((s) => s.summary.totalIncomeMinor, 'income', 500000)
            .having((s) => s.summary.totalExpenseMinor, 'expense', 123450)
            .having((s) => s.summary.balanceMinor, 'balance', 376550)
            .having(
              (s) => s.summary.recentTransactions.map((t) => t.id),
              'recent ids',
              [1, 2, 3],
            ),
      ],
    );

    blocTest<DashboardCubit, DashboardState>(
      'load emits [Loading, Error] with the failure',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        repository.emit(const Failed(DatabaseFailure('db down')));
        await _flush();
      },
      expect: () => [
        const DashboardLoading(),
        isA<DashboardError>().having(
          (s) => s.failure,
          'failure',
          isA<DatabaseFailure>(),
        ),
      ],
    );

    blocTest<DashboardCubit, DashboardState>(
      'setCurrencyCode recomputes loaded totals without re-subscribing',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(currencyCode: 'EGP');
        repository.emit(
          Success([
            _entity(
              id: 1,
              amountMinor: 500000,
              type: TransactionType.income,
            ),
            _entity(
              id: 2,
              amountMinor: 10000,
              currencyCode: 'USD',
              type: TransactionType.expense,
            ),
          ]),
        );
        await _flush();
        cubit.setCurrencyCode('USD');
      },
      expect: () => [
        const DashboardLoading(),
        isA<DashboardLoaded>().having(
          (s) => s.summary.totalIncomeMinor,
          'EGP income',
          500000,
        ),
        isA<DashboardLoaded>()
            .having((s) => s.summary.currencyCode, 'currency', 'USD')
            .having((s) => s.summary.totalIncomeMinor, 'USD income', 0)
            .having((s) => s.summary.totalExpenseMinor, 'USD expense', 10000)
            .having(
              (s) => s.summary.recentTransactions.length,
              'recent length',
              2,
            ),
      ],
      verify: (_) {
        expect(repository.watchCallCount, 1);
      },
    );

    blocTest<DashboardCubit, DashboardState>(
      'currency chosen before data arrives applies to the next stream event',
      build: buildCubit,
      act: (cubit) async {
        cubit.setCurrencyCode('KWD');
        await cubit.load();
        repository.emit(
          Success([
            _entity(id: 1, amountMinor: 1000, currencyCode: 'EGP'),
            _entity(id: 2, amountMinor: 2500, currencyCode: 'KWD'),
          ]),
        );
        await _flush();
      },
      expect: () => [
        const DashboardLoading(),
        isA<DashboardLoaded>()
            .having((s) => s.summary.currencyCode, 'currency', 'KWD')
            .having((s) => s.summary.totalExpenseMinor, 'expense', 2500)
            .having((s) => s.summary.recentTransactions.length, 'recent', 2),
      ],
    );

    blocTest<DashboardCubit, DashboardState>(
      'subsequent stream events honour the active currency',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(currencyCode: 'EGP');
        repository.emit(
          Success([
            _entity(id: 1, amountMinor: 1000, currencyCode: 'EGP'),
          ]),
        );
        await _flush();
        cubit.setCurrencyCode('USD');
        repository.emit(
          Success([
            _entity(id: 1, amountMinor: 1000, currencyCode: 'EGP'),
            _entity(id: 2, amountMinor: 7000, currencyCode: 'USD'),
          ]),
        );
        await _flush();
      },
      expect: () => [
        const DashboardLoading(),
        isA<DashboardLoaded>().having(
          (s) => s.summary.totalExpenseMinor,
          'EGP expense',
          1000,
        ),
        isA<DashboardLoaded>()
            .having((s) => s.summary.currencyCode, 'currency', 'USD')
            .having((s) => s.summary.totalExpenseMinor, 'USD expense', 0),
        isA<DashboardLoaded>()
            .having((s) => s.summary.currencyCode, 'currency', 'USD')
            .having((s) => s.summary.totalExpenseMinor, 'USD expense', 7000),
      ],
    );

    blocTest<DashboardCubit, DashboardState>(
      'load cancels the previous subscription and resubscribes',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        repository.emit(Success([_entity(id: 1)]));
        await _flush();
        await cubit.load();
        expect(repository.watchCancelCount, 1);
        expect(repository.activeWatchCount, 1);
        repository.emit(Success([_entity(id: 2)]));
        await _flush();
      },
      expect: () => [
        const DashboardLoading(),
        isA<DashboardLoaded>().having(
          (s) => s.summary.recentTransactions.single.id,
          'id',
          1,
        ),
        const DashboardLoading(),
        isA<DashboardLoaded>().having(
          (s) => s.summary.recentTransactions.single.id,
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

    test('ignores stream events after close', () async {
      final cubit = buildCubit();
      await cubit.load();
      await cubit.close();

      repository.emit(Success([_entity(id: 1)]));
      await _flush();

      expect(cubit.isClosed, isTrue);
    });
  });
}

TransactionEntity _entity({
  required int id,
  int amountMinor = 1000,
  String currencyCode = 'EGP',
  TransactionType type = TransactionType.expense,
}) {
  return TransactionEntity(
    id: id,
    amountMinor: amountMinor,
    currencyCode: currencyCode,
    category: '🍔 Food & Drinks',
    type: type,
    date: DateTime(2026, 8, 25),
  );
}
