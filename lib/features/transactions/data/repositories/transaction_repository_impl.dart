import 'dart:async';
import 'dart:developer' as developer;

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/transaction_type.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';

@LazySingleton(as: TransactionRepository)
class TransactionRepositoryImpl implements TransactionRepository {
  final AppDatabase _db;

  TransactionRepositoryImpl(this._db);

  TransactionEntity? _mapRow(Transaction row) {
    final type = TransactionType.tryFromString(row.type);
    if (type == null) {
      developer.log(
        'Skipping corrupt transaction ${row.id}: unknown type "${row.type}"',
        name: 'TransactionRepository',
        level: 900,
      );
      return null;
    }
    return TransactionEntity(
      id: row.id,
      amountMinor: row.amountMinor,
      currencyCode: row.currencyCode,
      description: row.description,
      category: row.category,
      type: type,
      date: row.date,
      rawAiInput: row.rawAiInput,
    );
  }

  @override
  Future<Result<List<TransactionEntity>>> getAllTransactions() async {
    try {
      final List<Transaction> rows =
          await (_db.select(_db.transactions)..orderBy([
                (t) => OrderingTerm.desc(t.date),
                (t) => OrderingTerm.desc(t.id),
              ]))
              .get();
      final entities = <TransactionEntity>[];
      for (final row in rows) {
        final entity = _mapRow(row);
        if (entity != null) entities.add(entity);
      }
      return Success(entities);
    } catch (e, s) {
      return Failed(
        DatabaseFailure('Failed to load transactions', stackTrace: s, cause: e),
      );
    }
  }

  @override
  Stream<Result<List<TransactionEntity>>> watchTransactions() {
    final query = _db.select(_db.transactions)
      ..orderBy([
        (t) => OrderingTerm.desc(t.date),
        (t) => OrderingTerm.desc(t.id),
      ]);
    return query.watch().transform(
      StreamTransformer<
        List<Transaction>,
        Result<List<TransactionEntity>>
      >.fromHandlers(
        handleData: (rows, sink) {
          final entities = <TransactionEntity>[];
          for (final row in rows) {
            final entity = _mapRow(row);
            if (entity != null) entities.add(entity);
          }
          sink.add(Success(entities));
        },
        handleError: (error, stackTrace, sink) {
          sink.add(
            Failed(
              DatabaseFailure(
                'Failed to watch transactions',
                stackTrace: stackTrace,
                cause: error,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Future<Result<int>> saveTransaction(TransactionEntity transaction) async {
    try {
      final id = await _db
          .into(_db.transactions)
          .insert(
            TransactionsCompanion.insert(
              amountMinor: transaction.amountMinor,
              currencyCode: transaction.currencyCode,
              category: transaction.category,
              type: transaction.type.label,
              date: transaction.date,
              description: Value(transaction.description),
              rawAiInput: Value(transaction.rawAiInput),
            ),
          );
      return Success(id);
    } catch (e, s) {
      return Failed(
        DatabaseFailure('Failed to save transaction', stackTrace: s, cause: e),
      );
    }
  }

  @override
  Future<Result<void>> deleteTransaction(int id) async {
    try {
      await (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();
      return const Success(null);
    } catch (e, s) {
      return Failed(
        DatabaseFailure(
          'Failed to delete transaction $id',
          stackTrace: s,
          cause: e,
        ),
      );
    }
  }
}
