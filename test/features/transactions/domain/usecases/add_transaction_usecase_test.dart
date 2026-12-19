import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/constants.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/usecases/add_transaction_usecase.dart';

import '../../../../helpers/fake_transaction_repository.dart';

void main() {
  group('AddTransactionUseCase', () {
    late FakeTransactionRepository repository;
    late AddTransactionUseCase useCase;

    setUp(() {
      repository = FakeTransactionRepository();
      useCase = AddTransactionUseCase(repository);
    });

    test('rejects a zero amount without touching the repository', () async {
      final result = await useCase(_entity(amountMinor: 0));

      switch (result) {
        case Failed(failure: ValidationFailure(:final code)):
          expect(code, ValidationCode.amountNotPositive);
        case Failed(:final failure):
          fail('unexpected failure: ${failure.message}');
        case Success():
          fail('expected a ValidationFailure, got a Success');
      }
      expect(
        repository.saveCallCount,
        0,
        reason: 'invalid input must never reach the database',
      );
    });

    test('rejects a negative amount', () async {
      final result = await useCase(_entity(amountMinor: -1250));

      switch (result) {
        case Failed(failure: ValidationFailure(:final code)):
          expect(code, ValidationCode.amountNotPositive);
        case Failed(:final failure):
          fail('unexpected failure: ${failure.message}');
        case Success():
          fail('expected a ValidationFailure, got a Success');
      }
      expect(repository.saveCallCount, 0);
    });

    test('rejects a blank category', () async {
      final result = await useCase(_entity(category: '   '));

      switch (result) {
        case Failed(failure: ValidationFailure(:final code)):
          expect(code, ValidationCode.categoryEmpty);
        case Failed(:final failure):
          fail('unexpected failure: ${failure.message}');
        case Success():
          fail('expected a ValidationFailure, got a Success');
      }
      expect(repository.saveCallCount, 0);
    });

    test('rejects a description over the code point limit', () async {
      final result = await useCase(
        _entity(description: 'a' * (AppConstants.maxDescriptionLength + 1)),
      );

      expectValidationFailure(result, ValidationCode.descriptionTooLong);
      expect(repository.saveCallCount, 0);
    });

    test('allows a description at the code point limit', () async {
      repository.saveResult = const Success(7);
      final entity = _entity(
        description: 'a' * AppConstants.maxDescriptionLength,
      );

      final result = await useCase(entity);

      expect(
        result,
        isA<Success<int>>().having((success) => success.data, 'data', 7),
      );
      expect(repository.saveCallCount, 1);
    });

    test('counts emoji by code points, not UTF-16 units', () async {
      final note = '😀' * 300;
      expect(note.length, 600);
      expect(note.runes.length, 300);
      repository.saveResult = const Success(8);

      final result = await useCase(_entity(description: note));

      expect(
        result,
        isA<Success<int>>().having((success) => success.data, 'data', 8),
      );
      expect(repository.saveCallCount, 1);
    });

    test('allows null and blank descriptions', () async {
      final nullResult = await useCase(_entity(description: null));
      final blankResult = await useCase(_entity(description: '   '));

      expect(nullResult, isA<Success<int>>());
      expect(blankResult, isA<Success<int>>());
      expect(repository.saveCallCount, 2);
    });

    test('delegates a valid transaction and returns the new row id', () async {
      repository.saveResult = const Success(42);
      final entity = _entity();

      final result = await useCase(entity);

      switch (result) {
        case Success(:final data):
          expect(data, 42);
        case Failed(:final failure):
          fail('unexpected failure: ${failure.message}');
      }
      expect(repository.saveCallCount, 1);
      expect(
        repository.savedTransaction,
        entity,
        reason: 'the use case must pass the entity through untouched',
      );
    });

    test('propagates a repository failure instead of masking it', () async {
      repository.saveResult = const Failed(DatabaseFailure('db is down'));

      final result = await useCase(_entity());

      switch (result) {
        case Failed(:final failure):
          expect(failure, isA<DatabaseFailure>());
        case Success():
          fail('expected the repository failure to surface');
      }
    });
  });
}

TransactionEntity _entity({
  int amountMinor = 5000,
  String category = 'Food',
  String? description,
}) {
  return TransactionEntity(
    id: 1,
    amountMinor: amountMinor,
    currencyCode: 'EGP',
    description: description,
    category: category,
    type: TransactionType.expense,
    date: DateTime(2026, 8, 25),
  );
}

void expectValidationFailure(Result<int> result, ValidationCode code) {
  switch (result) {
    case Failed(failure: ValidationFailure(code: final actual)):
      expect(actual, code);
    case Failed(:final failure):
      fail('unexpected failure: ${failure.message}');
    case Success():
      fail('expected a ValidationFailure, got a Success');
  }
}
