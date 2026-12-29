import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/analytics/presentation/widgets/analytics_title.dart';
import 'package:masroofy/features/analytics/presentation/widgets/monthly_comparison_legend.dart';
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

  void expectAppBarTitle() {
    expect(find.byType(AppBar), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(AnalyticsTitle),
      ),
      findsOneWidget,
    );
    expect(find.byType(AnalyticsTitle), findsOneWidget);
  }

  Future<void> emitLoadedAugust() async {
    repository.emit(
      Success([
        helpers.analyticsScreenEntity(
          id: 1,
          date: DateTime(2026, 7, 5),
          amountMinor: 200000,
          type: TransactionType.income,
        ),
        helpers.analyticsScreenEntity(
          id: 2,
          date: DateTime(2026, 8, 5),
          amountMinor: 500000,
          type: TransactionType.income,
        ),
        helpers.analyticsScreenEntity(
          id: 3,
          date: DateTime(2026, 8, 6),
          amountMinor: 123450,
          category: 'Food',
        ),
        helpers.analyticsScreenEntity(
          id: 4,
          date: DateTime(2026, 8, 7),
          amountMinor: 50000,
          category: 'Transport',
        ),
        helpers.analyticsScreenEntity(
          id: 5,
          date: DateTime(2026, 8, 8),
          amountMinor: 99999,
          currencyCode: 'USD',
          category: 'Gifts',
        ),
      ]),
    );
  }

  testWidgets('loaded shows header, bars, donut, and every category', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expectAppBarTitle();

    await emitLoadedAugust();
    await tester.pumpAndSettle();

    expectAppBarTitle();
    expect(find.text('Analytics & Expenses'), findsOneWidget);
    expect(find.text('August 2026'), findsOneWidget);
    expect(find.text('Current financial period'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('analytics-total-income')),
        matching: find.text('5,000.00 EGP'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('analytics-total-expense')),
        matching: find.text('1,734.50 EGP'),
      ),
      findsOneWidget,
    );
    expect(find.text('Monthly comparison'), findsOneWidget);
    expect(
      find.text('Financial flow comparison for the last 4 months'),
      findsOneWidget,
    );
    expect(find.text('By category'), findsOneWidget);
    expect(find.text('Monthly income'), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
    expect(find.byType(PieChart), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('analytics-donut')),
        matching: find.text('1,734.50 EGP'),
      ),
      findsOneWidget,
    );
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('1,234.50 EGP'), findsOneWidget);
    expect(find.text('71%'), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);
    expect(find.text('500.00 EGP'), findsOneWidget);
    expect(find.text('29%'), findsOneWidget);
    expect(find.text('Gifts'), findsNothing);

    final chart = tester.widget<BarChart>(find.byType(BarChart));
    expect(chart.data.barGroups, hasLength(4));
    expect(chart.data.barGroups.last.barRods.first.toY, 500000);

    final barSemantics = tester.getSemantics(
      find.byKey(const ValueKey('analytics-monthly-chart')),
    );
    expect(
      barSemantics.label,
      contains('August: income 5,000.00 EGP, expense 1,734.50 EGP'),
    );
    final donutSemantics = tester.getSemantics(
      find.byKey(const ValueKey('analytics-donut')),
    );
    expect(donutSemantics.label, contains('Total spending 1,734.50 EGP'));
    expect(donutSemantics.label, contains('Food: 1,234.50 EGP, 71%'));
  });

  testWidgets('monthly comparison tooltip shows month, series, and amount', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    await emitLoadedAugust();
    await tester.pumpAndSettle();

    final chart = tester.widget<BarChart>(find.byType(BarChart));
    final data = chart.data;
    final touch = data.barTouchData;
    final tooltip = touch.touchTooltipData;
    final scheme = Theme.of(tester.element(find.byType(BarChart))).colorScheme;
    final group = data.barGroups.last;
    final groupIndex = data.barGroups.length - 1;

    expect(touch.enabled, isTrue);
    expect(touch.handleBuiltInTouches, isTrue);
    expect(tooltip.fitInsideHorizontally, isTrue);
    expect(tooltip.fitInsideVertically, isTrue);
    expect(tooltip.getTooltipColor(group), scheme.inverseSurface);
    expect(group.barRods[0].color, scheme.primary);
    expect(group.barRods[1].color, scheme.onSurfaceVariant);

    final legend = find.byType(MonthlyComparisonLegend);
    final legendDots = tester
        .widgetList<Container>(
          find.descendant(of: legend, matching: find.byType(Container)),
        )
        .toList();
    expect(legendDots, hasLength(2));
    final incomeDot = legendDots[0].decoration! as BoxDecoration;
    final expenseDot = legendDots[1].decoration! as BoxDecoration;
    expect(incomeDot.color, scheme.primary);
    expect(expenseDot.color, scheme.onSurfaceVariant);
    expect(incomeDot.border, isNull);
    expect(expenseDot.border, isNull);

    final income = tooltip.getTooltipItem(
      group,
      groupIndex,
      group.barRods[0],
      0,
    );
    expect(income, isNotNull);
    expect(income!.text, 'August 2026\nMonthly income\n5,000.00 EGP');
    expect(income.textStyle.color, scheme.onInverseSurface);
    expect(income.textDirection, TextDirection.ltr);

    final expense = tooltip.getTooltipItem(
      group,
      groupIndex,
      group.barRods[1],
      1,
    );
    expect(expense, isNotNull);
    expect(expense!.text, 'August 2026\nExpenses\n1,734.50 EGP');
    expect(expense.textStyle.color, scheme.onInverseSurface);
  });

  testWidgets('category amount and percent align to card end edge', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    await emitLoadedAugust();
    await tester.pumpAndSettle();

    final row = find.byKey(const ValueKey('analytics-category-row-0'));
    final card = find.descendant(of: row, matching: find.byType(Card));
    final amount = find.descendant(
      of: row,
      matching: find.text('1,234.50 EGP'),
    );
    final percent = find.descendant(of: row, matching: find.text('71%'));
    final cardRect = tester.getRect(card);
    final amountRect = tester.getRect(amount);
    final percentRect = tester.getRect(percent);
    final endEdge = cardRect.right - 16;

    expect(amountRect.right, moreOrLessEquals(endEdge, epsilon: 0.5));
    expect(percentRect.right, moreOrLessEquals(endEdge, epsilon: 0.5));
    expect(amountRect.right, moreOrLessEquals(percentRect.right, epsilon: 0.5));
  });

  testWidgets('empty transaction list shows whole-screen empty state', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    repository.emit(const Success(<TransactionEntity>[]));
    await tester.pumpAndSettle();

    expectAppBarTitle();
    expect(find.text('No transactions yet'), findsOneWidget);
    expect(find.byKey(const ValueKey('analytics-month-label')), findsNothing);
    expect(find.byType(BarChart), findsNothing);
  });

  testWidgets('empty month stays loaded with selector and section messages', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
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

    expect(find.text('August 2026'), findsOneWidget);
    expect(find.text('No data in these months'), findsOneWidget);
    expect(find.text('No expenses in this month'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('analytics-total-income')),
        matching: find.text('0.00 EGP'),
      ),
      findsOneWidget,
    );
    expect(find.byType(BarChart), findsNothing);

    repository.emit(
      Success([
        helpers.analyticsScreenEntity(
          id: 2,
          date: DateTime(2026, 7, 5),
          amountMinor: 1000,
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('August 2026'), findsOneWidget);
    expect(find.text('No data in these months'), findsNothing);
    expect(find.text('No expenses in this month'), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
  });

  testWidgets('error localizes failure and retry keeps the selected month', (
    tester,
  ) async {
    await harness.pumpScreen(tester);
    await emitLoadedAugust();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('analytics-previous-month')));
    await tester.pumpAndSettle();
    expect(find.text('July 2026'), findsOneWidget);

    repository.emit(const Failed(DatabaseFailure('db down')));
    await tester.pumpAndSettle();
    expectAppBarTitle();
    expect(
      find.text("Couldn't complete that. Please try again."),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('analytics-retry')));
    await tester.pump();
    expect(repository.watchCallCount, 2);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expectAppBarTitle();

    repository.emit(
      Success([
        helpers.analyticsScreenEntity(
          id: 9,
          date: DateTime(2026, 7, 5),
          amountMinor: 2000,
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('July 2026'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('analytics-total-expense')),
        matching: find.text('20.00 EGP'),
      ),
      findsOneWidget,
    );
  });
}
