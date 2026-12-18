import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/theme/app_theme.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:masroofy/features/transactions/domain/usecases/add_transaction_usecase.dart';
import 'package:masroofy/features/transactions/presentation/cubit/add_transaction_cubit.dart';
import 'package:masroofy/features/transactions/presentation/pages/add_transaction_screen.dart';
import 'package:masroofy/l10n/app_localizations.dart';

import '../../../../helpers/fake_hydrated_storage.dart';
import '../../../../helpers/fake_transaction_repository.dart';

void main() {
  late FakeTransactionRepository repository;
  late SettingsCubit settings;
  late AddTransactionCubit cubit;

  setUp(() {
    HydratedBloc.storage = FakeHydratedStorage();
    repository = FakeTransactionRepository();
    addTearDown(repository.dispose);
    settings = SettingsCubit();
    addTearDown(settings.close);
    cubit = AddTransactionCubit(AddTransactionUseCase(repository));
    addTearDown(cubit.close);
  });

  tearDown(() {
    HydratedBloc.storage = null;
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
      BlocProvider<SettingsCubit>.value(
        value: settings,
        child: MaterialApp(
          theme: AppTheme.light,
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: AddTransactionScreen(cubit: cubit),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.pump();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('renders the manual entry form with defaults', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Add Transaction'), findsOneWidget);
    expect(find.byKey(const ValueKey('add-transaction-amount')), findsOneWidget);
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
    await pumpScreen(tester);

    await tapVisible(tester, find.byKey(const ValueKey('add-transaction-save')));

    expect(find.text('Amount must be greater than zero'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(repository.saveCallCount, 0);

    await tester.enterText(
      find.byKey(const ValueKey('add-transaction-amount')),
      '٣٫٥٠',
    );
    await tester.enterText(
      find.byKey(const ValueKey('add-transaction-description')),
      '  قهوة  ',
    );
    await tapVisible(tester, find.byKey(const ValueKey('add-transaction-save')));

    expect(repository.saveCallCount, 1);
    expect(find.text('Amount must be greater than zero'), findsNothing);
    expect(find.text('Transaction saved!'), findsOneWidget);
    final saved = repository.savedTransaction!;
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
    settings.setCurrencyCode('KWD');
    await pumpScreen(tester);

    expect(find.text('KWD'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('add-transaction-amount')),
      '12.345',
    );
    await tapVisible(tester, find.byKey(const ValueKey('add-type-income')));
    await tapVisible(tester, find.byKey(const ValueKey('add-category-8')));
    await tapVisible(tester, find.byKey(const ValueKey('add-transaction-save')));

    final saved = repository.savedTransaction!;
    expect(saved.amountMinor, 12345);
    expect(saved.currencyCode, 'KWD');
    expect(saved.type, TransactionType.income);
    expect(saved.category, '💰 Salary');
    expect(saved.description, isNull);

    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('database failure shows an inline error without leaving form', (
    tester,
  ) async {
    await pumpScreen(tester);
    repository.saveResult = const Failed(DatabaseFailure('disk full'));

    await tester.enterText(
      find.byKey(const ValueKey('add-transaction-amount')),
      '10',
    );
    await tapVisible(tester, find.byKey(const ValueKey('add-transaction-save')));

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
    expect(repository.saveCallCount, 1);
  });

  testWidgets('disables save and shows a spinner while submitting', (
    tester,
  ) async {
    final completer = Completer<Result<int>>();
    repository.pendingSave = completer;
    await pumpScreen(tester);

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
    expect(repository.saveCallCount, 1);

    completer.complete(const Success(9));
    await tester.pumpAndSettle();

    expect(find.text('Transaction saved!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('date field opens the date picker', (tester) async {
    await pumpScreen(tester);

    await tapVisible(tester, find.byKey(const ValueKey('add-transaction-date')));

    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
  });

  testWidgets('renders Arabic RTL category chips and saves stored value', (
    tester,
  ) async {
    await pumpScreen(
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
    await tapVisible(tester, find.byKey(const ValueKey('add-category-8')));
    await tapVisible(tester, find.byKey(const ValueKey('add-transaction-save')));

    expect(tester.takeException(), isNull);
    final saved = repository.savedTransaction!;
    expect(saved.amountMinor, 12345);
    expect(saved.category, '💰 Salary');
    expect(saved.currencyCode, 'EGP');
    expect(find.text('تم حفظ المعاملة!'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
  });
}
