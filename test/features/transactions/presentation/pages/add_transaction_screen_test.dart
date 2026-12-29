import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/presentation/pages/add_transaction_screen.dart';

import '../../../../helpers/add_transaction_screen_test_helpers.dart'
    as helpers;

void main() {
  late helpers.AddTransactionScreenHarness harness;

  setUp(() {
    harness = helpers.AddTransactionScreenHarness()..setUp();
  });

  tearDown(() => harness.tearDown());

  testWidgets('renders the manual entry form with defaults', (tester) async {
    await harness.pumpScreen(tester);

    expect(find.text('Add Transaction'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('add-transaction-amount')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('add-transaction-description')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('add-transaction-date')), findsOneWidget);
    expect(find.byKey(const ValueKey('add-transaction-save')), findsOneWidget);
    expect(find.text('Expense'), findsWidgets);
    expect(find.text('Income'), findsWidgets);
    expect(find.textContaining('Food & Drinks'), findsWidgets);
    expect(find.text('EGP'), findsOneWidget);
  });

  testWidgets('shows inline validation error, then saves normalized amount', (
    tester,
  ) async {
    await harness.pumpScreen(tester);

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

    await tester.enterText(
      find.byKey(const ValueKey('add-transaction-amount')),
      '٣٫٥٠',
    );
    await tester.enterText(
      find.byKey(const ValueKey('add-transaction-description')),
      '  قهوة  ',
    );
    await harness.tapVisible(
      tester,
      find.byKey(const ValueKey('add-transaction-save')),
    );

    expect(harness.repository.saveCallCount, 1);
    expect(
      find.text('Enter a valid amount, like 1234.50 (no thousands separators)'),
      findsNothing,
    );
    expect(find.text('Transaction saved!'), findsOneWidget);
    final saved = harness.repository.savedTransaction!;
    expect(saved.amountMinor, 350);
    expect(saved.currencyCode, 'EGP');
    expect(saved.description, 'قهوة');
    expect(saved.category, '🍔 Food & Drinks');
    expect(saved.type, TransactionType.expense);
    final now = DateTime.now();
    expect(saved.date.year, now.year);
    expect(saved.date.month, now.month);
    expect(saved.date.day, now.day);

    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('uses settings currency, selected type and stored category', (
    tester,
  ) async {
    harness.settings.setCurrencyCode('KWD');
    await harness.pumpScreen(tester);

    expect(find.text('KWD'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('add-transaction-amount')),
      '12.345',
    );
    await harness.tapVisible(
      tester,
      find.byKey(const ValueKey('add-type-income')),
    );
    await harness.tapVisible(
      tester,
      find.byKey(const ValueKey('add-category-8')),
    );
    await harness.tapVisible(
      tester,
      find.byKey(const ValueKey('add-transaction-save')),
    );

    final saved = harness.repository.savedTransaction!;
    expect(saved.amountMinor, 12345);
    expect(saved.currencyCode, 'KWD');
    expect(saved.type, TransactionType.income);
    expect(saved.category, '💰 Salary');
    expect(saved.description, isNull);

    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('date field opens the date picker', (tester) async {
    await harness.pumpScreen(tester);

    await harness.tapVisible(
      tester,
      find.byKey(const ValueKey('add-transaction-date')),
    );

    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
  });

  testWidgets('renders Arabic RTL category chips and saves stored value', (
    tester,
  ) async {
    await harness.pumpScreen(
      tester,
      locale: const Locale('ar'),
      size: const Size(320, 700),
    );

    expect(tester.takeException(), isNull);
    expect(
      Directionality.of(tester.element(find.byType(AddTransactionScreen))),
      TextDirection.rtl,
    );
    expect(find.text('إضافة معاملة'), findsOneWidget);
    expect(find.text('النوع'), findsOneWidget);
    expect(find.text('المبلغ'), findsOneWidget);
    expect(find.text('الفئة'), findsOneWidget);
    expect(find.text('التاريخ'), findsOneWidget);
    expect(find.textContaining('أكل ومشروبات'), findsWidgets);
    expect(find.text('مصروف'), findsWidgets);
    expect(find.text('دخل'), findsWidgets);

    await tester.enterText(
      find.byKey(const ValueKey('add-transaction-amount')),
      '١٢٣٫٤٥',
    );
    await harness.tapVisible(
      tester,
      find.byKey(const ValueKey('add-category-8')),
    );
    await harness.tapVisible(
      tester,
      find.byKey(const ValueKey('add-transaction-save')),
    );

    expect(tester.takeException(), isNull);
    final saved = harness.repository.savedTransaction!;
    expect(saved.amountMinor, 12345);
    expect(saved.category, '💰 Salary');
    expect(saved.currencyCode, 'EGP');
    expect(find.text('تم حفظ المعاملة!'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
  });
}
