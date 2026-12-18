import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:masroofy/core/theme/app_theme.dart';
import 'package:masroofy/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:masroofy/features/settings/presentation/cubit/settings_state.dart';
import 'package:masroofy/features/settings/presentation/pages/settings_screen.dart';
import 'package:masroofy/l10n/app_localizations.dart';

import '../../../../helpers/fake_hydrated_storage.dart';

void main() {
  late SettingsCubit settings;

  setUp(() {
    HydratedBloc.storage = FakeHydratedStorage();
    settings = SettingsCubit();
    addTearDown(settings.close);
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
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders defaults, helper text, and >=44px rows', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Settings'), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-theme')), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-language')), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-currency')), findsOneWidget);
    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Follow device'), findsOneWidget);
    expect(find.text('Currency'), findsOneWidget);
    expect(find.text('EGP'), findsOneWidget);
    expect(
      find.text(
        'Changing currency only affects new transactions and dashboard '
        'totals. Existing amounts are never converted or relabeled.',
      ),
      findsOneWidget,
    );

    for (final key in [
      'settings-theme',
      'settings-language',
      'settings-currency',
    ]) {
      final size = tester.getSize(find.byKey(ValueKey(key)));
      expect(size.height, greaterThanOrEqualTo(44), reason: '$key height');
    }
  });

  testWidgets('theme dialog selects a mode and cancel leaves it unchanged', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.byKey(const ValueKey('settings-theme')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('settings-theme-system')), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-theme-light')), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-theme-dark')), findsOneWidget);
    expect(
      find.byIcon(Icons.check),
      findsOneWidget,
      reason: 'current System option is checked',
    );
    for (final key in [
      'settings-theme-system',
      'settings-theme-light',
      'settings-theme-dark',
    ]) {
      expect(
        tester.getSize(find.byKey(ValueKey(key))).height,
        greaterThanOrEqualTo(48),
      );
    }

    await tester.tap(find.byKey(const ValueKey('settings-theme-dark')));
    await tester.pumpAndSettle();

    expect(settings.state.themeMode, ThemeMode.dark);
    expect(find.text('Dark'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings-theme')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(settings.state.themeMode, ThemeMode.dark);
  });

  testWidgets('language dialog switches between en, ar, and follow device', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.byKey(const ValueKey('settings-language')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('settings-language-device')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('settings-language-en')), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-language-ar')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings-language-ar')));
    await tester.pumpAndSettle();
    expect((settings.state as SettingsReady).locale, const Locale('ar'));

    await tester.tap(find.byKey(const ValueKey('settings-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-language-en')));
    await tester.pumpAndSettle();
    expect((settings.state as SettingsReady).locale, const Locale('en'));

    await tester.tap(find.byKey(const ValueKey('settings-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-language-device')));
    await tester.pumpAndSettle();
    expect((settings.state as SettingsReady).locale, isNull);
  });

  testWidgets('currency dialog lists supported currencies and updates code', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.byKey(const ValueKey('settings-currency')));
    await tester.pumpAndSettle();
    for (final code in ['EGP', 'SAR', 'USD', 'AED', 'KWD']) {
      expect(
        find.byKey(ValueKey('settings-currency-$code')),
        findsOneWidget,
        reason: code,
      );
    }
    expect(find.byIcon(Icons.check), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings-currency-KWD')));
    await tester.pumpAndSettle();

    expect(settings.state.currencyCode, 'KWD');
    expect(find.text('KWD'), findsOneWidget);
  });

  testWidgets('renders Arabic RTL at 320px with helper text and no overflow', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      locale: const Locale('ar'),
      size: const Size(320, 700),
    );

    expect(tester.takeException(), isNull);
    expect(
      Directionality.of(tester.element(find.byType(SettingsScreen))),
      TextDirection.rtl,
    );
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('المظهر'), findsOneWidget);
    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('العملة'), findsOneWidget);
    expect(find.text('حسب الجهاز'), findsOneWidget);
    expect(
      find.text(
        'تغيير العملة يؤثر فقط على المعاملات الجديدة وإجماليات لوحة الرئيسية. '
        'لا يتم تحويل المبالغ الحالية أو تغيير عملتها.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('settings-theme')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('النظام'), findsWidgets);
    expect(find.text('فاتح'), findsOneWidget);
    expect(find.text('داكن'), findsOneWidget);
  });
}
