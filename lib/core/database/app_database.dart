import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../utils/constants.dart';

part 'app_database.g.dart';

class Transactions extends Table {
  Transactions()
    : assert(
        AppConstants.maxDescriptionLength * 2 == 1000,
        '1000 must equal 2 * AppConstants.maxDescriptionLength',
      );

  IntColumn get id => integer().autoIncrement()();
  IntColumn get amountMinor => integer()();
  TextColumn get currencyCode => text().withLength(min: 3, max: 3)();
  // Each code point takes at most 2 UTF-16 units; the use case enforces the
  // user-facing limit in code points.
  // 1000 = 2 * AppConstants.maxDescriptionLength; drift_dev accepts only int literals.
  TextColumn get description => text().withLength(max: 1000).nullable()();
  TextColumn get category => text().withLength(max: 100)();
  TextColumn get type => text().withLength(max: 10)();
  DateTimeColumn get date => dateTime()();
  TextColumn get rawAiInput => text().nullable()();
}

@DriftDatabase(tables: [Transactions])
@lazySingleton
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// In-memory or custom-executor database for tests.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;
}

QueryExecutor _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'masroofy.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
