import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/analytics/presentation/widgets/analytics_month_selector.dart';

import '../../../../helpers/analytics_screen_test_helpers.dart' as helpers;
import '../../../../helpers/fake_transaction_repository.dart';

void main() {
  late helpers.AnalyticsScreenHarness harness;
  late FakeTransactionRepository repository;

  setUp(() {
    harness = helpers.AnalyticsScreenHarness()..setUp();
    repository = harness.repository;
  });

  tearDown(() => harness.tearDown());

  testWidgets('current-period caption shows only for current month', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    repository.emit(
      Success([
        helpers.analyticsScreenEntity(
          id: 1,
          date: DateTime(2026, 8, 5),
          amountMinor: 100000,
          type: TransactionType.income,
        ),
      ]),
    );
    await tester.pumpAndSettle();

    final selector = find.byType(AnalyticsMonthSelector);
    final caption = find.byKey(
      const ValueKey('analytics-current-period-caption'),
    );
    final previous = find.byKey(const ValueKey('analytics-previous-month'));
    final next = find.byKey(const ValueKey('analytics-next-month'));
    final height = tester.getSize(selector).height;

    expect(find.text('August 2026'), findsOneWidget);
    expect(find.text('Current financial period'), findsOneWidget);
    expect(tester.widget<Visibility>(caption).visible, isTrue);

    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(find.text('July 2026'), findsOneWidget);
    expect(tester.widget<Visibility>(caption).visible, isFalse);
    expect(find.text('Current financial period').hitTestable(), findsNothing);
    expect(tester.getSize(selector).height, height);

    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('August 2026'), findsOneWidget);
    expect(tester.widget<Visibility>(caption).visible, isTrue);
    expect(tester.getSize(selector).height, height);
  });

  testWidgets('month navigation recomputes without re-subscribing', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    repository.emit(
      Success([
        helpers.analyticsScreenEntity(
          id: 1,
          date: DateTime(2026, 7, 5),
          amountMinor: 200000,
          type: TransactionType.income,
        ),
        helpers.analyticsScreenEntity(
          id: 2,
          date: DateTime(2026, 7, 6),
          amountMinor: 40000,
        ),
        helpers.analyticsScreenEntity(
          id: 3,
          date: DateTime(2026, 8, 5),
          amountMinor: 500000,
          type: TransactionType.income,
        ),
        helpers.analyticsScreenEntity(
          id: 4,
          date: DateTime(2026, 8, 6),
          amountMinor: 100000,
        ),
      ]),
    );
    await tester.pumpAndSettle();

    final previous = find.byKey(const ValueKey('analytics-previous-month'));
    final next = find.byKey(const ValueKey('analytics-next-month'));
    expect(tester.getSize(previous).width, greaterThanOrEqualTo(44));
    expect(tester.getSize(previous).height, greaterThanOrEqualTo(44));
    expect(tester.getSize(next).width, greaterThanOrEqualTo(44));
    expect(tester.getSize(next).height, greaterThanOrEqualTo(44));
    expect(find.text('August 2026'), findsOneWidget);
    expect(tester.widget<IconButton>(next).onPressed, isNull);
    expect(tester.widget<IconButton>(previous).onPressed, isNotNull);
    expect(repository.watchCallCount, 1);

    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(find.text('July 2026'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('analytics-total-income')),
        matching: find.text('2,000.00 EGP'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('analytics-total-expense')),
        matching: find.text('400.00 EGP'),
      ),
      findsOneWidget,
    );
    expect(tester.widget<IconButton>(next).onPressed, isNotNull);
    expect(repository.watchCallCount, 1);
    expect(repository.activeWatchCount, 1);

    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('August 2026'), findsOneWidget);
    expect(tester.widget<IconButton>(next).onPressed, isNull);
    expect(repository.watchCallCount, 1);
    expect(repository.activeWatchCount, 1);
  });
}
