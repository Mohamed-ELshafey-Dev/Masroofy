import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/presentation/pages/transactions_screen.dart';

import '../../../../helpers/fake_transaction_repository.dart';
import '../../../../helpers/transactions_screen_test_helpers.dart' as helpers;

void main() {
  late helpers.TransactionsScreenHarness harness;
  late FakeTransactionRepository repository;

  setUp(() {
    harness = helpers.TransactionsScreenHarness()..setUp();
    repository = harness.repository;
  });

  testWidgets('shows loading, empty, then loaded rows with signed amounts', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.emit(const Success(<TransactionEntity>[]));
    await tester.pumpAndSettle();
    expect(find.text('No transactions yet'), findsOneWidget);

    repository.emit(
      Success([
        helpers.transactionsScreenEntity(
          id: 1,
          amountMinor: 123450,
          description: 'Lunch',
          category: '🍔 Food & Drinks',
        ),
        helpers.transactionsScreenEntity(
          id: 2,
          amountMinor: 500000,
          category: '💰 Salary',
          type: TransactionType.income,
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('transaction-row-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('transaction-row-2')), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('-1,234.50 EGP'), findsOneWidget);
    expect(find.text('+5,000.00 EGP'), findsOneWidget);
    expect(find.textContaining('Food & Drinks'), findsOneWidget);
    expect(find.textContaining('Salary'), findsWidgets);
  });

  testWidgets('filters by type and search query; clear filters restores list', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    repository.emit(
      Success([
        helpers.transactionsScreenEntity(
          id: 1,
          description: 'Lunch with team',
          category: '🍔 Food & Drinks',
        ),
        helpers.transactionsScreenEntity(
          id: 2,
          description: 'Monthly pay',
          category: '💰 Salary',
          type: TransactionType.income,
        ),
      ]),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('filter-income')));
    await tester.pump();
    expect(find.byKey(const ValueKey('transaction-row-1')), findsNothing);
    expect(find.byKey(const ValueKey('transaction-row-2')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('filter-all')));
    await tester.pump();
    expect(find.byKey(const ValueKey('transaction-row-1')), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('transactions-search')),
      'LUNCH',
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('transaction-row-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('transaction-row-2')), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('transactions-search')),
      'nothing matches',
    );
    await tester.pump();
    expect(find.text('No transactions match your filters'), findsOneWidget);
    expect(find.byKey(const ValueKey('transaction-row-1')), findsNothing);

    await tester.tap(find.text('Clear filters'));
    await tester.pump();
    expect(find.byKey(const ValueKey('transaction-row-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('transaction-row-2')), findsOneWidget);
    final search = tester.widget<TextField>(
      find.byKey(const ValueKey('transactions-search')),
    );
    expect(search.controller!.text, isEmpty);
  });

  testWidgets('load error shows localized failure and retry reloads', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    repository.emit(const Failed(DatabaseFailure('db down')));
    await tester.pump();

    expect(
      find.text("Couldn't complete that. Please try again."),
      findsOneWidget,
    );
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    expect(repository.watchCallCount, 2);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.emit(
      Success([
        helpers.transactionsScreenEntity(id: 1, description: 'Back again'),
      ]),
    );
    await tester.pump();
    expect(find.text('Back again'), findsOneWidget);
  });

  testWidgets('renders Arabic RTL with localized category and no overflow', (
    tester,
  ) async {
    await harness.pumpScreen(
      tester,
      locale: const Locale('ar'),
      size: const Size(320, 700),
    );
    repository.emit(
      Success([
        helpers.transactionsScreenEntity(
          id: 1,
          amountMinor: 12345,
          category: '🍔 Food & Drinks',
          description: null,
        ),
      ]),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      Directionality.of(tester.element(find.byType(TransactionsScreen))),
      TextDirection.rtl,
    );
    expect(find.text('الكل'), findsOneWidget);
    expect(find.text('دخل'), findsOneWidget);
    expect(find.text('مصروف'), findsOneWidget);
    expect(find.textContaining('أكل ومشروبات'), findsWidgets);
    expect(find.text('-123.45 EGP'), findsOneWidget);
    final moneyText = tester.widget<Text>(find.text('-123.45 EGP'));
    expect(moneyText.textDirection, TextDirection.ltr);
  });
}
