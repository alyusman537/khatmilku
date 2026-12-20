import 'package:drift/drift.dart' hide Column;
import '../database/app_database.dart';

class KhatamProgress {
  final KhatamTarget target;
  final int totalSessions;
  final int completedSessions;
  final int completedPages;
  final int remainingPages;
  final int remainingDays;
  final int streak;
  final double percent;
  final int todayDayNumber;
  final bool isOverdue;

  const KhatamProgress({
    required this.target,
    required this.totalSessions,
    required this.completedSessions,
    required this.completedPages,
    required this.remainingPages,
    required this.remainingDays,
    required this.streak,
    required this.percent,
    required this.todayDayNumber,
    required this.isOverdue,
  });
}

class KhatamService {
  final AppDatabase db;
  KhatamService(this.db);

  static const int mushafTotalPages = 604;

  static List<String> labelsForFrequency(int frequency) {
    switch (frequency) {
      case 1:
        return const ['Isya'];
      case 2:
        return const ['Subuh', 'Isya'];
      case 3:
        return const ['Subuh', 'Ashar', 'Isya'];
      case 4:
        return const ['Subuh', 'Dzuhur', 'Ashar', 'Isya'];
      default:
        return const ['Subuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya'];
    }
  }

  static int dayNumberFor(DateTime startDate, DateTime date) {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final now = DateTime(date.year, date.month, date.day);
    return now.difference(start).inDays + 1;
  }

  Future<int> createTarget({
    required String title,
    required DateTime startDate,
    required DateTime endDate,
    required int frequencyPerDay,
    required int startPage,
    int? totalPages,
  }) async {
    final normalizedStart = DateTime(startDate.year, startDate.month, startDate.day);
    final normalizedEnd = DateTime(endDate.year, endDate.month, endDate.day);
    final totalDays = normalizedEnd.difference(normalizedStart).inDays + 1;
    final safeFreq = frequencyPerDay.clamp(1, 5);
    final safeStartPage = startPage.clamp(1, mushafTotalPages);
    final computedTotalPages = (totalPages ?? (mushafTotalPages - safeStartPage + 1))
        .clamp(1, mushafTotalPages - safeStartPage + 1);

    await (db.update(db.khatamTargets)..where((t) => t.isActive.equals(true)))
        .write(const KhatamTargetsCompanion(isActive: Value(false)));

    final targetId = await db.into(db.khatamTargets).insert(
          KhatamTargetsCompanion(
            title: Value(title.trim().isEmpty ? 'Target Khatam' : title.trim()),
            startDate: Value(normalizedStart),
            endDate: Value(normalizedEnd),
            totalDays: Value(totalDays),
            frequencyPerDay: Value(safeFreq),
            startPage: Value(safeStartPage),
            totalPages: Value(computedTotalPages),
            isActive: const Value(true),
            createdAt: Value(DateTime.now()),
          ),
        );

    await _generateSessions(
      targetId: targetId,
      totalDays: totalDays,
      frequencyPerDay: safeFreq,
      startPage: safeStartPage,
      totalPages: computedTotalPages,
      startDayNumber: 1,
    );
    return targetId;
  }

  Future<void> _generateSessions({
    required int targetId,
    required int totalDays,
    required int frequencyPerDay,
    required int startPage,
    required int totalPages,
    required int startDayNumber,
  }) async {
    final labels = labelsForFrequency(frequencyPerDay);
    final totalSessions = totalDays * frequencyPerDay;
    final pagesPerSession = (totalPages / totalSessions).ceil();
    final lastPage = startPage + totalPages - 1;
    final sessions = <KhatamSessionsCompanion>[];
    int currentPage = startPage;

    for (int dayOffset = 0; dayOffset < totalDays; dayOffset++) {
      final dayNumber = startDayNumber + dayOffset;
      for (int s = 0; s < frequencyPerDay; s++) {
        if (currentPage > lastPage) break;
        final endPage = (currentPage + pagesPerSession - 1).clamp(currentPage, lastPage);
        sessions.add(
          KhatamSessionsCompanion(
            targetId: Value(targetId),
            dayNumber: Value(dayNumber),
            sessionNumber: Value(s + 1),
            sessionLabel: Value(labels[s % labels.length]),
            startPage: Value(currentPage),
            endPage: Value(endPage),
            status: const Value('BELUM'),
            completedAt: const Value(null),
          ),
        );
        currentPage = endPage + 1;
      }
      if (currentPage > lastPage) break;
    }

    if (sessions.isEmpty) return;
    await db.batch((batch) {
      batch.insertAll(db.khatamSessions, sessions);
    });
  }

  Future<KhatamTarget?> getActiveTarget() {
    return (db.select(db.khatamTargets)..where((t) => t.isActive.equals(true))).getSingleOrNull();
  }

  Stream<KhatamTarget?> watchActiveTarget() {
    return (db.select(db.khatamTargets)..where((t) => t.isActive.equals(true))).watchSingleOrNull();
  }

  Future<List<KhatamSession>> getSessions(int targetId) {
    return (db.select(db.khatamSessions)
          ..where((s) => s.targetId.equals(targetId))
          ..orderBy([(s) => OrderingTerm(expression: s.dayNumber), (s) => OrderingTerm(expression: s.sessionNumber)]))
        .get();
  }

  Future<List<KhatamSession>> getTodaySessions(int targetId, int dayNumber) {
    return (db.select(db.khatamSessions)
          ..where((s) => s.targetId.equals(targetId) & s.dayNumber.equals(dayNumber))
          ..orderBy([(s) => OrderingTerm(expression: s.sessionNumber)]))
        .get();
  }

  Future<void> completeSession(int sessionId) async {
    await (db.update(db.khatamSessions)..where((s) => s.id.equals(sessionId))).write(
      KhatamSessionsCompanion(status: const Value('SELESAI'), completedAt: Value(DateTime.now())),
    );
  }

  Future<void> uncompleteSession(int sessionId) async {
    await (db.update(db.khatamSessions)..where((s) => s.id.equals(sessionId))).write(
      const KhatamSessionsCompanion(status: Value('BELUM'), completedAt: Value(null)),
    );
  }

  Future<void> toggleSession(KhatamSession session) async {
    if (session.status == 'SELESAI') {
      await uncompleteSession(session.id);
    } else {
      await completeSession(session.id);
    }
  }

  Future<void> markLateSessions(int targetId, int todayDayNumber) async {
    final sessions = await getSessions(targetId);
    for (final s in sessions) {
      if (s.dayNumber < todayDayNumber && s.status == 'BELUM') {
        await (db.update(db.khatamSessions)..where((t) => t.id.equals(s.id))).write(
          const KhatamSessionsCompanion(status: Value('TERLAMBAT')),
        );
      }
    }
  }

  Future<bool> hasLateOrMissed(int targetId, int todayDayNumber) async {
    final sessions = await getSessions(targetId);
    return sessions.any((s) => s.status == 'TERLAMBAT' || (s.dayNumber < todayDayNumber && s.status != 'SELESAI'));
  }

  Future<int> rescheduleRemaining(int targetId) async {
    final target = await (db.select(db.khatamTargets)..where((t) => t.id.equals(targetId))).getSingleOrNull();
    if (target == null) return 0;
    final today = DateTime.now();
    final todayDay = dayNumberFor(target.startDate, today).clamp(1, target.totalDays);
    final sessions = await getSessions(targetId);
    final completed = sessions.where((s) => s.status == 'SELESAI').toList();
    final lastCompletedPage = completed.isEmpty
        ? target.startPage - 1
        : completed.map((s) => s.endPage).reduce((a, b) => a > b ? a : b);
    final nextPage = (lastCompletedPage + 1).clamp(target.startPage, mushafTotalPages);
    final lastPage = (target.startPage + target.totalPages - 1).clamp(target.startPage, mushafTotalPages);
    if (nextPage > lastPage) return 0;

    await (db.delete(db.khatamSessions)
          ..where((s) => s.targetId.equals(targetId) & s.status.isNotValue('SELESAI') & s.dayNumber.isBiggerOrEqualValue(todayDay)))
        .go();

    final remainingDays = (target.totalDays - todayDay + 1).clamp(1, target.totalDays);
    final remainingPages = lastPage - nextPage + 1;
    await _generateSessions(
      targetId: targetId,
      totalDays: remainingDays,
      frequencyPerDay: target.frequencyPerDay,
      startPage: nextPage,
      totalPages: remainingPages,
      startDayNumber: todayDay,
    );
    return remainingPages;
  }

  Future<KhatamProgress?> getProgress(int targetId) async {
    final target = await (db.select(db.khatamTargets)..where((t) => t.id.equals(targetId))).getSingleOrNull();
    if (target == null) return null;
    final sessions = await getSessions(targetId);
    final todayDay = dayNumberFor(target.startDate, DateTime.now());
    final totalSessions = sessions.length;
    final completedSessions = sessions.where((s) => s.status == 'SELESAI').length;
    final completedPages = sessions.where((s) => s.status == 'SELESAI').fold<int>(0, (sum, s) => sum + (s.endPage - s.startPage + 1));
    final totalPages = target.totalPages;
    final remainingPages = (totalPages - completedPages).clamp(0, totalPages);
    final remainingDays = (target.totalDays - todayDay + 1).clamp(0, target.totalDays);
    final percent = totalPages == 0 ? 0.0 : (completedPages / totalPages).clamp(0.0, 1.0);
    final streak = _calculateStreak(sessions, todayDay.clamp(1, target.totalDays));
    return KhatamProgress(
      target: target,
      totalSessions: totalSessions,
      completedSessions: completedSessions,
      completedPages: completedPages,
      remainingPages: remainingPages,
      remainingDays: remainingDays,
      streak: streak,
      percent: percent,
      todayDayNumber: todayDay,
      isOverdue: todayDay > target.totalDays && remainingPages > 0,
    );
  }

  int _calculateStreak(List<KhatamSession> sessions, int todayDay) {
    final byDay = <int, List<KhatamSession>>{};
    for (final s in sessions) {
      byDay.putIfAbsent(s.dayNumber, () => []).add(s);
    }
    int streak = 0;
    int day = todayDay;
    while (day >= 1) {
      final daySessions = byDay[day];
      if (daySessions == null || daySessions.isEmpty) {
        day--;
        continue;
      }
      final allDone = daySessions.every((s) => s.status == 'SELESAI');
      if (allDone) {
        streak++;
        day--;
      } else {
        if (day == todayDay) {
          day--;
          continue;
        }
        break;
      }
    }
    return streak;
  }

  String penilaian(double progress, int todayDayNumber, int totalDays) {
    if (totalDays <= 0) return 'Belum ada target';
    final expected = (todayDayNumber / totalDays).clamp(0.0, 1.0);
    if (progress >= 1.0) return 'Alhamdulillah, khatam! 🌟';
    if (progress >= expected + 0.05) return 'SANGAT BAIK - Lebih cepat dari jadwal';
    if (progress + 0.05 >= expected) return 'BAIK - Sesuai jadwal';
    if (progress >= expected - 0.15) return 'CUKUP - Sedikit tertinggal, ayo kejar';
    return 'PERLU DIKEJAR - Jadwal ulang sisa bacaan';
  }
}
