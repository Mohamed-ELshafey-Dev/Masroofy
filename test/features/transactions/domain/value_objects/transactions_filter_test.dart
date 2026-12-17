import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/domain/value_objects/transactions_filter.dart';

void main() {
  group('TransactionsFilter', () {
    test('empty filter is inactive', () {
      expect(TransactionsFilter.none.isActive, isFalse);
      expect(const TransactionsFilter(query: '   ').isActive, isFalse);
    });

    test('is active when type or non-blank query is set', () {
      expect(
        const TransactionsFilter(type: TransactionType.expense).isActive,
        isTrue,
      );
      expect(const TransactionsFilter(query: 'food').isActive, isTrue);
    });

    test('equality ignores query case and outer whitespace', () {
      expect(
        const TransactionsFilter(query: ' Food '),
        const TransactionsFilter(query: 'food'),
      );
      expect(
        const TransactionsFilter(type: TransactionType.expense, query: 'x'),
        isNot(const TransactionsFilter(type: TransactionType.income, query: 'x')),
      );
    });

    test('copyWith updates fields and can clear them', () {
      const filter = TransactionsFilter(
        type: TransactionType.expense,
        query: 'food',
      );
      expect(
        filter.copyWith(type: TransactionType.income),
        const TransactionsFilter(
          type: TransactionType.income,
          query: 'food',
        ),
      );
      expect(filter.copyWith(clearType: true), const TransactionsFilter(query: 'food'));
      expect(
        filter.copyWith(clearQuery: true),
        const TransactionsFilter(type: TransactionType.expense),
      );
    });
  });
}
