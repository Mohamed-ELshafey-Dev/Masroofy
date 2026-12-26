import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/analytics/domain/usecases/get_analytics_summary_usecase.dart';
import 'package:masroofy/features/analytics/presentation/cubit/analytics_cubit.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/usecases/watch_transactions_usecase.dart';

import 'fake_transaction_repository.dart';

/// Shared setup for analytics cubit test files.
class AnalyticsCubitHarness {
  late FakeTransactionRepository repository;
  late WatchTransactionsUseCase watchTransactions;
  late GetAnalyticsSummaryUseCase getAnalyticsSummary;

  void setUp() {
    repository = FakeTransactionRepository();
    addTearDown(repository.dispose);
    watchTransactions = WatchTransactionsUseCase(repository);
    getAnalyticsSummary = const GetAnalyticsSummaryUseCase();
  }

  AnalyticsCubit buildCubit() =>
      AnalyticsCubit(watchTransactions, getAnalyticsSummary);
}

Future<void> flushCubitEvents() =>
    Future<void>.delayed(const Duration(milliseconds: 10));

TransactionEntity analyticsCubitEntity({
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
    date: date ?? DateTime(2026, 8, 25),
  );
}
