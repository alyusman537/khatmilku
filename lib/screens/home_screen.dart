import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import '../services/khatam_service.dart';
import '../services/settings_service.dart';
import 'bookmark_screen.dart';
import 'create_target_screen.dart';
import 'quran_page_screen.dart';
import 'quran_reader_screen.dart';
import 'settings_screen.dart';
import 'target_schedule_screen.dart';
import '../theme/app_colors.dart';

class HomeScreen extends StatefulWidget {
  final AppDatabase db;
  const HomeScreen({super.key, required this.db});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final KhatamService _service;
  KhatamProgress? _progress;
  List<KhatamSession> _todaySessions = [];
  bool _loading = true;
  Map<int, Map<String, dynamic>> _surahIndex = {};
  bool _surahIndexLoading = true;

  @override
  void initState() {
    super.initState();
    _service = KhatamService(widget.db);
    SettingsService.instance.loadLastRead();
    _load();
    _loadSurahIndex();
  }

  Future<void> _loadSurahIndex() async {
    try {
      final raw = await rootBundle.loadString('assets/data/quran.json');
      final decoded = json.decode(raw);
      final List list = decoded is Map && decoded['surahs'] is List
          ? decoded['surahs'] as List
          : (decoded is List ? decoded : const []);
      final map = <int, Map<String, dynamic>>{};
      for (final e in list) {
        final s = Map<String, dynamic>.from(e as Map);
        final id = (s['id'] as int?) ?? 0;
        final ayahs = (s['ayahs'] as List?) ?? const [];
        int start = 604;
        int end = 1;
        for (final a in ayahs) {
          final p = ((a as Map)['page'] as int?) ?? 0;
          if (p <= 0) continue;
          if (p < start) start = p;
          if (p > end) end = p;
        }
        if (start > end) {
          start = 1;
          end = 1;
        }
        map[id] = {
          'id': id,
          'name_latin': (s['name_latin'] ?? '').toString(),
          'name_arabic': (s['name_arabic'] ?? '').toString(),
          'startPage': start,
          'endPage': end,
          'totalVerses': (s['total_verses'] ?? ayahs.length) as int,
        };
      }
      if (!mounted) return;
      setState(() {
        _surahIndex = map;
        _surahIndexLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _surahIndexLoading = false);
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final target = await _service.getActiveTarget();
    if (target == null) {
      if (!mounted) return;
      setState(() {
        _progress = null;
        _todaySessions = [];
        _loading = false;
      });
      return;
    }
    await _service.markLateSessions(
      target.id,
      KhatamService.dayNumberFor(target.startDate, DateTime.now()),
    );
    final progress = await _service.getProgress(target.id);
    final todayDay = progress?.todayDayNumber.clamp(1, target.totalDays) ?? 1;
    final sessions = await _service.getTodaySessions(target.id, todayDay);
    if (!mounted) return;
    setState(() {
      _progress = progress;
      _todaySessions = sessions;
      _loading = false;
    });
  }

  void _openLanjutBaca() {
    final settings = SettingsService.instance;
    if (settings.lastReadPage == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada posisi terakhir dibaca')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuranPageScreen(
          db: widget.db,
          startPage: 1,
          endPage: 604,
          initialPage: settings.lastReadPage,
          label: 'Lanjut Baca',
        ),
      ),
    ).then((_) => _load());
  }

  Future<void> _openSession(KhatamSession s) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => QuranPageScreen(
          db: widget.db,
          startPage: s.startPage,
          endPage: s.endPage,
          label: 'Hari ${s.dayNumber} • ${s.sessionLabel}',
          sessionId: s.id,
        ),
      ),
    );
    if (changed == true) await _load();
  }

  Future<void> _toggleSession(KhatamSession s) async {
    await _service.toggleSession(s);
    await _load();
  }

  Future<void> _openBuatJadwal() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateKhatamTargetScreen(db: widget.db),
      ),
    );
    if (result == true) await _load();
  }

  Future<void> _openJadwal() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TargetScheduleScreen(db: widget.db)),
    );
    await _load();
  }

  Future<void> _reschedule() async {
    final target = _progress?.target;
    if (target == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Jadwal Ulang Sisa Bacaan?'),
        content: const Text(
          'Sesi yang belum selesai mulai hari ini akan dibagi ulang ke sisa hari. Sesi yang sudah selesai tidak diubah.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('JADWAL ULANG'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    final remaining = await _service.rescheduleRemaining(target.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          remaining > 0
              ? 'Sisa $remaining halaman berhasil dijadwal ulang'
              : 'Tidak ada sisa bacaan untuk dijadwal ulang',
        ),
      ),
    );
    await _load();
  }

  void _openQuickSurah(Map<String, dynamic> surah) {
    final startPage = (surah['startPage'] as int?) ?? 1;
    final endPage = (surah['endPage'] as int?) ?? startPage;
    final name = (surah['name_latin'] ?? 'Surah').toString();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuranPageScreen(
          db: widget.db,
          startPage: startPage,
          endPage: endPage,
          label: 'Surah $name',
        ),
      ),
    ).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsService.instance;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Khatmilku'),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: scheme.brightness == Brightness.dark
              ? Brightness.dark
              : Brightness.light,
          statusBarBrightness: scheme.brightness == Brightness.dark
              ? Brightness.light
              : Brightness.dark,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.event_note),
            tooltip: 'Jadwal',
            onPressed: _openJadwal,
          ),
          IconButton(
            icon: const Icon(Icons.bookmark),
            tooltip: 'Bookmark',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BookmarkScreen(db: widget.db)),
            ).then((_) => _load()),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Pengaturan',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : AnimatedBuilder(
              animation: settings,
              builder: (context, _) {
                final p = _progress;
                return Column(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(30),
                              ),
                            ),
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Assalamualaikum,',
                                  style: TextStyle(
                                    color: scheme.onPrimary.withValues(
                                      alpha: 0.82,
                                    ),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Semangat Khatam!',
                                  style: TextStyle(
                                    color: scheme.onPrimary,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                                  style: settings.arabicStyle(
                                    size: 20,
                                    height: 1.6,
                                    color: scheme.onPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          RefreshIndicator(
                            onRefresh: _load,
                            child: ListView(
                              padding: const EdgeInsets.all(16),
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _menuCard(
                                        icon: Icons.menu_book,
                                        color: scheme.primary,
                                        label: "Baca Qur'an",
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => QuranReaderScreen(
                                              db: widget.db,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _menuCard(
                                        icon: Icons.bookmark,
                                        color: scheme.primary,
                                        label: 'Bookmark',
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                BookmarkScreen(db: widget.db),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _menuCard(
                                        icon: Icons.event_note,
                                        color: scheme.primary,
                                        label: 'Jadwal',
                                        onTap: _openJadwal,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                if (p != null) ...[
                                  Card(
                                    elevation: 3,
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  p.target.title,
                                                  style: const TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              IconButton(
                                                onPressed: _openJadwal,
                                                icon: const Icon(
                                                  Icons.chevron_right,
                                                ),
                                                tooltip: 'Lihat jadwal',
                                              ),
                                            ],
                                          ),
                                          LinearProgressIndicator(
                                            value: p.percent,
                                            minHeight: 8,
                                            backgroundColor:
                                                scheme.secondaryContainer,
                                            color: scheme.primary,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            '${(p.percent * 100).toStringAsFixed(0)}% selesai • ${p.completedSessions}/${p.totalSessions} sesi',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'Sisa: ${p.remainingDays} hari • ${p.remainingPages} halaman • Streak: ${p.streak} hari',
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            _service.penilaian(
                                              p.percent,
                                              p.todayDayNumber,
                                              p.target.totalDays,
                                            ),
                                            style: TextStyle(
                                              color: scheme.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: ElevatedButton.icon(
                                                  onPressed: _openLanjutBaca,
                                                  icon: const Icon(
                                                    Icons.play_arrow,
                                                    size: 18,
                                                  ),
                                                  label: const Text(
                                                    'Lanjut Membaca',
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: OutlinedButton.icon(
                                                  onPressed: _openJadwal,
                                                  icon: const Icon(
                                                    Icons.event_note,
                                                    size: 18,
                                                  ),
                                                  label: const Text(
                                                    'Lihat Jadwal',
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (p.isOverdue ||
                                      _hasLate(
                                        _todaySessions,
                                        p.todayDayNumber,
                                      ))
                                    Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: Card(
                                        color:
                                            Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? AppColors.darkDangerSoft
                                            : AppColors.dangerSoft,
                                        child: Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Ada sesi tertinggal / terlambat',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.danger,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              const Text(
                                                'Kamu bisa bagi ulang sisa halaman ke sisa hari yang ada.',
                                              ),
                                              const SizedBox(height: 8),
                                              ElevatedButton.icon(
                                                onPressed: _reschedule,
                                                icon: const Icon(Icons.refresh),
                                                label: const Text(
                                                  'Jadwal Ulang Sisa Bacaan',
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: 16),
                                  _todaySection(p),
                                ] else
                                  Card(
                                    color: scheme.secondaryContainer,
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.flag_outlined,
                                            size: 48,
                                            color: scheme.primary,
                                          ),
                                          const SizedBox(height: 8),
                                          const Text(
                                            'Belum ada target khatam',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          const Text(
                                            'Buat target agar sistem membagi jadwal baca otomatis.',
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: 12),
                                          SizedBox(
                                            width: double.infinity,
                                            child: ElevatedButton.icon(
                                              onPressed: _openBuatJadwal,
                                              icon: const Icon(Icons.add),
                                              label: const Text(
                                                'Buat Target Khatam',
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 12),
                                AnimatedBuilder(
                                  animation: SettingsService.instance,
                                  builder: (context, _) {
                                    final last =
                                        SettingsService.instance.lastReadLabel;
                                    if (last.isEmpty)
                                      return const SizedBox.shrink();
                                    return Card(
                                      color: scheme.secondaryContainer,
                                      shape: RoundedRectangleBorder(
                                        side: BorderSide(
                                          color: scheme.primary,
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: ListTile(
                                        leading: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: scheme.primary,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.flag,
                                            color: scheme.onPrimary,
                                          ),
                                        ),
                                        title: const Text(
                                          'Lanjutkan Bacaan Terakhir',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        subtitle: Text(
                                          '$last\n${SettingsService.instance.lastReadJadwalLabel}',
                                        ),
                                        isThreeLine: true,
                                        trailing: const Icon(
                                          Icons.arrow_forward_ios,
                                          size: 16,
                                        ),
                                        onTap: _openLanjutBaca,
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Navigasi Cepat',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const SettingsScreen(),
                                        ),
                                      ).then((_) => _load()),
                                      child: const Text('Atur'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                if (_surahIndexLoading)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                else
                                  Builder(
                                    builder: (context) {
                                      final ids = SettingsService
                                          .instance
                                          .quickSurahIds;
                                      if (ids.isEmpty) {
                                        return Card(
                                          child: ListTile(
                                            leading: Icon(
                                              Icons.bolt_outlined,
                                              color: scheme.primary,
                                            ),
                                            title: const Text(
                                              'Belum ada surah cepat',
                                            ),
                                            subtitle: const Text(
                                              'Atur di Pengaturan untuk menampilkan surah pilihan.',
                                            ),
                                            onTap: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const SettingsScreen(),
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                      final selected = ids
                                          .map((id) => _surahIndex[id])
                                          .whereType<Map<String, dynamic>>()
                                          .toList();
                                      if (selected.isEmpty) {
                                        return const Card(
                                          child: Padding(
                                            padding: EdgeInsets.all(16),
                                            child: Text(
                                              'Surah pilihan tidak ditemukan.',
                                            ),
                                          ),
                                        );
                                      }
                                      return Column(
                                        children: selected.map((s) {
                                          final name = (s['name_latin'] ?? '')
                                              .toString();
                                          final id = s['id'] as int;
                                          final start = s['startPage'] as int;
                                          final end = s['endPage'] as int;
                                          final ayat = s['totalVerses'] as int;
                                          final range = start == end
                                              ? 'Hal $start'
                                              : 'Hal $start - $end';
                                          return _jadwalTile(
                                            title: '$id. $name',
                                            subtitle: '$range • $ayat ayat',
                                            onTap: () => _openQuickSurah(s),
                                          );
                                        }).toList(),
                                      );
                                    },
                                  ),
                                const SizedBox(height: 24),
                                Center(
                                  child: Text(
                                    'Khatmilku • Semoga istiqomah',
                                    style: TextStyle(
                                      color: scheme.onSurfaceVariant,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  bool _hasLate(List<KhatamSession> today, int todayDay) {
    if (_progress == null) return false;
    return today.any((s) => s.status == 'TERLAMBAT') ||
        (todayDay > 1 &&
            _progress!.remainingPages > 0 &&
            _progress!.percent < (todayDay / _progress!.target.totalDays));
  }

  Widget _todaySection(KhatamProgress p) {
    final day = p.todayDayNumber.clamp(1, p.target.totalDays);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Jadwal Hari Ini (Hari $day)',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: _openJadwal,
              child: const Text('Lihat semua'),
            ),
          ],
        ),
        if (_todaySessions.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Tidak ada sesi untuk hari ini.'),
            ),
          )
        else
          ..._todaySessions.map(
            (s) => Card(
              child: ListTile(
                leading: Icon(
                  s.status == 'SELESAI'
                      ? Icons.check_circle
                      : (s.status == 'TERLAMBAT'
                            ? Icons.warning_amber_rounded
                            : Icons.radio_button_unchecked),
                  color: s.status == 'SELESAI'
                      ? Theme.of(context).colorScheme.primary
                      : (s.status == 'TERLAMBAT'
                            ? AppColors.danger
                            : Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                title: Text(
                  'Sesi ${s.sessionNumber} (${s.sessionLabel})',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Hal ${s.startPage} - ${s.endPage} • ${s.status}',
                ),
                trailing: Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => _openSession(s),
                      child: const Text('Mulai'),
                    ),
                    Checkbox(
                      value: s.status == 'SELESAI',
                      onChanged: (_) => _toggleSession(s),
                    ),
                  ],
                ),
                onTap: () => _openSession(s),
              ),
            ),
          ),
      ],
    );
  }

  Widget _menuCard({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _jadwalTile({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
          child: Icon(Icons.book, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
