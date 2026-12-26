import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:masroofy/core/theme/app_theme.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/analytics/domain/usecases/get_analytics_summary_usecase.dart';
import 'package:masroofy/features/analytics/presentation/cubit/analytics_cubit.dart';
import 'package:masroofy/features/analytics/presentation/pages/analytics_screen.dart';
import 'package:masroofy/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/usecases/watch_transactions_usecase.dart';
import 'package:masroofy/l10n/app_localizations.dart';

import 'fake_hydrated_storage.dart';
import 'fake_transaction_repository.dart';
import 'test_di.dart';

/// Shared setup and pumping helpers for analytics screen test files.
class AnalyticsScreenHarness {
  static final fixedNow = DateTime(2026, 8, 15);

  late FakeTransactionRepository repository;
  late SettingsCubit settings;
  late AnalyticsCubit cubit;

  void setUp() {
    HydratedBloc.storage = FakeHydratedStorage();
    repository = FakeTransactionRepository();
    addTearDown(repository.dispose);
    configureTestDependencies(repository: repository);
    settings = SettingsCubit();
    addTearDown(settings.close);
    cubit = AnalyticsCubit(
      WatchTransactionsUseCase(repository),
      const GetAnalyticsSummaryUseCase(),
    );
    addTearDown(cubit.close);
  }

  void tearDown() {
    HydratedBloc.storage = null;
    resetTestDependencies();
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = const Size(430, 900),
    ThemeData? theme,
    DateTime? now,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider<SettingsCubit>.value(
        value: settings,
        child: MaterialApp(
          theme: theme ?? AppTheme.light,
          locale: locale,
          supportedLocales: const [
            Locale('en'),
            Locale('ar'),
            Locale('ar', 'EG'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: AnalyticsScreen(cubit: cubit, now: () => now ?? fixedNow),
        ),
      ),
    );
    await tester.pump();
  }
}

TransactionEntity analyticsScreenEntity({
  required int id,
  DateTime? date,
  int amountMinor = 1000,
  String currencyCode = 'EGP',
  String category = 'Food',
  TransactionType type = TransactionType.expense,
}) {
  return TransactionEntity(
    id: id,
    amountMinor: amountMinor,
    currencyCode: currencyCode,
    category: category,
    type: type,
    date: date ?? DateTime(2026, 8, 25),
  );
}
