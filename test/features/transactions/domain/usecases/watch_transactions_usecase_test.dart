import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/usecases/watch_transactions_usecase.dart';

import '../../../../helpers/fake_transaction_repository.dart';

void main() {
  group('WatchTransactionsUseCase', () {
    late FakeTransactionRepository repository;
    late WatchTransactionsUseCase useCase;

    setUp(() {
      repository = FakeTransactionRepository();
      addTearDown(repository.dispose);
      useCase = WatchTransactionsUseCase(repository);
    });

    test('emits the transactions the repository produces', () async {
      final next = useCase().first;
      repository.emit(Success([_entity()]));

      final result = await next;

      switch (result) {
        case Success(:final data):
          expect(data, hasLength(1));
          expect(data.single.amountMinor, 5000);
        case Failed(:final failure):
          fail('unexpected failure: ${failure.message}');
      }
      expect(repository.watchCallCount, 1);
    });

    test('emits an empty list when nothing is stored', () async {
      final next = useCase().first;
      repository.emit(const Success(<TransactionEntity>[]));

      final result = await next;

      switch (result) {
        case Success(:final data):
          expect(data, isEmpty);
        case Failed(:final failure):
          fail('unexpected failure: ${failure.message}');
      }
    });

    test('emits a repository failure', () async {
      final next = useCase().first;
      repository.emit(const Failed(DatabaseFailure('db is down')));

      final result = await next;

      switch (result) {
        case Failed(:final failure):
          expect(failure, isA<DatabaseFailure>());
        case Success():
          fail('expected the repository failure to surface');
      }
    });

    test('subscribes to the repository on every call', () async {
      final first = useCase().first;
      repository.emit(const Success(<TransactionEntity>[]));
      await first;

      final second = useCase().first;
      repository.emit(const Success(<TransactionEntity>[]));
      await second;

      expect(repository.watchCallCount, 2);
    });
  });
}

TransactionEntity _entity({int amountMinor = 5000}) {
  return TransactionEntity(
    id: 1,
    amountMinor: amountMinor,
    currencyCode: 'EGP',
    category: 'Food',
    type: TransactionType.expense,
    date: DateTime(2026, 8, 25),
  );
}
