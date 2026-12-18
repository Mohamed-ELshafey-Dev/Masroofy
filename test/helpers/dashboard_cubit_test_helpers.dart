import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/dashboard/domain/usecases/get_dashboard_summary_usecase.dart';
import 'package:masroofy/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/usecases/watch_transactions_usecase.dart';

import 'fake_transaction_repository.dart';

/// Shared setup for dashboard cubit test files.
class DashboardCubitHarness {
  late FakeTransactionRepository repository;
  late WatchTransactionsUseCase watchTransactions;

  void setUp() {
    repository = FakeTransactionRepository();
    addTearDown(repository.dispose);
    watchTransactions = WatchTransactionsUseCase(repository);
  }

  DashboardCubit buildCubit() =>
      DashboardCubit(watchTransactions, const GetDashboardSummaryUseCase());
}

Future<void> flushCubitEvents() =>
    Future<void>.delayed(const Duration(milliseconds: 10));

TransactionEntity dashboardCubitEntity({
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
