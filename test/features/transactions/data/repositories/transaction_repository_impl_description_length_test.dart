import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/database/app_database.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/constants.dart';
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

  group('TransactionRepositoryImpl description length', () {
    // Drift's withLength validator counts UTF-16 units, so this boundary uses
    // single-unit characters; use-case tests cover emoji code points.
    test('saves a description at the configured maximum length', () async {
      final note = 'a' * AppConstants.maxDescriptionLength;

      final result = await repository.saveTransaction(
        helpers.repositoryTestEntity(id: null, description: note),
      );

      expect(result, isA<Success<int>>());
    });

    test('returns DatabaseFailure one code point over the maximum', () async {
      final note = 'a' * (AppConstants.maxDescriptionLength + 1);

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
    });
  });
}
