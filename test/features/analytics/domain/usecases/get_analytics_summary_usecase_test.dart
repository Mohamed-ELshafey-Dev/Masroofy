import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/analytics/domain/usecases/get_analytics_summary_usecase.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';

void main() {
  const useCase = GetAnalyticsSummaryUseCase();

  group('GetAnalyticsSummaryUseCase', () {
    test('returns zero-filled months and no categories for an empty list', () {
      final summary = useCase(
        transactions: const [],
        currencyCode: 'EGP',
        selectedMonth: DateTime(2026, 9, 15),
      );

      expect(summary.currencyCode, 'EGP');
      expect(summary.selectedMonth, DateTime(2026, 9));
      expect(summary.monthlyTotals.map((m) => m.month), [
        DateTime(2026, 6),
        DateTime(2026, 7),
        DateTime(2026, 8),
        DateTime(2026, 9),
      ]);
      expect(
        summary.monthlyTotals.every(
          (month) => month.incomeMinor == 0 && month.expenseMinor == 0,
        ),
        isTrue,
      );
      expect(summary.categoryTotals, isEmpty);
    });

    test('totals only the active currency and never mixes currencies', () {
      final summary = useCase(
        transactions: [
          _entity(
            id: 1,
            date: DateTime(2026, 1, 10),
            amountMinor: 5000,
            type: TransactionType.income,
          ),
          _entity(
            id: 2,
            date: DateTime(2026, 1, 11),
            amountMinor: 2000,
            category: 'Food',
          ),
          _entity(
            id: 3,
            date: DateTime(2026, 1, 12),
            amountMinor: 99999,
            currencyCode: 'USD',
            type: TransactionType.income,
          ),
          _entity(
            id: 4,
            date: DateTime(2026, 1, 13),
            amountMinor: 88888,
            currencyCode: 'USD',
            category: 'Bills',
          ),
        ],
        currencyCode: 'EGP',
        selectedMonth: DateTime(2026, 1),
      );

      final january = summary.monthlyTotals.last;
      expect(january.incomeMinor, 5000);
      expect(january.expenseMinor, 2000);
      expect(summary.categoryTotals.map((c) => c.category), ['Food']);
      expect(summary.categoryTotals.single.amountMinor, 2000);
    });

    test('includes the first and last moment of the selected month', () {
      final summary = useCase(
        transactions: [
          _entity(
            id: 1,
            date: DateTime(2026, 8, 1),
            amountMinor: 1000,
            type: TransactionType.income,
          ),
          _entity(
            id: 2,
            date: DateTime(2026, 8, 31, 23, 59, 59, 999, 999),
            amountMinor: 2500,
            category: 'Food',
          ),
          _entity(
            id: 3,
            date: DateTime(2026, 7, 31, 23, 59, 59, 999, 999),
            amountMinor: 700,
            category: 'Food',
          ),
          _entity(id: 4, date: DateTime(2026, 9, 1), amountMinor: 900),
        ],
        currencyCode: 'EGP',
        selectedMonth: DateTime(2026, 8),
      );

      final august = summary.monthlyTotals.last;
      expect(august.month, DateTime(2026, 8));
      expect(august.incomeMinor, 1000);
      expect(august.expenseMinor, 2500);
      expect(summary.categoryTotals.map((c) => c.category), ['Food']);
      expect(summary.categoryTotals.single.amountMinor, 2500);
    });

    test('crosses the year boundary oldest first', () {
      final summary = useCase(
        transactions: [
          _entity(
            id: 1,
            date: DateTime(2025, 11, 15),
            amountMinor: 1100,
            type: TransactionType.income,
          ),
          _entity(
            id: 2,
            date: DateTime(2025, 12, 15),
            amountMinor: 1200,
            type: TransactionType.income,
          ),
          _entity(
            id: 3,
            date: DateTime(2026, 1, 15),
            amountMinor: 1300,
            type: TransactionType.income,
          ),
          _entity(
            id: 4,
            date: DateTime(2026, 2, 15),
            amountMinor: 1400,
            type: TransactionType.income,
          ),
        ],
        currencyCode: 'EGP',
        selectedMonth: DateTime(2026, 2),
      );

      expect(summary.monthlyTotals.map((m) => m.month), [
        DateTime(2025, 11),
        DateTime(2025, 12),
        DateTime(2026, 1),
        DateTime(2026, 2),
      ]);
      expect(summary.monthlyTotals.map((m) => m.incomeMinor), [
        1100,
        1200,
        1300,
        1400,
      ]);
    });

    test('excludes a transaction five months before the selected month', () {
      final summary = useCase(
        transactions: [
          _entity(
            id: 1,
            date: DateTime(2026, 1, 15),
            amountMinor: 5000,
            category: 'Food',
          ),
        ],
        currencyCode: 'EGP',
        selectedMonth: DateTime(2026, 6),
      );

      expect(summary.monthlyTotals.map((m) => m.month), [
        DateTime(2026, 3),
        DateTime(2026, 4),
        DateTime(2026, 5),
        DateTime(2026, 6),
      ]);
      expect(
        summary.monthlyTotals.every(
          (month) => month.incomeMinor == 0 && month.expenseMinor == 0,
        ),
        isTrue,
      );
      expect(summary.categoryTotals, isEmpty);
    });

    test('zero-fills months without data inside the window', () {
      final summary = useCase(
        transactions: [
          _entity(
            id: 1,
            date: DateTime(2026, 1, 5),
            amountMinor: 1000,
            type: TransactionType.income,
          ),
          _entity(
            id: 2,
            date: DateTime(2026, 4, 5),
            amountMinor: 400,
            category: 'Food',
          ),
        ],
        currencyCode: 'EGP',
        selectedMonth: DateTime(2026, 4),
      );

      expect(summary.monthlyTotals.map((m) => m.incomeMinor), [1000, 0, 0, 0]);
      expect(summary.monthlyTotals.map((m) => m.expenseMinor), [0, 0, 0, 400]);
    });

    test('orders categories largest first with ties by category name', () {
      final summary = useCase(
        transactions: [
          _entity(id: 1, category: 'Food', amountMinor: 5000),
          _entity(id: 2, category: 'Transport', amountMinor: 7000),
          _entity(id: 3, category: 'Gifts', amountMinor: 5000),
          _entity(id: 4, category: 'Bills', amountMinor: 7000),
        ],
        currencyCode: 'EGP',
        selectedMonth: DateTime(2026, 8),
      );

      expect(summary.categoryTotals.map((c) => c.category), [
        'Bills',
        'Transport',
        'Food',
        'Gifts',
      ]);
      expect(summary.categoryTotals.map((c) => c.amountMinor), [
        7000,
        7000,
        5000,
        5000,
      ]);
    });

    test(
      'categories include only selected-month expenses in active currency',
      () {
        final summary = useCase(
          transactions: [
            _entity(
              id: 1,
              category: 'Salary',
              amountMinor: 9000,
              type: TransactionType.income,
            ),
            _entity(
              id: 2,
              date: DateTime(2026, 7, 15),
              category: 'Food',
              amountMinor: 3000,
            ),
            _entity(
              id: 3,
              category: 'Food',
              amountMinor: 4000,
              currencyCode: 'USD',
            ),
            _entity(id: 4, category: 'Transport', amountMinor: 2000),
          ],
          currencyCode: 'EGP',
          selectedMonth: DateTime(2026, 8),
        );

        expect(summary.categoryTotals.map((c) => c.category), ['Transport']);
        expect(summary.categoryTotals.single.amountMinor, 2000);
      },
    );
  });
}

TransactionEntity _entity({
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
    date: date ?? DateTime(2026, 8, 15),
  );
}
