import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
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
      'select another month, fail, retry, then data keeps the selected month',
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(currencyCode: 'EGP', month: DateTime(2026, 8));
        cubit.selectMonth(DateTime(2026, 9));
        expect(cubit.selectedMonth, DateTime(2026, 9));
        repository.emit(const Failed(DatabaseFailure('db down')));
        await helpers.flushCubitEvents();
        await cubit.retry();
        expect(repository.watchCallCount, 2);
        expect(repository.watchCancelCount, 1);
        expect(repository.activeWatchCount, 1);
        repository.emit(
          Success([
            helpers.analyticsCubitEntity(
              id: 1,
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
        isA<AnalyticsError>().having(
          (s) => s.failure,
          'failure',
          isA<DatabaseFailure>(),
        ),
        const AnalyticsLoading(),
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
      verify: (_) => expect(repository.watchCallCount, 2),
    );

    blocTest<AnalyticsCubit, AnalyticsState>(
      'retry is a no-op before load',
      build: buildCubit,
      act: (cubit) async {
        await cubit.retry();
        expect(cubit.selectedMonth, isNull);
      },
      expect: () => const <AnalyticsState>[],
      verify: (_) {
        expect(repository.watchCallCount, 0);
        expect(repository.activeWatchCount, 0);
      },
    );
  });
}
