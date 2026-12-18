import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:masroofy/features/dashboard/presentation/cubit/dashboard_state.dart';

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
      'setCurrencyCode recomputes loaded totals without re-subscribing',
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
            helpers.dashboardCubitEntity(
              id: 2,
              amountMinor: 10000,
              currencyCode: 'USD',
              type: TransactionType.expense,
            ),
          ]),
        );
        await helpers.flushCubitEvents();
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
            helpers.dashboardCubitEntity(
              id: 1,
              amountMinor: 1000,
              currencyCode: 'EGP',
            ),
            helpers.dashboardCubitEntity(
              id: 2,
              amountMinor: 2500,
              currencyCode: 'KWD',
            ),
          ]),
        );
        await helpers.flushCubitEvents();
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
            helpers.dashboardCubitEntity(
              id: 1,
              amountMinor: 1000,
              currencyCode: 'EGP',
            ),
          ]),
        );
        await helpers.flushCubitEvents();
        cubit.setCurrencyCode('USD');
        repository.emit(
          Success([
            helpers.dashboardCubitEntity(
              id: 1,
              amountMinor: 1000,
              currencyCode: 'EGP',
            ),
            helpers.dashboardCubitEntity(
              id: 2,
              amountMinor: 7000,
              currencyCode: 'USD',
            ),
          ]),
        );
        await helpers.flushCubitEvents();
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
  });
}
