import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:masroofy/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';

import '../../../../helpers/dashboard_cubit_test_helpers.dart' as helpers;
import '../../../../helpers/fake_transaction_repository.dart';

void main() {
  late helpers.DashboardCubitHarness harness;
  late FakeTransactionRepository repository;

  setUp(() {
    harness = helpers.DashboardCubitHarness()..setUp();
    repository = harness.repository;
  });

  DashboardCubit buildCubit() => harness.buildCubit();

  group('DashboardCubit', () {
    blocTest<DashboardCubit, DashboardState>(
      'load emits [Loading, Empty] when the stream emits []',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        repository.emit(const Success(<TransactionEntity>[]));
        await helpers.flushCubitEvents();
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
            helpers.dashboardCubitEntity(
              id: 1,
              amountMinor: 500000,
              type: TransactionType.income,
            ),
            helpers.dashboardCubitEntity(id: 2, amountMinor: 123450),
            helpers.dashboardCubitEntity(
              id: 3,
              amountMinor: 10000,
              currencyCode: 'USD',
            ),
          ]),
        );
        await helpers.flushCubitEvents();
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
        await helpers.flushCubitEvents();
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
      'load cancels the previous subscription and resubscribes',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        repository.emit(Success([helpers.dashboardCubitEntity(id: 1)]));
        await helpers.flushCubitEvents();
        await cubit.load();
        expect(repository.watchCancelCount, 1);
        expect(repository.activeWatchCount, 1);
        repository.emit(Success([helpers.dashboardCubitEntity(id: 2)]));
        await helpers.flushCubitEvents();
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

      repository.emit(Success([helpers.dashboardCubitEntity(id: 1)]));
      await helpers.flushCubitEvents();

      expect(cubit.isClosed, isTrue);
    });
  });
}
