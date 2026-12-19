import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../services/khatam_service.dart';
import 'create_target_screen.dart';
import 'quran_reader_screen.dart';
import 'bookmark_screen.dart';
import 'settings_screen.dart';
import 'quran_page_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppDatabase db;
  const HomeScreen({super.key, required this.db});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final KhatamService _service;
  KhatamTarget? _target;
  List<KhatamSession> _todaySessions = [];
  double _progress = 0;
  bool _isLoading = true;
  int _currentDay = 1;

  @override
  void initState() {
    super.initState();
    _service = KhatamService(widget.db);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final target = await _service.getActiveTarget();
    List<KhatamSession> sessions = [];
    double progress = 0;
    int dayNumber = 1;

    if (target != null) {
      final today = DateTime.now();
      final start = DateTime(target.startDate.year, target.startDate.month, target.startDate.day);
      final now = DateTime(today.year, today.month, today.day);
      dayNumber = now.difference(start).inDays + 1;

      if (dayNumber < 1) dayNumber = 1;
      if (dayNumber > target.totalDays) dayNumber = target.totalDays;

      sessions = await _service.getTodaySessions(target.id, dayNumber);
      progress = await _service.getProgress(target.id);
    }

    if (!mounted) return;
    setState(() {
      _target = target;
      _todaySessions = sessions;
      _progress = progress;
      _currentDay = dayNumber;
      _isLoading = false;
    });
  }

  // === CHECK / UNCHECK ===
  Future<void> _toggleSession(KhatamSession session) async {
    await _service.toggleSession(session);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(session.status == 'SELESAI'
            ? 'Dibatalkan: ${session.sessionLabel}'
            : 'Alhamdulillah! ${session.sessionLabel} selesai - Hal ${session.startPage}-${session.endPage}'),
      ),
    );
    _loadData();
  }

  // === BACA HALAMAN SESI ===
  void _readPage(KhatamSession session) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuranPageScreen(
          db: widget.db,
          startPage: session.startPage,
          endPage: session.endPage,
          label: session.sessionLabel,
        ),
      ),
    );
  }

  Future<void> _goToCreate() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CreateTargetScreen(db: widget.db)),
    );
    if (result == true) _loadData();
  }

  void _goToQuran() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QuranReaderScreen(db: widget.db)),
    );
  }

  void _goToBookmark() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BookmarkScreen(db: widget.db)),
    );
  }

  void _goToSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // === KONDISI 1: BELUM ADA TARGET ===
    if (_target == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Khatmilku'),
          actions: [
            IconButton(
              icon: const Icon(Icons.menu_book),
              onPressed: _goToQuran,
              tooltip: 'Baca Qur\'an',
            ),
            IconButton(
              icon: const Icon(Icons.bookmark),
              onPressed: _goToBookmark,
              tooltip: 'Bookmark',
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: _goToSettings,
              tooltip: 'Pengaturan',
            ),
          ],
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.menu_book, size: 80, color: Colors.green),
                const SizedBox(height: 16),
                const Text(
                  'Belum ada target khatam',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Yuk buat target pertama kamu dan mulai perjalanan khatam Al-Qur\'an.',
                  style: TextStyle(color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _goToCreate,
                  icon: const Icon(Icons.add),
                  label: const Text('BUAT TARGET BARU'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _goToQuran,
                  icon: const Icon(Icons.menu_book),
                  label: const Text('BACA AL-QUR\'AN'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _goToBookmark,
                  icon: const Icon(Icons.bookmark),
                  label: const Text('LIHAT BOOKMARK'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _goToSettings,
                  icon: const Icon(Icons.settings),
                  label: const Text('PENGATURAN'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // === KONDISI 2: ADA TARGET ===
    final target = _target!;
    final doneCount = _todaySessions.where((s) => s.status == 'SELESAI').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Khatmilku'),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book),
            onPressed: _goToQuran,
            tooltip: 'Baca Qur\'an',
          ),
          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: _goToBookmark,
            tooltip: 'Bookmark',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _goToSettings,
            tooltip: 'Pengaturan',
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: _goToCreate,
            tooltip: 'Target Baru',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // --- HEADER CARD ---
            Card(
              color: Colors.green,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      target.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hari $_currentDay dari ${target.totalDays} • $doneCount/${_todaySessions.length} sesi hari ini',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: _progress,
                      backgroundColor: Colors.white30,
                      color: Colors.white,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Progress total: ${(_progress * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // --- JUDUL CHECKLIST ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Jadwal Hari Ini',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Chip(
                  label: Text('Hari $_currentDay'),
                  backgroundColor: Colors.green.shade50,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // --- CHECKLIST SESI + UNCHECK + BACA HALAMAN ---
            if (_todaySessions.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Tidak ada jadwal hari ini. Kamu sudah selesai atau target belum dimulai.'),
                ),
              )
            else
              ..._todaySessions.map((session) {
                final isDone = session.status == 'SELESAI';
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        CheckboxListTile(
                          value: isDone,
                          onChanged: (_) => _toggleSession(session),
                          title: Text(
                            '${session.sessionLabel} • Hal ${session.startPage} - ${session.endPage}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              decoration: isDone ? TextDecoration.lineThrough : null,
                              color: isDone ? Colors.grey : null,
                            ),
                          ),
                          subtitle: Text(
                            isDone
                                ? 'Selesai ✓ • Tap checkbox untuk batalkan / uncheck'
                                : '${session.endPage - session.startPage + 1} halaman • Tap checkbox untuk selesaikan',
                          ),
                          secondary: CircleAvatar(
                            backgroundColor: isDone ? Colors.green : Colors.grey.shade200,
                            child: Icon(
                              isDone ? Icons.check : Icons.book,
                              color: isDone ? Colors.white : Colors.grey,
                            ),
                          ),
                          controlAffinity: ListTileControlAffinity.trailing,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => _readPage(session),
                              icon: const Icon(Icons.menu_book, size: 18),
                              label: Text(isDone
                                  ? 'BACA ULANG HAL ${session.startPage}-${session.endPage}'
                                  : 'BACA HAL ${session.startPage}-${session.endPage}'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isDone ? Colors.grey.shade200 : Colors.green,
                                foregroundColor: isDone ? Colors.black87 : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

            const SizedBox(height: 20),
            if (doneCount == _todaySessions.length && _todaySessions.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.celebration, color: Colors.orange),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'MasyaAllah! Target hari ini tuntas. Besok lanjut lagi ya!',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}