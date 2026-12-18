import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/database/app_database.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';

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
    test('saves and reads back a transaction', () async {
      final entity = helpers.repositoryTestEntity(
        amountMinor: 5050,
        currencyCode: 'EGP',
        description: 'Lunch',
        category: 'Food',
        type: TransactionType.expense,
        rawAiInput: 'lunch 50.5',
      );

      final saveResult = await repository.saveTransaction(entity);

      late int id;
      switch (saveResult) {
        case Success(:final data):
          id = data;
        case Failed(:final failure):
          fail('unexpected failure: ${failure.message}');
      }

      final readResult = await repository.watchTransactions().first;
      switch (readResult) {
        case Success(:final data):
          expect(data, hasLength(1));
          final stored = data.single;
          expect(stored.id, id);
          expect(stored.amountMinor, 5050);
          expect(stored.currencyCode, 'EGP');
          expect(stored.description, 'Lunch');
          expect(stored.category, 'Food');
          expect(stored.type, TransactionType.expense);
          expect(stored.date, entity.date);
          expect(stored.rawAiInput, 'lunch 50.5');
        case Failed(:final failure):
          fail('unexpected failure: ${failure.message}');
      }
    });

    test('orders transactions by date desc then id desc', () async {
      final oldestId = await helpers.saveTransactionEntity(
        repository,
        helpers.repositoryTestEntity(id: null, date: DateTime(2026, 1, 1)),
      );
      final sameDateFirstId = await helpers.saveTransactionEntity(
        repository,
        helpers.repositoryTestEntity(id: null, date: DateTime(2026, 3, 1)),
      );
      final sameDateSecondId = await helpers.saveTransactionEntity(
        repository,
        helpers.repositoryTestEntity(id: null, date: DateTime(2026, 3, 1)),
      );
      final newestId = await helpers.saveTransactionEntity(
        repository,
        helpers.repositoryTestEntity(id: null, date: DateTime(2026, 5, 1)),
      );

      final result = await repository.watchTransactions().first;

      switch (result) {
        case Success(:final data):
          expect(data.map((t) => t.id), [
            newestId,
            sameDateSecondId,
            sameDateFirstId,
            oldestId,
          ]);
        case Failed(:final failure):
          fail('unexpected failure: ${failure.message}');
      }
    });

    test('reads an empty list when nothing is stored', () async {
      final result = await repository.watchTransactions().first;

      switch (result) {
        case Success(:final data):
          expect(data, isEmpty);
        case Failed(:final failure):
          fail('unexpected failure: ${failure.message}');
      }
    });

    test('watch emits updated lists on insert and delete', () async {
      final events = <List<TransactionEntity>>[];
      final failures = <Failure>[];
      final subscription = repository.watchTransactions().listen((result) {
        switch (result) {
          case Success(:final data):
            events.add(data);
          case Failed(:final failure):
            failures.add(failure);
        }
      });
      addTearDown(subscription.cancel);

      await helpers.waitUntil(() => events.isNotEmpty);
      expect(events.last, isEmpty);

      final firstId = await helpers.saveTransactionEntity(
        repository,
        helpers.repositoryTestEntity(id: null, date: DateTime(2026, 1, 1)),
      );
      await helpers.waitUntil(() => events.length >= 2);
      expect(events.last.map((t) => t.id), [firstId]);

      final secondId = await helpers.saveTransactionEntity(
        repository,
        helpers.repositoryTestEntity(id: null, date: DateTime(2026, 3, 1)),
      );
      await helpers.waitUntil(() => events.length >= 3);
      expect(events.last.map((t) => t.id), [secondId, firstId]);

      await db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              amountMinor: 999,
              currencyCode: 'EGP',
              category: 'Food',
              type: 'not-a-type',
              date: DateTime(2026, 4, 1),
            ),
          );
      await helpers.waitUntil(() => events.length >= 4);
      expect(events.last.map((t) => t.id), [secondId, firstId]);

      await repository.deleteTransaction(secondId);
      await helpers.waitUntil(() => events.length >= 5);
      expect(events.last.map((t) => t.id), [firstId]);

      expect(failures, isEmpty);
    });

    test('deletes a transaction by id', () async {
      await repository.saveTransaction(helpers.repositoryTestEntity(id: null));
      await repository.saveTransaction(
        helpers.repositoryTestEntity(id: null, amountMinor: 2000),
      );

      final before = await repository.watchTransactions().first;
      final ids = switch (before) {
        Success(:final data) => data.map((t) => t.id).whereType<int>().toList(),
        Failed(:final failure) => fail(
          'unexpected failure: ${failure.message}',
        ),
      };
      expect(ids, hasLength(2));

      final deleteResult = await repository.deleteTransaction(ids.first);
      expect(deleteResult, isA<Success<void>>());

      final after = await repository.watchTransactions().first;
      switch (after) {
        case Success(:final data):
          expect(data.map((t) => t.id), [ids.last]);
        case Failed(:final failure):
          fail('unexpected failure: ${failure.message}');
      }
    });
  });
}
