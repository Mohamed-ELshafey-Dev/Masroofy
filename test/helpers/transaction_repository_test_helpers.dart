import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';

Future<int> saveTransactionEntity(
  TransactionRepositoryImpl repository,
  TransactionEntity entity,
) async {
  final result = await repository.saveTransaction(entity);
  return switch (result) {
    Success(:final data) => data,
    Failed(:final failure) => fail('unexpected failure: ${failure.message}'),
  };
}

TransactionEntity repositoryTestEntity({
  int? id,
  int amountMinor = 5000,
  String currencyCode = 'EGP',
  String? description,
  String category = 'Food',
  TransactionType type = TransactionType.expense,
  DateTime? date,
  String? rawAiInput,
}) {
  return TransactionEntity(
    id: id,
    amountMinor: amountMinor,
    currencyCode: currencyCode,
    description: description,
    category: category,
    type: type,
    date: date ?? DateTime(2026, 8, 25),
    rawAiInput: rawAiInput,
  );
}

Future<void> waitUntil(bool Function() condition) async {
  final deadline = DateTime.now().add(const Duration(seconds: 3));
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('timed out waiting for stream event');
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}
