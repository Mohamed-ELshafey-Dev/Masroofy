import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:masroofy/core/theme/app_theme.dart';
import 'package:masroofy/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:masroofy/features/transactions/domain/usecases/add_transaction_usecase.dart';
import 'package:masroofy/features/transactions/presentation/cubit/add_transaction_cubit.dart';
import 'package:masroofy/features/transactions/presentation/pages/add_transaction_screen.dart';
import 'package:masroofy/l10n/app_localizations.dart';

import 'fake_hydrated_storage.dart';
import 'fake_transaction_repository.dart';

/// Shared setup and pumping helpers for add transaction screen test files.
class AddTransactionScreenHarness {
  late FakeTransactionRepository repository;
  late SettingsCubit settings;
  late AddTransactionCubit cubit;

  void setUp() {
    HydratedBloc.storage = FakeHydratedStorage();
    repository = FakeTransactionRepository();
    addTearDown(repository.dispose);
    settings = SettingsCubit();
    addTearDown(settings.close);
    cubit = AddTransactionCubit(AddTransactionUseCase(repository));
    addTearDown(cubit.close);
  }

  void tearDown() {
    HydratedBloc.storage = null;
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
}
