import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/analytics/presentation/cubit/analytics_cubit.dart';
import 'package:masroofy/features/analytics/presentation/cubit/analytics_state.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';

import '../../../../helpers/analytics_cubit_test_helpers.dart' as helpers;
import '../../../../helpers/fake_transaction_repository.dart';

void main() {
  late helpers.AnalyticsCubitHarness harness;
  late FakeTransactionRepository repository;

  setUp(() {
    harness = helpers.AnalyticsCubitHarness()..setUp();
    repository = harness.repository;
  });

  AnalyticsCubit buildCubit() => harness.buildCubit();

  group('AnalyticsCubit', () {
    blocTest<AnalyticsCubit, AnalyticsState>(
      'load emits [Loading, Loaded] for the active currency and month',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(currencyCode: 'EGP', month: DateTime(2026, 8));
        repository.emit(
          Success([
            helpers.analyticsCubitEntity(
              id: 1,
              date: DateTime(2026, 8, 5),
              amountMinor: 5000,
              type: TransactionType.income,
            ),
            helpers.analyticsCubitEntity(
              id: 2,
              date: DateTime(2026, 8, 6),
              amountMinor: 2000,
              category: 'Food',
            ),
            helpers.analyticsCubitEntity(
              id: 3,
              date: DateTime(2026, 8, 7),
              amountMinor: 9000,
              currencyCode: 'USD',
            ),
          ]),
        );
        await helpers.flushCubitEvents();
      },
      expect: () => [
        const AnalyticsLoading(),
        isA<AnalyticsLoaded>()
            .having((s) => s.summary.currencyCode, 'currency', 'EGP')
            .having((s) => s.summary.selectedMonth, 'month', DateTime(2026, 8))
            .having(
              (s) => s.summary.monthlyTotals.last.incomeMinor,
              'income',
              5000,
            )
            .having(
              (s) => s.summary.monthlyTotals.last.expenseMinor,
              'expense',
              2000,
            )
            .having(
              (s) => s.summary.categoryTotals.map((c) => c.category),
              'categories',
              ['Food'],
            )
            .having(
              (s) => s.summary.categoryTotals.single.amountMinor,
              'category amount',
              2000,
            ),
      ],
    );

    blocTest<AnalyticsCubit, AnalyticsState>(
      'load emits [Loading, Empty] when the stream emits []',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(currencyCode: 'EGP', month: DateTime(2026, 8));
        repository.emit(const Success(<TransactionEntity>[]));
        await helpers.flushCubitEvents();
      },
      expect: () => [const AnalyticsLoading(), const AnalyticsEmpty()],
    );

    blocTest<AnalyticsCubit, AnalyticsState>(
      'load emits Loaded with zeros for an empty selected month',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(currencyCode: 'EGP', month: DateTime(2026, 8));
        repository.emit(
          Success([
            helpers.analyticsCubitEntity(
              id: 1,
              date: DateTime(2026, 7, 15),
              amountMinor: 1000,
            ),
          ]),
        );
        await helpers.flushCubitEvents();
      },
      expect: () => [
        const AnalyticsLoading(),
        isA<AnalyticsLoaded>()
            .having(
              (s) => s.summary.monthlyTotals[2].expenseMinor,
              'July',
              1000,
            )
            .having(
              (s) => s.summary.monthlyTotals.last.expenseMinor,
              'August',
              0,
            )
            .having(
              (s) => s.summary.monthlyTotals.last.incomeMinor,
              'August income',
              0,
            )
            .having((s) => s.summary.categoryTotals, 'categories', isEmpty),
      ],
    );

    blocTest<AnalyticsCubit, AnalyticsState>(
      'load emits [Loading, Error] with the failure',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(currencyCode: 'EGP', month: DateTime(2026, 8));
        repository.emit(const Failed(DatabaseFailure('db down')));
        await helpers.flushCubitEvents();
      },
      expect: () => [
        const AnalyticsLoading(),
        isA<AnalyticsError>().having(
          (s) => s.failure,
          'failure',
          isA<DatabaseFailure>(),
        ),
      ],
    );

    test('close cancels the watch subscription', () async {
      final cubit = buildCubit();
      await cubit.load(currencyCode: 'EGP', month: DateTime(2026, 8));
      expect(repository.activeWatchCount, 1);

      await cubit.close();

      expect(repository.activeWatchCount, 0);
      expect(repository.watchCancelCount, 1);
    });
  });
}
