import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/usecases/filter_transactions_usecase.dart';
import 'package:masroofy/features/transactions/domain/value_objects/transactions_filter.dart';

void main() {
  const useCase = FilterTransactionsUseCase();

  final transactions = [
    _entity(
      id: 1,
      description: 'Lunch with team',
      category: '🍔 Food & Drinks',
      type: TransactionType.expense,
    ),
    _entity(
      id: 2,
      description: 'Monthly salary',
      category: '💰 Salary',
      type: TransactionType.income,
    ),
    _entity(
      id: 3,
      description: null,
      category: '🚗 Transport',
      type: TransactionType.expense,
    ),
  ];

  group('FilterTransactionsUseCase', () {
    test('returns every transaction for an empty filter', () {
      final result = useCase(transactions, TransactionsFilter.none);
      expect(result.map((t) => t.id), [1, 2, 3]);
    });

    test('filters by transaction type', () {
      final result = useCase(
        transactions,
        const TransactionsFilter(type: TransactionType.income),
      );
      expect(result.map((t) => t.id), [2]);
    });

    test('matches description case-insensitively and trimmed', () {
      final result = useCase(
        transactions,
        const TransactionsFilter(query: '  LUNCH '),
      );
      expect(result.map((t) => t.id), [1]);
    });

    test('matches category case-insensitively', () {
      final result = useCase(
        transactions,
        const TransactionsFilter(query: 'transport'),
      );
      expect(result.map((t) => t.id), [3]);
    });

    test('combines type and query', () {
      final result = useCase(
        transactions,
        const TransactionsFilter(
          type: TransactionType.expense,
          query: 'food',
        ),
      );
      expect(result.map((t) => t.id), [1]);
      expect(
        useCase(
          transactions,
          const TransactionsFilter(
            type: TransactionType.income,
            query: 'food',
          ),
        ),
        isEmpty,
      );
    });

    test('returns an empty list when nothing matches', () {
      expect(
        useCase(transactions, const TransactionsFilter(query: 'xyz')),
        isEmpty,
      );
    });

    test('does not mutate the input list', () {
      final input = List<TransactionEntity>.from(transactions);
      useCase(input, const TransactionsFilter(type: TransactionType.income));
      expect(input.map((t) => t.id), [1, 2, 3]);
    });
  });
}

TransactionEntity _entity({
  required int id,
  String? description,
  required String category,
  required TransactionType type,
}) {
  return TransactionEntity(
    id: id,
    amountMinor: 1000,
    currencyCode: 'EGP',
    description: description,
    category: category,
    type: type,
    date: DateTime(2026, 8, 25),
  );
}
