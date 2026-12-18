import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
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
}
