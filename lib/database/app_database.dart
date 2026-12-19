import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text().withLength(min: 1, max: 20)(); // 'AYAT' atau 'TERAKHIR_BACA'
  IntColumn get surahId => integer()();
  IntColumn get verseNumber => integer().nullable()();
  IntColumn get page => integer()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class KhatamTargets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 100)();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  IntColumn get totalDays => integer()();
  IntColumn get frequencyPerDay => integer()();
  IntColumn get startPage => integer()();
  IntColumn get totalPages => integer()();
  BoolColumn get isActive => boolean().withDefault(Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class KhatamSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get targetId => integer().references(KhatamTargets, #id)();
  IntColumn get dayNumber => integer()();
  IntColumn get sessionNumber => integer()();
  TextColumn get sessionLabel => text().withLength(min: 1, max: 20)(); // 'Subuh', 'Dzuhur', dll
  IntColumn get startPage => integer()();
  IntColumn get endPage => integer()();
  TextColumn get status => text().withLength(min: 1, max: 20)(); // 'BELUM', 'SELESAI', 'TERLAMBAT'
  DateTimeColumn get completedAt => dateTime().nullable()();
}

@DriftDatabase(tables: [Bookmarks, KhatamTargets, KhatamSessions])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(join(dbFolder.path, 'khatamku.db'));
    return NativeDatabase(file);
  });
}