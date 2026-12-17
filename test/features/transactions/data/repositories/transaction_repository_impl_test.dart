import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/database/app_database.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';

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
      final entity = _entity(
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
      final oldestId = await _save(
        repository,
        _entity(id: null, date: DateTime(2026, 1, 1)),
      );
      final sameDateFirstId = await _save(
        repository,
        _entity(id: null, date: DateTime(2026, 3, 1)),
      );
      final sameDateSecondId = await _save(
        repository,
        _entity(id: null, date: DateTime(2026, 3, 1)),
      );
      final newestId = await _save(
        repository,
        _entity(id: null, date: DateTime(2026, 5, 1)),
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

      await _waitUntil(() => events.isNotEmpty);
      expect(events.last, isEmpty);

      final firstId = await _save(
        repository,
        _entity(id: null, date: DateTime(2026, 1, 1)),
      );
      await _waitUntil(() => events.length >= 2);
      expect(events.last.map((t) => t.id), [firstId]);

      final secondId = await _save(
        repository,
        _entity(id: null, date: DateTime(2026, 3, 1)),
      );
      await _waitUntil(() => events.length >= 3);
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
      await _waitUntil(() => events.length >= 4);
      expect(events.last.map((t) => t.id), [secondId, firstId]);

      await repository.deleteTransaction(secondId);
      await _waitUntil(() => events.length >= 5);
      expect(events.last.map((t) => t.id), [firstId]);

      expect(failures, isEmpty);
    });

    test('deletes a transaction by id', () async {
      await repository.saveTransaction(_entity(id: null));
      await repository.saveTransaction(_entity(id: null, amountMinor: 2000));

      final before = await repository.watchTransactions().first;
      final ids = switch (before) {
        Success(:final data) => data.map((t) => t.id).whereType<int>().toList(),
        Failed(:final failure) => fail('unexpected failure: ${failure.message}'),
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

    test('skips a corrupt row instead of failing the whole list', () async {
      final validId = switch (await repository.saveTransaction(
        _entity(id: null),
      )) {
        Success(:final data) => data,
        Failed(:final failure) => fail('unexpected failure: ${failure.message}'),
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
        _entity(id: null),
      )) {
        Success(:final data) => data,
        Failed(:final failure) => fail('unexpected failure: ${failure.message}'),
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
          expect(failure, isA<DatabaseFailure>().having((f) => f.cause, 'cause', isNotNull));
        case Success():
          fail('expected a DatabaseFailure');
      }
    });
  });
}

Future<int> _save(
  TransactionRepositoryImpl repository,
  TransactionEntity entity,
) async {
  final result = await repository.saveTransaction(entity);
  return switch (result) {
    Success(:final data) => data,
    Failed(:final failure) => fail('unexpected failure: ${failure.message}'),
  };
}

TransactionEntity _entity({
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

Future<void> _waitUntil(bool Function() condition) async {
  final deadline = DateTime.now().add(const Duration(seconds: 3));
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('timed out waiting for stream event');
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}
