import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/usecases/delete_transaction_usecase.dart';
import 'package:masroofy/features/transactions/domain/usecases/filter_transactions_usecase.dart';
import 'package:masroofy/features/transactions/domain/usecases/watch_transactions_usecase.dart';
import 'package:masroofy/features/transactions/presentation/cubit/transactions_cubit.dart';

import 'fake_transaction_repository.dart';

/// Shared setup for transaction cubit test files.
class TransactionsCubitHarness {
  TransactionsCubitHarness() {
    addTearDown(repository.dispose);
  }

  final FakeTransactionRepository repository = FakeTransactionRepository();
  late final WatchTransactionsUseCase watchTransactions =
      WatchTransactionsUseCase(repository);
  late final DeleteTransactionUseCase deleteTransaction =
      DeleteTransactionUseCase(repository);
  late final FilterTransactionsUseCase filterTransactions =
      const FilterTransactionsUseCase();

  TransactionsCubit buildCubit() => TransactionsCubit(
    watchTransactions,
    deleteTransaction,
    filterTransactions,
  );
}

Future<void> flushCubitEvents() =>
    Future<void>.delayed(const Duration(milliseconds: 10));

TransactionEntity cubitTestEntity({
  int id = 1,
  int amountMinor = 5000,
  String? description,
  String category = 'Food',
  TransactionType type = TransactionType.expense,
}) {
  return TransactionEntity(
    id: id,
    amountMinor: amountMinor,
    currencyCode: 'EGP',
    description: description,
    category: category,
    type: type,
    date: DateTime(2026, 8, 25),
  );
}
