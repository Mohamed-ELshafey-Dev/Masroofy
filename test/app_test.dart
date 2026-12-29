import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/scroll/app_scroll_behavior.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/presentation/pages/add_transaction_screen.dart';
import 'package:masroofy/main.dart';

import 'helpers/fake_hydrated_storage.dart';
import 'helpers/fake_transaction_repository.dart';
import 'helpers/test_di.dart';

void main() {
  late FakeTransactionRepository repository;

  setUp(() {
    HydratedBloc.storage = FakeHydratedStorage();
    repository = FakeTransactionRepository(
      initialWatchEvents: [const Success(<TransactionEntity>[])],
    );
    addTearDown(repository.dispose);
    configureTestDependencies(repository: repository);
  });

  tearDown(() {
    HydratedBloc.storage = null;
    resetTestDependencies();
  });

  testWidgets('MasroofyApp follows SettingsCubit locale and theme at runtime', (
    tester,
  ) async {
    final settings = SettingsCubit();
    addTearDown(settings.close);

    await tester.pumpWidget(
      BlocProvider.value(value: settings, child: const MasroofyApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Transactions'), findsWidgets);
    expect(find.text('Quick Add'), findsWidgets);
    expect(find.text('Analytics'), findsWidgets);
    expect(find.text('Settings'), findsWidgets);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).locale, isNull);

    settings.setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    settings.setLocale(const Locale('ar'));
    await tester.pumpAndSettle();
    expect(find.text('الرئيسية'), findsWidgets);
    expect(
      Directionality.of(tester.element(find.text('الرئيسية').first)),
      TextDirection.rtl,
    );
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).theme?.brightness,
      Brightness.light,
    );
  });

  testWidgets('MasroofyApp installs AppScrollBehavior app-wide', (
    tester,
  ) async {
    final settings = SettingsCubit();
    addTearDown(settings.close);

    await tester.pumpWidget(
      BlocProvider.value(value: settings, child: const MasroofyApp()),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).scrollBehavior,
      isA<AppScrollBehavior>(),
    );
  });

  testWidgets('unsupported device locale falls back to Arabic (RTL)', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    final settings = SettingsCubit();
    addTearDown(settings.close);

    await tester.pumpWidget(
      BlocProvider.value(value: settings, child: const MasroofyApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('الرئيسية'), findsWidgets);
    expect(
      Directionality.of(tester.element(find.text('الرئيسية').first)),
      TextDirection.rtl,
    );
  });

  testWidgets('real app renders every screen in Arabic at 320px without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repository.initialWatchEvents = [
      Success([
        TransactionEntity(
          id: 1,
          amountMinor: 500000,
          currencyCode: 'EGP',
          category: '🍔 Food & Drinks',
          type: TransactionType.income,
          date: DateTime(2026, 8, 25),
        ),
        TransactionEntity(
          id: 2,
          amountMinor: 12345,
          currencyCode: 'KWD',
          category: '🚗 Transport',
          type: TransactionType.expense,
          date: DateTime(2026, 8, 24),
        ),
      ]),
    ];
    final settings = SettingsCubit()..setLocale(const Locale('ar'));
    addTearDown(settings.close);

    await tester.pumpWidget(
      BlocProvider.value(value: settings, child: const MasroofyApp()),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('الرصيد'), findsOneWidget);
    expect(find.text('+5,000.00 EGP'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('shell-tab-1')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('المعاملات'), findsWidgets);
    expect(find.byKey(const ValueKey('transaction-row-1')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('shell-tab-2')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(AddTransactionScreen), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('shell-tab-4')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('settings-currency')), findsOneWidget);
  });
}
