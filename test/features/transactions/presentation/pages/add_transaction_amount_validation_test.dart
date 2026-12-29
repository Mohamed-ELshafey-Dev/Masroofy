import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/features/transactions/presentation/cubit/add_transaction_state.dart';

import '../../../../helpers/add_transaction_screen_test_helpers.dart'
    as helpers;

void main() {
  late helpers.AddTransactionScreenHarness harness;

  setUp(() {
    harness = helpers.AddTransactionScreenHarness()..setUp();
  });

  tearDown(() => harness.tearDown());

  testWidgets('shows inline invalid amount error in English for 1,234 EGP', (
    tester,
  ) async {
    await harness.pumpScreen(tester);

    await tester.enterText(
      find.byKey(const ValueKey('add-transaction-amount')),
      '1,234',
    );
    await harness.tapVisible(
      tester,
      find.byKey(const ValueKey('add-transaction-save')),
    );

    expect(
      find.text('Enter a valid amount, like 1234.50 (no thousands separators)'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(harness.repository.saveCallCount, 0);
  });

  testWidgets('shows inline invalid amount error in Arabic for 1,234 EGP', (
    tester,
  ) async {
    await harness.pumpScreen(
      tester,
      locale: const Locale('ar'),
      size: const Size(320, 700),
    );

    await tester.enterText(
      find.byKey(const ValueKey('add-transaction-amount')),
      '1,234',
    );
    await harness.tapVisible(
      tester,
      find.byKey(const ValueKey('add-transaction-save')),
    );

    expect(
      find.text('أدخل مبلغًا صحيحًا، مثل 1234.50 (من غير فاصل للآلاف)'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(harness.repository.saveCallCount, 0);
  });

  testWidgets('double-tapping save keeps KWD comma error visible without spinner', (
    tester,
  ) async {
    harness.settings.setCurrencyCode('KWD');
    await harness.pumpScreen(tester);
    final states = <AddTransactionState>[];
    final subscription = harness.cubit.stream.listen(states.add);
    addTearDown(subscription.cancel);

    await tester.enterText(
      find.byKey(const ValueKey('add-transaction-amount')),
      '1,234',
    );

    for (var tap = 0; tap < 2; tap++) {
      await harness.tapVisible(
        tester,
        find.byKey(const ValueKey('add-transaction-save')),
      );
      expect(
        find.text(
          'Enter a valid amount, like 1234.50 (no thousands separators)',
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    }

    expect(harness.repository.saveCallCount, 0);
    expect(states, hasLength(2));
    expect(states, everyElement(isA<AddTransactionFailure>()));
  });
}
