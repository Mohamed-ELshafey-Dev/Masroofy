import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/theme/app_theme.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/usecases/delete_transaction_usecase.dart';
import 'package:masroofy/features/transactions/domain/usecases/filter_transactions_usecase.dart';
import 'package:masroofy/features/transactions/domain/usecases/watch_transactions_usecase.dart';
import 'package:masroofy/features/transactions/presentation/cubit/transactions_cubit.dart';
import 'package:masroofy/features/transactions/presentation/pages/transactions_screen.dart';
import 'package:masroofy/l10n/app_localizations.dart';

import 'fake_transaction_repository.dart';

/// Shared setup and pumping helpers for transactions screen test files.
class TransactionsScreenHarness {
  late FakeTransactionRepository repository;
  late TransactionsCubit cubit;

  void setUp() {
    repository = FakeTransactionRepository();
    addTearDown(repository.dispose);
    cubit = TransactionsCubit(
      WatchTransactionsUseCase(repository),
      DeleteTransactionUseCase(repository),
      const FilterTransactionsUseCase(),
    );
    addTearDown(cubit.close);
  }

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
}

TransactionEntity transactionsScreenEntity({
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
