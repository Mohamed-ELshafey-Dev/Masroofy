import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/theme/app_theme.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/shell/presentation/pages/app_shell.dart';
import 'package:masroofy/l10n/app_localizations.dart';

import '../../../../helpers/fake_transaction_repository.dart';
import '../../../../helpers/test_di.dart';

void main() {
  late FakeTransactionRepository repository;

  setUp(() {
    repository = FakeTransactionRepository();
    addTearDown(repository.dispose);
    configureTestDependencies(repository: repository);
  });

  tearDown(resetTestDependencies);

  Future<void> pumpShell(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = const Size(390, 844),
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
        home: const AppShell(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('includes all five destinations with a 56px bar', (
    tester,
  ) async {
    await pumpShell(tester);

    for (final label in [
      'Dashboard',
      'Transactions',
      'Quick Add',
      'Analytics',
      'Settings',
    ]) {
      expect(
        find.text(label),
        findsWidgets,
        reason: '$label tab label should exist',
      );
    }
    for (var i = 0; i < 5; i++) {
      final size = tester.getSize(find.byKey(ValueKey('shell-tab-$i')));
      expect(size.height, 56);
      expect(size.width, greaterThanOrEqualTo(44));
    }
  });

  testWidgets('switches tabs and updates selection semantics', (tester) async {
    await pumpShell(tester);

    expect(find.text('Coming soon'), findsOneWidget);
    expect(find.text('Analytics'), findsOneWidget); // tab label only
    expect(
      tester.getSemantics(find.byKey(const ValueKey('shell-tab-0'))),
      isSemantics(
        label: 'Dashboard',
        isButton: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );

    await tester.tap(find.byKey(const ValueKey('shell-tab-3')));
    await tester.pumpAndSettle();

    expect(find.text('Analytics'), findsWidgets);
    expect(find.text('Coming soon'), findsOneWidget);
    expect(
      tester.getSemantics(find.byKey(const ValueKey('shell-tab-3'))),
      isSemantics(label: 'Analytics', isSelected: true),
    );
  });

  testWidgets('Quick Add pushes a route and keeps the selected tab', (
    tester,
  ) async {
    repository.initialWatchEvents = [const Success(<TransactionEntity>[])];
    await pumpShell(tester);

    await tester.tap(find.byKey(const ValueKey('shell-tab-1')));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byKey(const ValueKey('shell-tab-1'))),
      isSemantics(label: 'Transactions', isSelected: true),
    );

    await tester.tap(find.byKey(const ValueKey('shell-tab-2')));
    await tester.pumpAndSettle();

    expect(find.text('Add Transaction'), findsWidgets);
    expect(find.text('Coming soon'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Transactions'), findsWidgets);
    expect(
      tester.getSemantics(find.byKey(const ValueKey('shell-tab-1'))),
      isSemantics(label: 'Transactions', isSelected: true),
    );
  });

  testWidgets('renders Arabic tab labels in RTL without overflow', (
    tester,
  ) async {
    await pumpShell(tester, locale: const Locale('ar'), size: const Size(320, 640));

    expect(tester.takeException(), isNull);
    expect(
      Directionality.of(tester.element(find.byType(AppShell))),
      TextDirection.rtl,
    );
    expect(find.text('الرئيسية'), findsWidgets);
    expect(find.text('إضافة سريعة'), findsOneWidget);
    expect(find.text('الإعدادات'), findsWidgets);
  });
}
