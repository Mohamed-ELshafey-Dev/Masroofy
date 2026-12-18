import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/database/app_database.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/features/transactions/data/repositories/transaction_repository_impl.dart';

import '../../../../helpers/transaction_repository_test_helpers.dart'
    as helpers;

void main() {
  late AppDatabase db;
  late TransactionRepositoryImpl repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = TransactionRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('TransactionRepositoryImpl', () {
    test('skips a corrupt row instead of failing the whole list', () async {
      final validId = switch (await repository.saveTransaction(
        helpers.repositoryTestEntity(id: null),
      )) {
        Success(:final data) => data,
        Failed(:final failure) => fail(
          'unexpected failure: ${failure.message}',
        ),
      };
      await db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              amountMinor: 999,
              currencyCode: 'EGP',
              category: 'Food',
              type: 'not-a-type',
              date: DateTime(2026, 8, 26),
            ),
          );

      final result = await repository.watchTransactions().first;

      switch (result) {
        case Success(:final data):
          expect(data, hasLength(1));
          expect(data.single.id, validId);
        case Failed(:final failure):
          fail('corrupt row should be skipped, got: ${failure.message}');
      }
    });

    test('deletes a valid row even when a corrupt row exists', () async {
      final validId = switch (await repository.saveTransaction(
        helpers.repositoryTestEntity(id: null),
      )) {
        Success(:final data) => data,
        Failed(:final failure) => fail(
          'unexpected failure: ${failure.message}',
        ),
      };
      await db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              amountMinor: 999,
              currencyCode: 'EGP',
              category: 'Food',
              type: 'not-a-type',
              date: DateTime(2026, 8, 26),
            ),
          );

      final deleteResult = await repository.deleteTransaction(validId);
      expect(deleteResult, isA<Success<void>>());

      final after = await repository.watchTransactions().first;
      switch (after) {
        case Success(:final data):
          expect(data, isEmpty);
        case Failed(:final failure):
          fail('unexpected failure: ${failure.message}');
      }
    });

    test('wraps database errors in DatabaseFailure with the cause', () async {
      await db.customStatement('DROP TABLE transactions');

      final result = await repository.watchTransactions().first;

      switch (result) {
        case Failed(:final failure):
          expect(failure, isA<DatabaseFailure>());
          expect(
            failure,
            isA<DatabaseFailure>().having((f) => f.cause, 'cause', isNotNull),
          );
        case Success():
          fail('expected a DatabaseFailure');
      }
    });
  });
}
