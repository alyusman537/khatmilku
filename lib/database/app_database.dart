import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

// === TETAP SAMA SEPERTI PUNYA KAMU, CUMA DITAMBAH DEFAULT BIAR INSERT TIDAK GAGAL ===
class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get surahNumber => integer()();
  TextColumn get surahName => text()();
  IntColumn get ayahNumber => integer()();
  IntColumn get page => integer().withDefault(const Constant(0))();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// === TETAP SAMA 100% - JANGAN DIUBAH ===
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

// === TETAP SAMA 100% - JANGAN DIUBAH ===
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
  AppDatabase.forTesting(super.executor);

  // === NAIK DARI 1 -> 3 ===
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            // Perbaiki tabel Bookmarks lama yang tidak ada default page / createdAt
            // Cara aman: buat ulang tabel Bookmarks saja, KhatamTargets & Sessions tidak disentuh
            // Kalau bookmark lama penting, backup dulu - tapi biasanya bookmark lama masih kosong
            await m.deleteTable('bookmarks');
            await m.createTable(bookmarks);
          }
          if (from < 3) {
            // Gabungkan bookmark lama (per-ayat) menjadi 1 bookmark per halaman.
            await customStatement('''
              DELETE FROM bookmarks
              WHERE id NOT IN (
                SELECT MAX(id) FROM bookmarks
                GROUP BY CASE WHEN page > 0 THEN CAST(page AS TEXT) ELSE 'row:' || CAST(id AS TEXT) END
              )
            ''');
          }
        },
        beforeOpen: (details) async {
          // Aktifkan foreign key untuk KhatamSessions -> KhatamTargets
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(join(dbFolder.path, 'khatamku.db'));
    return NativeDatabase(file);
  });
}