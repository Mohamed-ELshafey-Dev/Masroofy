import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/theme/app_color_tokens.dart';
import 'package:masroofy/core/theme/app_theme.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/analytics/presentation/pages/analytics_screen.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';

import '../../../../helpers/analytics_screen_test_helpers.dart' as helpers;
import '../../../../helpers/fake_transaction_repository.dart';

final _arabicIndicDigits = RegExp(r'[٠-٩۰-۹]');

void main() {
  late helpers.AnalyticsScreenHarness harness;
  late FakeTransactionRepository repository;

  setUp(() {
    harness = helpers.AnalyticsScreenHarness()..setUp();
    repository = harness.repository;
  });

  tearDown(() => harness.tearDown());

  List<TransactionEntity> sampleTransactions() => [
    helpers.analyticsScreenEntity(
      id: 1,
      date: DateTime(2026, 8, 5),
      amountMinor: 500000,
      type: TransactionType.income,
    ),
    helpers.analyticsScreenEntity(
      id: 2,
      date: DateTime(2026, 8, 6),
      amountMinor: 123450,
      category: '🍔 Food & Drinks',
    ),
    helpers.analyticsScreenEntity(
      id: 3,
      date: DateTime(2026, 8, 7),
      amountMinor: 50000,
      category: '🚗 Transport',
    ),
  ];

  void expectNoArabicIndicDigits(WidgetTester tester) {
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      final data = text.data;
      if (data == null) continue;
      expect(
        _arabicIndicDigits.hasMatch(data),
        isFalse,
        reason: 'Expected Western digits only, found: $data',
      );
    }
  }

  testWidgets('Arabic is RTL with localized categories and Western digits', (
    tester,
  ) async {
    await harness.pumpScreen(tester, locale: const Locale('ar'));
    repository.emit(Success(sampleTransactions()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final screen = find.byType(AnalyticsScreen);
    expect(Directionality.of(tester.element(screen)), TextDirection.rtl);
    expect(find.text('التحليلات والمصروفات'), findsOneWidget);
    expect(find.text('الفترة المالية الحالية'), findsOneWidget);
    expect(find.text('المقارنة الشهرية'), findsOneWidget);
    expect(find.text('مقارنة التدفق المالي لآخر 4 أشهر'), findsOneWidget);
    expect(find.text('الدخل الشهري'), findsOneWidget);
    expect(find.text('المصروفات'), findsOneWidget);
    expect(find.text('حسب الفئة'), findsOneWidget);
    expect(find.text('إجمالي الدخل'), findsOneWidget);
    expect(find.text('إجمالي المصروفات'), findsOneWidget);
    expect(find.text('🍔 أكل ومشروبات'), findsOneWidget);
    expect(find.text('🚗 مواصلات'), findsOneWidget);
    expect(find.text('71%'), findsOneWidget);

    final monthText = tester
        .widget<Text>(find.byKey(const ValueKey('analytics-month-label')))
        .data!;
    expect(monthText, contains('2026'));
    expect(_arabicIndicDigits.hasMatch(monthText), isFalse);

    final previousIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const ValueKey('analytics-previous-month')),
        matching: find.byType(Icon),
      ),
    );
    final nextIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const ValueKey('analytics-next-month')),
        matching: find.byType(Icon),
      ),
    );
    expect(previousIcon.icon, Icons.arrow_forward_ios);
    expect(nextIcon.icon, Icons.arrow_back_ios_new);
    expectNoArabicIndicDigits(tester);
  });

  testWidgets('ar_EG month formatting keeps Western digits', (tester) async {
    await harness.pumpScreen(tester, locale: const Locale('ar', 'EG'));
    repository.emit(Success(sampleTransactions()));
    await tester.pumpAndSettle();

    final monthText = tester
        .widget<Text>(find.byKey(const ValueKey('analytics-month-label')))
        .data!;
    expect(monthText, contains('2026'));
    expect(_arabicIndicDigits.hasMatch(monthText), isFalse);
    expect(find.text('المقارنة الشهرية'), findsOneWidget);
    expectNoArabicIndicDigits(tester);
  });

  testWidgets('dark theme renders at 360px without overflow', (tester) async {
    await harness.pumpScreen(
      tester,
      locale: const Locale('ar'),
      theme: AppTheme.dark,
      size: const Size(360, 800),
    );
    repository.emit(
      Success([
        helpers.analyticsScreenEntity(
          id: 1,
          date: DateTime(2026, 8, 5),
          amountMinor: 123456789012,
          type: TransactionType.income,
        ),
        helpers.analyticsScreenEntity(
          id: 2,
          date: DateTime(2026, 8, 6),
          amountMinor: 98765432109,
          category: '📱 Bills & Subscriptions',
        ),
        helpers.analyticsScreenEntity(
          id: 3,
          date: DateTime(2026, 8, 7),
          amountMinor: 45678901234,
          category: '🏠 Rent & Housing',
        ),
        helpers.analyticsScreenEntity(
          id: 4,
          date: DateTime(2026, 8, 8),
          amountMinor: 1234567890,
          category: '🍔 Food & Drinks',
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final context = tester.element(find.byType(AnalyticsScreen));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox &&
            widget.color == AppColorTokens.standard.surfaceTile1,
      ),
      findsWidgets,
    );
    expect(find.byType(PieChart), findsOneWidget);

    await tester.drag(
      find.byKey(const ValueKey('analytics-loaded-scroll')),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
