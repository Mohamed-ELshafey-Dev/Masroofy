import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/utils/constants.dart';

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
      'Note must be at most 500 characters',
    ),
    (
      'Arabic',
      const Locale('ar'),
      const Size(320, 700),
      'يجب ألا تتجاوز الملاحظة 500 حرفًا',
    ),
  ];

  for (final (language, locale, size, expectedError) in cases) {
    testWidgets('shows the $language note length error without saving', (
      tester,
    ) async {
      await harness.pumpScreen(tester, locale: locale, size: size);
      final note = 'a' * (AppConstants.maxDescriptionLength + 1);
      final noteField = find.byKey(
        const ValueKey('add-transaction-description'),
      );

      await tester.enterText(
        find.byKey(const ValueKey('add-transaction-amount')),
        '10',
      );
      await tester.enterText(noteField, note);
      expect(
        tester.widget<TextField>(noteField).controller!.text.runes.length,
        501,
      );
      await harness.tapVisible(
        tester,
        find.byKey(const ValueKey('add-transaction-save')),
      );

      expect(find.text(expectedError), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(harness.repository.saveCallCount, 0);
    });
  }
}
