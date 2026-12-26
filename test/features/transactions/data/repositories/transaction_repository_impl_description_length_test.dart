import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/database/app_database.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/constants.dart';
import 'package:masroofy/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:masroofy/features/transactions/domain/usecases/add_transaction_usecase.dart';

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

  group('TransactionRepositoryImpl description length', () {
    test(
      'saves an emoji description at the configured code point limit',
      () async {
        final note = '😀' * AppConstants.maxDescriptionLength;
        expect(note.length, AppConstants.maxDescriptionLength * 2);

        final result = await repository.saveTransaction(
          helpers.repositoryTestEntity(id: null, description: note),
        );

        expect(result, isA<Success<int>>());
      },
    );

    test(
      'returns DatabaseFailure over twice the configured code point limit in UTF-16 units',
      () async {
        final note = 'a' * (AppConstants.maxDescriptionLength * 2 + 1);
        expect(note.length, AppConstants.maxDescriptionLength * 2 + 1);

        final result = await repository.saveTransaction(
          helpers.repositoryTestEntity(id: null, description: note),
        );

        expect(
          result,
          isA<Failed<int>>().having(
            (failed) => failed.failure,
            'failure',
            isA<DatabaseFailure>(),
          ),
        );
      },
    );
  });

  group('AddTransactionUseCase + TransactionRepositoryImpl', () {
    late AddTransactionUseCase useCase;

    setUp(() {
      useCase = AddTransactionUseCase(repository);
    });

    test('saves a note at the code point limit', () async {
      final note = '😀' * AppConstants.maxDescriptionLength;

      final result = await useCase(
        helpers.repositoryTestEntity(id: null, description: note),
      );

      expect(result, isA<Success<int>>());
      final rows = await db.select(db.transactions).get();
      expect(rows, hasLength(1));
      expect(rows.single.description, note);
    });

    test(
      'rejects a note over the code point limit without inserting',
      () async {
        final note = '😀' * (AppConstants.maxDescriptionLength + 1);

        final result = await useCase(
          helpers.repositoryTestEntity(id: null, description: note),
        );

        expect(
          result,
          isA<Failed<int>>().having(
            (failed) => failed.failure,
            'failure',
            isA<ValidationFailure>().having(
              (failure) => failure.code,
              'code',
              ValidationCode.descriptionTooLong,
            ),
          ),
        );
        final rows = await db.select(db.transactions).get();
        expect(rows, isEmpty);
      },
    );
  });
}
