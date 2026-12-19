import 'package:drift/drift.dart' hide Column;
import '../database/app_database.dart';

class KhatamService {
  final AppDatabase db;
  KhatamService(this.db);

  // Daftar label sesi sholat
  static const List<String> sessionLabels = [
    'Subuh',
    'Dzuhur',
    'Ashar',
    'Maghrib',
    'Isya',
  ];

  /// Buat target baru + auto generate semua sesi
  Future<int> createTarget({
    required String title,
    required DateTime startDate,
    required DateTime endDate,
    required int frequencyPerDay, // 1 - 5
    required int startPage, // biasanya 1
    required int totalPages, // 604 untuk mushaf standar
  }) async {
    final totalDays = endDate.difference(startDate).inDays + 1;

    // Nonaktifkan target lama yang masih aktif
    await (db.update(db.khatamTargets)..where((t) => t.isActive.equals(true)))
        .write(const KhatamTargetsCompanion(isActive: Value(false)));

    // 1. Insert target
    final targetId = await db
        .into(db.khatamTargets)
        .insert(
          KhatamTargetsCompanion(
            title: Value(title),
            startDate: Value(startDate),
            endDate: Value(endDate),
            totalDays: Value(totalDays),
            frequencyPerDay: Value(frequencyPerDay),
            startPage: Value(startPage),
            totalPages: Value(totalPages),
            isActive: const Value(true),
          ),
        );

    // 2. Hitung pembagian halaman
    final totalSessions = totalDays * frequencyPerDay;
    final pagesPerSession = (totalPages / totalSessions).ceil();

    // 3. Generate sessions
    final List<KhatamSessionsCompanion> sessions = [];
    int currentPage = startPage;

    for (int day = 1; day <= totalDays; day++) {
      for (int s = 0; s < frequencyPerDay; s++) {
        final endPage = (currentPage + pagesPerSession - 1).clamp(
          startPage,
          startPage + totalPages - 1,
        );

        sessions.add(
          KhatamSessionsCompanion(
            targetId: Value(targetId),
            dayNumber: Value(day),
            sessionNumber: Value(s + 1),
            sessionLabel: Value(sessionLabels[s % sessionLabels.length]),
            startPage: Value(currentPage),
            endPage: Value(endPage),
            status: const Value('BELUM'),
          ),
        );

        currentPage = endPage + 1;
        if (currentPage > startPage + totalPages - 1) break;
      }
      if (currentPage > startPage + totalPages - 1) break;
    }

    await db.batch((batch) {
      batch.insertAll(db.khatamSessions, sessions);
    });

    return targetId;
  }

  /// Ambil target yang aktif
  Future<KhatamTarget?> getActiveTarget() {
    return (db.select(
      db.khatamTargets,
    )..where((t) => t.isActive.equals(true))).getSingleOrNull();
  }

  /// Ambil sesi hari ini
  Future<List<KhatamSession>> getTodaySessions(int targetId, int dayNumber) {
    return (db.select(db.khatamSessions)
          ..where(
            (s) => s.targetId.equals(targetId) & s.dayNumber.equals(dayNumber),
          )
          ..orderBy([(s) => OrderingTerm(expression: s.sessionNumber)]))
        .get();
  }

  /// Tandai sesi selesai
  Future<void> completeSession(int sessionId) {
    return (db.update(
      db.khatamSessions,
    )..where((s) => s.id.equals(sessionId))).write(
      KhatamSessionsCompanion(
        status: const Value('SELESAI'),
        completedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Progress target: 0.0 - 1.0
  Future<double> getProgress(int targetId) async {
    final total =
        await (db.selectOnly(db.khatamSessions)
              ..addColumns([db.khatamSessions.id.count()])
              ..where(db.khatamSessions.targetId.equals(targetId)))
            .getSingle();

    final done =
        await (db.selectOnly(db.khatamSessions)
              ..addColumns([db.khatamSessions.id.count()])
              ..where(
                db.khatamSessions.targetId.equals(targetId) &
                    db.khatamSessions.status.equals('SELESAI'),
              ))
            .getSingle();

    final totalCount = total.read(db.khatamSessions.id.count()) ?? 1;
    final doneCount = done.read(db.khatamSessions.id.count()) ?? 0;
    return doneCount / totalCount;
  }

  Future<void> uncompleteSession(int sessionId) async {
    await (db.update(db.khatamSessions)..where((t) => t.id.equals(sessionId)))
        .write(const KhatamSessionsCompanion(status: Value('BELUM')));
  }

  Future<void> toggleSession(KhatamSession session) async {
    if (session.status == 'SELESAI') {
      await uncompleteSession(session.id);
    } else {
      await completeSession(session.id);
    }
  }
}
