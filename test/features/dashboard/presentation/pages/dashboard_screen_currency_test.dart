import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';

import '../../../../helpers/dashboard_screen_test_helpers.dart' as helpers;

void main() {
  late helpers.DashboardScreenHarness harness;
  late FakeTransactionRepository repository;

  setUp(() {
    harness = helpers.DashboardScreenHarness()..setUp();
    repository = harness.repository;
  });

  tearDown(() => harness.tearDown());

  testWidgets('changing currency recalculates totals only, never recent rows', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    repository.emit(
      Success([
        helpers.dashboardScreenEntity(
          id: 1,
          amountMinor: 500000,
          type: TransactionType.income,
        ),
        helpers.dashboardScreenEntity(id: 2, amountMinor: 123450),
        helpers.dashboardScreenEntity(
          id: 3,
          amountMinor: 10000,
          currencyCode: 'USD',
          type: TransactionType.expense,
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('3,765.50 EGP'), findsOneWidget);

    harness.settings.setCurrencyCode('USD');
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-balance')),
        matching: find.text('-100.00 USD'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-income')),
        matching: find.text('0.00 USD'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-expense')),
        matching: find.text('-100.00 USD'),
      ),
      findsOneWidget,
    );
    // Existing rows keep their original currencies and amounts.
    expect(find.byKey(const ValueKey('dashboard-recent-1')), findsOneWidget);
    expect(find.text('+5,000.00 EGP'), findsOneWidget);
    expect(find.text('-1,234.50 EGP'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-recent-3')),
        matching: find.text('-100.00 USD'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('recent list shows at most five across all currencies', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    repository.emit(
      Success([
        for (var i = 1; i <= 7; i++)
          helpers.dashboardScreenEntity(
            id: i,
            amountMinor: i * 100,
            currencyCode: ['EGP', 'USD', 'KWD', 'SAR', 'AED'][i % 5],
          ),
      ]),
    );
    await tester.pumpAndSettle();

    for (var i = 1; i <= 5; i++) {
      expect(find.byKey(ValueKey('dashboard-recent-$i')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('dashboard-recent-6')), findsNothing);
    expect(find.byKey(const ValueKey('dashboard-recent-7')), findsNothing);
  });
}
