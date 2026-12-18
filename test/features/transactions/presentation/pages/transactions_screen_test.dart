import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/theme/app_theme.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/usecases/delete_transaction_usecase.dart';
import 'package:masroofy/features/transactions/domain/usecases/filter_transactions_usecase.dart';
import 'package:masroofy/features/transactions/domain/usecases/watch_transactions_usecase.dart';
import 'package:masroofy/features/transactions/presentation/cubit/transactions_cubit.dart';
import 'package:masroofy/features/transactions/presentation/pages/transactions_screen.dart';
import 'package:masroofy/l10n/app_localizations.dart';

import '../../../../helpers/fake_transaction_repository.dart';

void main() {
  late FakeTransactionRepository repository;
  late TransactionsCubit cubit;

  setUp(() {
    repository = FakeTransactionRepository();
    addTearDown(repository.dispose);
    cubit = TransactionsCubit(
      WatchTransactionsUseCase(repository),
      DeleteTransactionUseCase(repository),
      const FilterTransactionsUseCase(),
    );
    addTearDown(cubit.close);
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = const Size(430, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: TransactionsScreen(cubit: cubit),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows loading, empty, then loaded rows with signed amounts', (
    tester,
  ) async {
    await pumpScreen(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.emit(const Success(<TransactionEntity>[]));
    await tester.pumpAndSettle();
    expect(find.text('No transactions yet'), findsOneWidget);

    repository.emit(
      Success([
        _entity(
          id: 1,
          amountMinor: 123450,
          description: 'Lunch',
          category: '🍔 Food & Drinks',
        ),
        _entity(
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
    await pumpScreen(tester);
    repository.emit(
      Success([
        _entity(
          id: 1,
          description: 'Lunch with team',
          category: '🍔 Food & Drinks',
        ),
        _entity(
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

  testWidgets('menu delete asks for confirmation and deletes via cubit', (
    tester,
  ) async {
    await pumpScreen(tester);
    repository.emit(Success([_entity(id: 7, description: 'Coffee')]));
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
    await pumpScreen(tester);
    repository.emit(Success([_entity(id: 3, description: 'Taxi')]));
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
    await pumpScreen(tester);
    repository.emit(Success([_entity(id: 1, description: 'Lunch')]));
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

  testWidgets('load error shows localized failure and retry reloads', (
    tester,
  ) async {
    await pumpScreen(tester);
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

    repository.emit(Success([_entity(id: 1, description: 'Back again')]));
    await tester.pump();
    expect(find.text('Back again'), findsOneWidget);
  });

  testWidgets('renders Arabic RTL with localized category and no overflow', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      locale: const Locale('ar'),
      size: const Size(320, 700),
    );
    repository.emit(
      Success([
        _entity(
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

TransactionEntity _entity({
  required int id,
  int amountMinor = 1000,
  String? description,
  String category = '🍔 Food & Drinks',
  TransactionType type = TransactionType.expense,
}) {
  return TransactionEntity(
    id: id,
    amountMinor: amountMinor,
    currencyCode: 'EGP',
    description: description,
    category: category,
    type: type,
    date: DateTime(2026, 8, 25),
  );
}
