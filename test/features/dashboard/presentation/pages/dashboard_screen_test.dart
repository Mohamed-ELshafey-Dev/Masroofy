import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/theme/app_theme.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/dashboard/domain/usecases/get_dashboard_summary_usecase.dart';
import 'package:masroofy/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:masroofy/features/dashboard/presentation/pages/dashboard_screen.dart';
import 'package:masroofy/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/usecases/watch_transactions_usecase.dart';
import 'package:masroofy/features/transactions/presentation/pages/add_transaction_screen.dart';
import 'package:masroofy/l10n/app_localizations.dart';

import '../../../../helpers/fake_hydrated_storage.dart';
import '../../../../helpers/fake_transaction_repository.dart';
import '../../../../helpers/test_di.dart';

void main() {
  late FakeTransactionRepository repository;
  late SettingsCubit settings;
  late DashboardCubit cubit;

  setUp(() {
    HydratedBloc.storage = FakeHydratedStorage();
    repository = FakeTransactionRepository();
    addTearDown(repository.dispose);
    configureTestDependencies(repository: repository);
    settings = SettingsCubit();
    addTearDown(settings.close);
    cubit = DashboardCubit(
      WatchTransactionsUseCase(repository),
      const GetDashboardSummaryUseCase(),
    );
    addTearDown(cubit.close);
  });

  tearDown(() {
    HydratedBloc.storage = null;
    resetTestDependencies();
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
          home: DashboardScreen(cubit: cubit),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows loading, empty, then active-currency totals and rows', (
    tester,
  ) async {
    await pumpScreen(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.emit(const Success(<TransactionEntity>[]));
    await tester.pumpAndSettle();
    expect(find.text('No transactions yet'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('dashboard-add-transaction')),
      findsOneWidget,
    );

    repository.emit(
      Success([
        _entity(
          id: 1,
          amountMinor: 500000,
          type: TransactionType.income,
        ),
        _entity(id: 2, amountMinor: 123450),
        _entity(id: 3, amountMinor: 10000, currencyCode: 'USD'),
        _entity(
          id: 4,
          amountMinor: 5000,
          currencyCode: 'KWD',
          type: TransactionType.income,
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-balance')),
        matching: find.text('3,765.50 EGP'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-income')),
        matching: find.text('+5,000.00 EGP'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-expense')),
        matching: find.text('-1,234.50 EGP'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('dashboard-recent-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard-recent-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard-recent-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard-recent-4')), findsOneWidget);
    expect(find.text('-100.00 USD'), findsOneWidget);
    expect(find.text('+5.000 KWD'), findsOneWidget);
  });

  testWidgets('changing currency recalculates totals only, never recent rows', (
    tester,
  ) async {
    await pumpScreen(tester);
    repository.emit(
      Success([
        _entity(
          id: 1,
          amountMinor: 500000,
          type: TransactionType.income,
        ),
        _entity(id: 2, amountMinor: 123450),
        _entity(
          id: 3,
          amountMinor: 10000,
          currencyCode: 'USD',
          type: TransactionType.expense,
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('3,765.50 EGP'), findsOneWidget);

    settings.setCurrencyCode('USD');
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-balance')),
        matching: find.text('-100.00 USD'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-income')),
        matching: find.text('0.00 USD'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-expense')),
        matching: find.text('-100.00 USD'),
      ),
      findsOneWidget,
    );
    // Existing rows keep their original currencies and amounts.
    expect(find.byKey(const ValueKey('dashboard-recent-1')), findsOneWidget);
    expect(find.text('+5,000.00 EGP'), findsOneWidget);
    expect(find.text('-1,234.50 EGP'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-recent-3')),
        matching: find.text('-100.00 USD'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('recent list shows at most five across all currencies', (
    tester,
  ) async {
    await pumpScreen(tester);
    repository.emit(
      Success([
        for (var i = 1; i <= 7; i++)
          _entity(
            id: i,
            amountMinor: i * 100,
            currencyCode: ['EGP', 'USD', 'KWD', 'SAR', 'AED'][i % 5],
          ),
      ]),
    );
    await tester.pumpAndSettle();

    for (var i = 1; i <= 5; i++) {
      expect(find.byKey(ValueKey('dashboard-recent-$i')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('dashboard-recent-6')), findsNothing);
    expect(find.byKey(const ValueKey('dashboard-recent-7')), findsNothing);
  });

  testWidgets('error state localizes failure and retry reloads', (
    tester,
  ) async {
    await pumpScreen(tester);
    repository.emit(const Failed(DatabaseFailure('db down')));
    await tester.pumpAndSettle();

    expect(
      find.text("Couldn't complete that. Please try again."),
      findsOneWidget,
    );
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(repository.watchCallCount, 2);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.emit(
      Success([
        _entity(id: 1, amountMinor: 500, type: TransactionType.income),
      ]),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-balance')),
        matching: find.text('5.00 EGP'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('add transaction button opens the entry form', (tester) async {
    await pumpScreen(tester);
    repository.emit(const Success(<TransactionEntity>[]));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('dashboard-add-transaction')));
    await tester.pumpAndSettle();
    expect(find.byType(AddTransactionScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('renders Arabic RTL with mixed currencies and no overflow', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      locale: const Locale('ar'),
      size: const Size(320, 700),
    );
    repository.emit(
      Success([
        _entity(id: 1, amountMinor: 500000, type: TransactionType.income),
        _entity(id: 2, amountMinor: 123450),
        _entity(id: 3, amountMinor: 10000, currencyCode: 'USD'),
      ]),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      Directionality.of(tester.element(find.byType(DashboardScreen))),
      TextDirection.rtl,
    );
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('الرصيد'), findsOneWidget);
    expect(find.text('إجمالي الدخل'), findsOneWidget);
    expect(find.text('إجمالي المصروفات'), findsOneWidget);
    expect(find.text('أحدث المعاملات'), findsOneWidget);
    expect(find.text('إضافة معاملة'), findsOneWidget);
    expect(find.text('-100.00 USD'), findsOneWidget);
    final moneyText = tester.widget<Text>(find.text('-100.00 USD'));
    expect(moneyText.textDirection, TextDirection.ltr);
  });
}

TransactionEntity _entity({
  required int id,
  int amountMinor = 1000,
  String currencyCode = 'EGP',
  TransactionType type = TransactionType.expense,
}) {
  return TransactionEntity(
    id: id,
    amountMinor: amountMinor,
    currencyCode: currencyCode,
    category: '🍔 Food & Drinks',
    type: type,
    date: DateTime(2026, 8, 25),
  );
}
