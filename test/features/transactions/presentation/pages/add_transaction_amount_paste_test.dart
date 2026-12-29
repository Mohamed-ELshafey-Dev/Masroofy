import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/add_transaction_screen_test_helpers.dart'
    as helpers;

void main() {
  late helpers.AddTransactionScreenHarness harness;

  setUp(() {
    harness = helpers.AddTransactionScreenHarness()..setUp();
  });

  tearDown(() => harness.tearDown());

  final cases = <(String, Locale, Size, String)>[
    (
      'English',
      const Locale('en'),
      const Size(430, 900),
      'Enter a valid amount, like 1234.50 (no thousands separators)',
    ),
    (
      'Arabic',
      const Locale('ar'),
      const Size(320, 700),
      'أدخل مبلغًا صحيحًا، مثل 1234.50 (من غير فاصل للآلاف)',
    ),
  ];

  for (final (language, locale, size, expectedError) in cases) {
    testWidgets('rejected $language amount paste keeps previous text and clears', (
      tester,
    ) async {
      await harness.pumpScreen(tester, locale: locale, size: size);
      final amountField = find.byKey(
        const ValueKey('add-transaction-amount'),
      );

      await tester.enterText(amountField, '5');
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.error_outline), findsNothing);

      await tester.enterText(amountField, '50 EGP');
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(amountField).controller!.text, '5');
      expect(find.text(expectedError), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);

      await tester.enterText(amountField, '50');
      await tester.pumpAndSettle();

      expect(find.text(expectedError), findsNothing);
      expect(find.byIcon(Icons.error_outline), findsNothing);
    });
  }
}
