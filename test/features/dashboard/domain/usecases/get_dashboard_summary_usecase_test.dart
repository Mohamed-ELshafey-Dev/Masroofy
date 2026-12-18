import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/dashboard/domain/usecases/get_dashboard_summary_usecase.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';

void main() {
  const useCase = GetDashboardSummaryUseCase();

  group('GetDashboardSummaryUseCase', () {
    test('returns zero totals and no recent rows for an empty list', () {
      final summary = useCase(transactions: const [], currencyCode: 'EGP');
      expect(summary.currencyCode, 'EGP');
      expect(summary.totalIncomeMinor, 0);
      expect(summary.totalExpenseMinor, 0);
      expect(summary.balanceMinor, 0);
      expect(summary.recentTransactions, isEmpty);
    });

    test('totals only include the active currency and never mix raw units', () {
      final transactions = [
        _entity(
          id: 1,
          amountMinor: 500000,
          currencyCode: 'EGP',
          type: TransactionType.income,
        ),
        _entity(
          id: 2,
          amountMinor: 100000,
          currencyCode: 'EGP',
          type: TransactionType.expense,
        ),
        _entity(
          id: 3,
          amountMinor: 999999,
          currencyCode: 'USD',
          type: TransactionType.income,
        ),
        _entity(
          id: 4,
          amountMinor: 12345,
          currencyCode: 'KWD',
          type: TransactionType.expense,
        ),
      ];

      final egp = useCase(transactions: transactions, currencyCode: 'EGP');
      expect(egp.totalIncomeMinor, 500000);
      expect(egp.totalExpenseMinor, 100000);
      expect(egp.balanceMinor, 400000);

      final usd = useCase(transactions: transactions, currencyCode: 'USD');
      expect(usd.totalIncomeMinor, 999999);
      expect(usd.totalExpenseMinor, 0);
      expect(usd.balanceMinor, 999999);

      final kwd = useCase(transactions: transactions, currencyCode: 'KWD');
      expect(kwd.totalIncomeMinor, 0);
      expect(kwd.totalExpenseMinor, 12345);
      expect(kwd.balanceMinor, -12345);
    });

    test('recent transactions keep all currencies and their own codes', () {
      final transactions = [
        _entity(id: 1, currencyCode: 'EGP'),
        _entity(id: 2, currencyCode: 'USD'),
        _entity(id: 3, currencyCode: 'KWD'),
        _entity(id: 4, currencyCode: 'SAR'),
        _entity(id: 5, currencyCode: 'AED'),
        _entity(id: 6, currencyCode: 'EGP'),
        _entity(id: 7, currencyCode: 'USD'),
      ];

      final summary = useCase(transactions: transactions, currencyCode: 'EGP');

      expect(summary.recentTransactions.map((t) => t.id), [1, 2, 3, 4, 5]);
      expect(
        summary.recentTransactions.map((t) => t.currencyCode),
        ['EGP', 'USD', 'KWD', 'SAR', 'AED'],
      );
    });

    test('active currency with no matching rows still keeps recent rows', () {
      final transactions = [
        _entity(id: 1, currencyCode: 'USD', amountMinor: 2500),
      ];

      final summary = useCase(transactions: transactions, currencyCode: 'EGP');

      expect(summary.totalIncomeMinor, 0);
      expect(summary.totalExpenseMinor, 0);
      expect(summary.balanceMinor, 0);
      expect(summary.recentTransactions.single.currencyCode, 'USD');
    });

    test('balance can be negative when expenses exceed income', () {
      final summary = useCase(
        transactions: [
          _entity(
            id: 1,
            amountMinor: 1000,
            type: TransactionType.income,
          ),
          _entity(
            id: 2,
            amountMinor: 2500,
            type: TransactionType.expense,
          ),
        ],
        currencyCode: 'EGP',
      );

      expect(summary.balanceMinor, -1500);
    });
  });
}

TransactionEntity _entity({
  required int id,
  int amountMinor = 1000,
  String currencyCode = 'EGP',
  TransactionType type = TransactionType.expense,
}) {
  return TransactionEntity(
    id: id,
    amountMinor: amountMinor,
    currencyCode: currencyCode,
    category: '🍔 Food & Drinks',
    type: type,
    date: DateTime(2026, 8, 25),
  );
}
