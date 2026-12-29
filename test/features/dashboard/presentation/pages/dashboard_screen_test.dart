import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/dashboard/presentation/pages/dashboard_screen.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/presentation/pages/add_transaction_screen.dart';

import '../../../../helpers/dashboard_screen_test_helpers.dart' as helpers;
import '../../../../helpers/fake_transaction_repository.dart';

void main() {
  late helpers.DashboardScreenHarness harness;
  late FakeTransactionRepository repository;

  setUp(() {
    harness = helpers.DashboardScreenHarness()..setUp();
    repository = harness.repository;
  });

  tearDown(() => harness.tearDown());

  testWidgets('shows loading, empty, then active-currency totals and rows', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.emit(const Success(<TransactionEntity>[]));
    await tester.pumpAndSettle();
    expect(find.text('No transactions yet'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('dashboard-add-transaction')),
      findsOneWidget,
    );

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
        ),
        helpers.dashboardScreenEntity(
          id: 4,
          amountMinor: 5000,
          currencyCode: 'KWD',
          type: TransactionType.income,
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-balance')),
        matching: find.text('3,765.50 EGP'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-income')),
        matching: find.text('+5,000.00 EGP'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-expense')),
        matching: find.text('-1,234.50 EGP'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('dashboard-recent-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard-recent-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard-recent-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard-recent-4')), findsOneWidget);
    expect(find.text('-100.00 USD'), findsOneWidget);
    expect(find.text('+5.000 KWD'), findsOneWidget);
  });

  testWidgets('error state localizes failure and retry reloads', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    repository.emit(const Failed(DatabaseFailure('db down')));
    await tester.pumpAndSettle();

    expect(
      find.text("Couldn't complete that. Please try again."),
      findsOneWidget,
    );
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(repository.watchCallCount, 2);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.emit(
      Success([
        helpers.dashboardScreenEntity(
          id: 1,
          amountMinor: 500,
          type: TransactionType.income,
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-balance')),
        matching: find.text('5.00 EGP'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('add transaction button opens the entry form', (tester) async {
    await harness.pumpScreen(tester);
    repository.emit(const Success(<TransactionEntity>[]));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('dashboard-add-transaction')));
    await tester.pumpAndSettle();
    expect(find.byType(AddTransactionScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('renders Arabic RTL with mixed currencies and no overflow', (
    tester,
  ) async {
    await harness.pumpScreen(
      tester,
      locale: const Locale('ar'),
      size: const Size(320, 700),
    );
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
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      Directionality.of(tester.element(find.byType(DashboardScreen))),
      TextDirection.rtl,
    );
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('الرصيد'), findsOneWidget);
    expect(find.text('إجمالي الدخل'), findsOneWidget);
    expect(find.text('إجمالي المصروفات'), findsOneWidget);
    expect(find.text('أحدث المعاملات'), findsOneWidget);
    expect(find.text('إضافة معاملة'), findsOneWidget);
    expect(find.text('-100.00 USD'), findsOneWidget);
    final moneyText = tester.widget<Text>(find.text('-100.00 USD'));
    expect(moneyText.textDirection, TextDirection.ltr);
  });
}
