import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/features/analytics/presentation/cubit/analytics_cubit.dart';
import 'package:masroofy/features/analytics/presentation/cubit/analytics_state.dart';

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
      'a second load cancels the previous subscription and resubscribes',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(currencyCode: 'EGP', month: DateTime(2026, 8));
        repository.emit(
          Success([helpers.analyticsCubitEntity(id: 1, amountMinor: 1000)]),
        );
        await helpers.flushCubitEvents();
        await cubit.load(currencyCode: 'EGP', month: DateTime(2026, 8));
        expect(repository.watchCancelCount, 1);
        expect(repository.activeWatchCount, 1);
        repository.emit(
          Success([helpers.analyticsCubitEntity(id: 2, amountMinor: 2000)]),
        );
        await helpers.flushCubitEvents();
      },
      expect: () => [
        const AnalyticsLoading(),
        isA<AnalyticsLoaded>().having(
          (s) => s.summary.monthlyTotals.last.expenseMinor,
          'first expense',
          1000,
        ),
        const AnalyticsLoading(),
        isA<AnalyticsLoaded>().having(
          (s) => s.summary.monthlyTotals.last.expenseMinor,
          'second expense',
          2000,
        ),
      ],
      verify: (_) => expect(repository.watchCallCount, 2),
    );

    blocTest<AnalyticsCubit, AnalyticsState>(
      'selectMonth recomputes from last data without re-subscribing',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(currencyCode: 'EGP', month: DateTime(2026, 8));
        repository.emit(
          Success([helpers.analyticsCubitEntity(id: 1, amountMinor: 1000)]),
        );
        await helpers.flushCubitEvents();
        cubit.selectMonth(DateTime(2026, 9));
        expect(repository.activeWatchCount, 1);
      },
      expect: () => [
        const AnalyticsLoading(),
        isA<AnalyticsLoaded>()
            .having((s) => s.summary.selectedMonth, 'month', DateTime(2026, 8))
            .having(
              (s) => s.summary.monthlyTotals.last.expenseMinor,
              'August expense',
              1000,
            ),
        isA<AnalyticsLoaded>()
            .having((s) => s.summary.selectedMonth, 'month', DateTime(2026, 9))
            .having(
              (s) => s.summary.monthlyTotals.last.expenseMinor,
              'September expense',
              0,
            )
            .having((s) => s.summary.categoryTotals, 'categories', isEmpty),
      ],
      verify: (_) => expect(repository.watchCallCount, 1),
    );

    blocTest<AnalyticsCubit, AnalyticsState>(
      'setCurrency recomputes from last data without re-subscribing',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(currencyCode: 'EGP', month: DateTime(2026, 8));
        repository.emit(
          Success([
            helpers.analyticsCubitEntity(
              id: 1,
              amountMinor: 1000,
              currencyCode: 'EGP',
            ),
            helpers.analyticsCubitEntity(
              id: 2,
              amountMinor: 7000,
              currencyCode: 'USD',
              category: 'Bills',
            ),
          ]),
        );
        await helpers.flushCubitEvents();
        cubit.setCurrency('USD');
        expect(repository.activeWatchCount, 1);
      },
      expect: () => [
        const AnalyticsLoading(),
        isA<AnalyticsLoaded>()
            .having((s) => s.summary.currencyCode, 'currency', 'EGP')
            .having(
              (s) => s.summary.monthlyTotals.last.expenseMinor,
              'EGP expense',
              1000,
            ),
        isA<AnalyticsLoaded>()
            .having((s) => s.summary.currencyCode, 'currency', 'USD')
            .having(
              (s) => s.summary.monthlyTotals.last.expenseMinor,
              'USD expense',
              7000,
            )
            .having(
              (s) => s.summary.categoryTotals.map((c) => c.category),
              'categories',
              ['Bills'],
            ),
      ],
      verify: (_) => expect(repository.watchCallCount, 1),
    );

    blocTest<AnalyticsCubit, AnalyticsState>(
      'new stream data keeps the selected month',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(currencyCode: 'EGP', month: DateTime(2026, 8));
        repository.emit(
          Success([
            helpers.analyticsCubitEntity(
              id: 1,
              date: DateTime(2026, 8, 5),
              amountMinor: 1000,
            ),
          ]),
        );
        await helpers.flushCubitEvents();
        cubit.selectMonth(DateTime(2026, 9));
        repository.emit(
          Success([
            helpers.analyticsCubitEntity(
              id: 1,
              date: DateTime(2026, 8, 5),
              amountMinor: 1000,
            ),
            helpers.analyticsCubitEntity(
              id: 2,
              date: DateTime(2026, 9, 5),
              amountMinor: 2500,
              category: 'Transport',
            ),
          ]),
        );
        await helpers.flushCubitEvents();
      },
      expect: () => [
        const AnalyticsLoading(),
        isA<AnalyticsLoaded>().having(
          (s) => s.summary.selectedMonth,
          'initial month',
          DateTime(2026, 8),
        ),
        isA<AnalyticsLoaded>()
            .having(
              (s) => s.summary.selectedMonth,
              'selected month',
              DateTime(2026, 9),
            )
            .having(
              (s) => s.summary.monthlyTotals.last.expenseMinor,
              'empty September',
              0,
            ),
        isA<AnalyticsLoaded>()
            .having(
              (s) => s.summary.selectedMonth,
              'selected month',
              DateTime(2026, 9),
            )
            .having(
              (s) => s.summary.monthlyTotals.last.expenseMinor,
              'September expense',
              2500,
            )
            .having(
              (s) => s.summary.categoryTotals.map((c) => c.category),
              'categories',
              ['Transport'],
            ),
      ],
      verify: (_) => expect(repository.watchCallCount, 1),
    );
  });
}
