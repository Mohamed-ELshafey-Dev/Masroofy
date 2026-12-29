import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';

import '../../../../helpers/add_transaction_screen_test_helpers.dart'
    as helpers;

void main() {
  late helpers.AddTransactionScreenHarness harness;

  setUp(() {
    harness = helpers.AddTransactionScreenHarness()..setUp();
  });

  tearDown(() => harness.tearDown());

  testWidgets('database failure shows an inline error without leaving form', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    harness.repository.saveResult = const Failed(DatabaseFailure('disk full'));

    await tester.enterText(
      find.byKey(const ValueKey('add-transaction-amount')),
      '10',
    );
    await harness.tapVisible(
      tester,
      find.byKey(const ValueKey('add-transaction-save')),
    );

    expect(
      find.text("Couldn't complete that. Please try again."),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('add-transaction-error')),
        matching: find.byIcon(Icons.error_outline),
      ),
      findsOneWidget,
    );
    expect(find.text('Add Transaction'), findsOneWidget);
    expect(harness.repository.saveCallCount, 1);
  });

  testWidgets('disables save and shows a spinner while submitting', (
    tester,
  ) async {
    final completer = Completer<Result<int>>();
    harness.repository.pendingSave = completer;
    await harness.pumpScreen(tester);

    await tester.enterText(
      find.byKey(const ValueKey('add-transaction-amount')),
      '25',
    );
    await tester.pump();
    final saveFinder = find.byKey(const ValueKey('add-transaction-save'));
    await tester.ensureVisible(saveFinder);
    await tester.pumpAndSettle();
    await tester.tap(saveFinder);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(saveFinder);
    expect(button.onPressed, isNull);
    expect(harness.repository.saveCallCount, 1);

    completer.complete(const Success(9));
    await tester.pumpAndSettle();

    expect(find.text('Transaction saved!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });
}
