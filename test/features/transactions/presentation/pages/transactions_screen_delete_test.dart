import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/value_objects/transactions_filter.dart';

import '../../../../helpers/fake_transaction_repository.dart';
import '../../../../helpers/transactions_screen_test_helpers.dart' as helpers;

void main() {
  late helpers.TransactionsScreenHarness harness;
  late FakeTransactionRepository repository;

  setUp(() {
    harness = helpers.TransactionsScreenHarness()..setUp();
    repository = harness.repository;
  });

  testWidgets('menu delete asks for confirmation and deletes via cubit', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    repository.emit(
      Success([helpers.transactionsScreenEntity(id: 7, description: 'Coffee')]),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('transaction-menu-7')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Transaction'), findsOneWidget);
    expect(
      find.text('Are you sure you want to delete this transaction?'),
      findsOneWidget,
    );

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repository.deleteCallCount, 0);
    expect(find.byKey(const ValueKey('transaction-row-7')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('transaction-menu-7')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(repository.deleteCallCount, 1);
    expect(repository.deletedId, 7);
    expect(find.byKey(const ValueKey('transaction-row-7')), findsOneWidget);

    repository.emit(const Success(<TransactionEntity>[]));
    await tester.pumpAndSettle();
    expect(find.text('No transactions yet'), findsOneWidget);
  });

  testWidgets('swipe delete asks for confirmation and deletes', (tester) async {
    await harness.pumpScreen(tester);
    repository.emit(
      Success([helpers.transactionsScreenEntity(id: 3, description: 'Taxi')]),
    );
    await tester.pump();

    await tester.drag(
      find.byKey(const ValueKey('transaction-dismissible-3')),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Delete Transaction'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(repository.deleteCallCount, 1);
    expect(repository.deletedId, 3);
    expect(find.byKey(const ValueKey('transaction-row-3')), findsOneWidget);
  });

  testWidgets('delete failure shows snackbar and keeps the row', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    repository.emit(
      Success([helpers.transactionsScreenEntity(id: 1, description: 'Lunch')]),
    );
    await tester.pump();
    repository.deleteResult = const Failed(DatabaseFailure('delete failed'));

    await tester.tap(find.byKey(const ValueKey('transaction-menu-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(
      find.text("Couldn't complete that. Please try again."),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('transaction-row-1')), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets(
    'delete failure while filtered empty keeps view and shows snackbar',
    (tester) async {
      await harness.pumpScreen(tester);
      repository.emit(
        Success([
          helpers.transactionsScreenEntity(id: 1, description: 'Lunch'),
        ]),
      );
      await tester.pump();
      harness.cubit.setFilter(const TransactionsFilter(query: 'missing'));
      await tester.pump();
      expect(find.text('No transactions match your filters'), findsOneWidget);

      repository.deleteResult = const Failed(DatabaseFailure('delete failed'));
      await harness.cubit.delete(1);
      await tester.pumpAndSettle();

      expect(find.text('No transactions match your filters'), findsOneWidget);
      expect(
        find.text("Couldn't complete that. Please try again."),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
    },
  );
}
