import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/analytics/presentation/widgets/analytics_month_selector.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';

import '../../../../helpers/analytics_screen_test_helpers.dart' as helpers;
import '../../../../helpers/fake_transaction_repository.dart';

void main() {
  late helpers.AnalyticsScreenHarness harness;
  late FakeTransactionRepository repository;

  setUp(() {
    harness = helpers.AnalyticsScreenHarness()..setUp();
    repository = harness.repository;
  });

  tearDown(() => harness.tearDown());

  testWidgets('Arabic empty state stays RTL and localized', (tester) async {
    await harness.pumpScreen(tester, locale: const Locale('ar'));
    repository.emit(const Success(<TransactionEntity>[]));
    await tester.pumpAndSettle();

    expect(find.text('التحليلات والمصروفات'), findsOneWidget);
    expect(find.text('لا توجد معاملات بعد'), findsOneWidget);
    expect(find.byKey(const ValueKey('analytics-month-label')), findsNothing);
  });

  testWidgets('Arabic empty month keeps the selector and section messages', (
    tester,
  ) async {
    await harness.pumpScreen(tester, locale: const Locale('ar'));
    repository.emit(
      Success([
        helpers.analyticsScreenEntity(
          id: 1,
          date: DateTime(2026, 1, 5),
          amountMinor: 1000,
          type: TransactionType.income,
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('التحليلات والمصروفات'), findsOneWidget);
    expect(find.text('أغسطس 2026'), findsOneWidget);
    expect(find.text('لا توجد بيانات في هذه الأشهر'), findsOneWidget);
    expect(find.text('لا توجد مصروفات في هذا الشهر'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('analytics-total-income')),
        matching: find.text('0.00 EGP'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('analytics-previous-month')),
      findsOneWidget,
    );
  });

  testWidgets(
    'Arabic monthly comparison tooltip is localized with Western digits',
    (tester) async {
      await harness.pumpScreen(tester, locale: const Locale('ar'));
      repository.emit(
        Success([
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
          ),
        ]),
      );
      await tester.pumpAndSettle();

      final chart = tester.widget<BarChart>(find.byType(BarChart));
      final data = chart.data;
      final touch = data.barTouchData;
      final tooltip = touch.touchTooltipData;
      final scheme = Theme.of(
        tester.element(find.byType(BarChart)),
      ).colorScheme;
      final group = data.barGroups.last;
      final groupIndex = data.barGroups.length - 1;

      expect(touch.enabled, isTrue);
      expect(tooltip.fitInsideHorizontally, isTrue);
      expect(tooltip.fitInsideVertically, isTrue);
      expect(tooltip.getTooltipColor(group), scheme.inverseSurface);

      final income = tooltip.getTooltipItem(
        group,
        groupIndex,
        group.barRods[0],
        0,
      );
      expect(income, isNotNull);
      expect(income!.text, 'أغسطس 2026\nالدخل الشهري\n5,000.00 EGP');
      expect(income.textStyle.color, scheme.onInverseSurface);
      expect(income.textDirection, TextDirection.rtl);
      expect(RegExp(r'[٠-٩۰-۹]').hasMatch(income.text), isFalse);

      final expense = tooltip.getTooltipItem(
        group,
        groupIndex,
        group.barRods[1],
        1,
      );
      expect(expense, isNotNull);
      expect(expense!.text, 'أغسطس 2026\nالمصروفات\n1,234.50 EGP');
      expect(expense.textStyle.color, scheme.onInverseSurface);
      expect(RegExp(r'[٠-٩۰-۹]').hasMatch(expense.text), isFalse);
    },
  );

  testWidgets('Arabic category amount and percent align to card end edge', (
    tester,
  ) async {
    await harness.pumpScreen(tester, locale: const Locale('ar'));
    repository.emit(
      Success([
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
        ),
        helpers.analyticsScreenEntity(
          id: 3,
          date: DateTime(2026, 8, 7),
          amountMinor: 50000,
          category: 'Transport',
        ),
      ]),
    );
    await tester.pumpAndSettle();

    final row = find.byKey(const ValueKey('analytics-category-row-0'));
    final card = find.descendant(of: row, matching: find.byType(Card));
    final amount = find.descendant(
      of: row,
      matching: find.text('1,234.50 EGP'),
    );
    final percent = find.descendant(of: row, matching: find.text('71%'));
    expect(Directionality.of(tester.element(row)), TextDirection.rtl);
    final cardRect = tester.getRect(card);
    final amountRect = tester.getRect(amount);
    final percentRect = tester.getRect(percent);
    final endEdge = cardRect.left + 16;

    expect(amountRect.left, moreOrLessEquals(endEdge, epsilon: 0.5));
    expect(percentRect.left, moreOrLessEquals(endEdge, epsilon: 0.5));
    expect(amountRect.left, moreOrLessEquals(percentRect.left, epsilon: 0.5));
  });

  testWidgets('Arabic error shows localized failure and retry reloads', (
    tester,
  ) async {
    await harness.pumpScreen(tester, locale: const Locale('ar'));
    repository.emit(const Failed(DatabaseFailure('db down')));
    await tester.pumpAndSettle();

    expect(
      find.text('تعذّر إتمام العملية. يرجى المحاولة مرة أخرى.'),
      findsOneWidget,
    );
    expect(find.text('إعادة المحاولة'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('analytics-retry')));
    await tester.pump();
    expect(repository.watchCallCount, 2);

    repository.emit(
      Success([
        helpers.analyticsScreenEntity(
          id: 2,
          date: DateTime(2026, 8, 5),
          amountMinor: 4000,
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('أغسطس 2026'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('analytics-total-expense')),
        matching: find.text('40.00 EGP'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Arabic current-period caption shows only for current month', (
    tester,
  ) async {
    await harness.pumpScreen(tester, locale: const Locale('ar'));
    repository.emit(
      Success([
        helpers.analyticsScreenEntity(
          id: 1,
          date: DateTime(2026, 8, 5),
          amountMinor: 100000,
          type: TransactionType.income,
        ),
      ]),
    );
    await tester.pumpAndSettle();

    final selector = find.byType(AnalyticsMonthSelector);
    final caption = find.byKey(
      const ValueKey('analytics-current-period-caption'),
    );
    final previous = find.byKey(const ValueKey('analytics-previous-month'));
    final next = find.byKey(const ValueKey('analytics-next-month'));
    final height = tester.getSize(selector).height;

    expect(find.text('أغسطس 2026'), findsOneWidget);
    expect(find.text('الفترة المالية الحالية'), findsOneWidget);
    expect(tester.widget<Visibility>(caption).visible, isTrue);

    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(find.text('يوليو 2026'), findsOneWidget);
    expect(tester.widget<Visibility>(caption).visible, isFalse);
    expect(find.text('الفترة المالية الحالية').hitTestable(), findsNothing);
    expect(tester.getSize(selector).height, height);

    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('أغسطس 2026'), findsOneWidget);
    expect(tester.widget<Visibility>(caption).visible, isTrue);
    expect(tester.getSize(selector).height, height);
  });

  testWidgets(
    'Arabic month navigation keeps RTL and disables next at current',
    (tester) async {
      await harness.pumpScreen(tester, locale: const Locale('ar'));
      repository.emit(
        Success([
          helpers.analyticsScreenEntity(
            id: 1,
            date: DateTime(2026, 7, 5),
            amountMinor: 2000,
            type: TransactionType.income,
          ),
        ]),
      );
      await tester.pumpAndSettle();

      final previous = find.byKey(const ValueKey('analytics-previous-month'));
      final next = find.byKey(const ValueKey('analytics-next-month'));
      expect(find.text('أغسطس 2026'), findsOneWidget);
      expect(tester.widget<IconButton>(next).onPressed, isNull);

      await tester.tap(previous);
      await tester.pumpAndSettle();
      expect(find.text('يوليو 2026'), findsOneWidget);
      expect(tester.widget<IconButton>(next).onPressed, isNotNull);

      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('أغسطس 2026'), findsOneWidget);
      expect(tester.widget<IconButton>(next).onPressed, isNull);
    },
  );
}
