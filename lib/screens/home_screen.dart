import 'package:flutter/material.dart';
import '../database/app_database.dart' hide KhatamTarget;
import '../models/khatam_target.dart';
import '../services/progress_service.dart';
import '../services/settings_service.dart';
import 'quran_page_screen.dart';
import 'quran_reader_screen.dart';
import 'bookmark_screen.dart';
import 'settings_screen.dart';
// === SESUAIKAN NAMA FILE PEMBUAT JADWAL KAMU ===
// Kalau file kamu namanya beda, ganti baris di bawah ini.
// Misal file kamu: create_target_screen.dart -> ganti importnya
import 'create_target_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppDatabase db;
  const HomeScreen({super.key, required this.db});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // === DARI KODE LAMA - JANGAN DIHAPUS ===
  KhatamTarget? _currentTarget;
  double _progress = 0;
  String _penilaian = '';
  int _sisaHari = 0;
  int _sisaHalaman = 0;
  int _streak = 0;
  bool _loadingTarget = true;

  @override
  void initState() {
    super.initState();
    SettingsService.instance.loadLastRead();
    _loadCurrentTarget();
  }

  // === DARI KODE LAMA ===
  Future<void> _loadCurrentTarget() async {
    final target = await ProgressService.getCurrentTarget();
    if (!mounted) return;
    if (target != null) {
      setState(() {
        _currentTarget = target;
        _progress = ProgressService.calculateProgress(target);
        _penilaian = ProgressService.getPenilaian(_progress, target);
        _sisaHari = ProgressService.getSisaHari(target);
        _sisaHalaman = ProgressService.getSisaHalaman(target);
        _streak = ProgressService.getStreak(target);
        _loadingTarget = false;
      });
    } else {
      setState(() {
        _currentTarget = null;
        _loadingTarget = false;
      });
    }
  }

  void _openLanjutBaca() {
    final settings = SettingsService.instance;
    if (settings.lastReadPage == 0) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuranPageScreen(
          db: widget.db,
          startPage: settings.lastReadPage,
          endPage: settings.lastReadPage,
          label: 'Lanjut Baca - ${settings.lastReadJadwalLabel}',
        ),
      ),
    ).then((_) => _loadCurrentTarget());
  }

  void _openJadwal(String label, int startPage, int endPage) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuranPageScreen(
          db: widget.db,
          startPage: startPage,
          endPage: endPage,
          label: label,
        ),
      ),
    ).then((_) => _loadCurrentTarget());
  }

  // === TOMBOL BUAT JADWAL - YANG HILANG KEMARIN ===
  Future<void> _openBuatJadwal() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateKhatamTargetScreen(db: widget.db),
      ),
    );
    // Kalau user berhasil buat jadwal, reload progress
    if (result == true) {
      _loadCurrentTarget();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsService.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Khatmilku'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark),
            tooltip: 'Bookmark',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BookmarkScreen(db: widget.db)),
            ),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openBuatJadwal,
        icon: const Icon(Icons.add),
        label: const Text('Buat Jadwal'),
        backgroundColor: Colors.green,
      ),
      body: AnimatedBuilder(
        animation: settings,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // === HEADER ===
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Assalamualaikum,', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const Text('Semangat Khatam!', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ', style: settings.arabicStyle(size: 20, height: 1.6, color: Colors.white)),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // === 1. PROGRES JADWAL KHATAMAN - DARI KODE LAMA, DIKEMBALIKAN ===
              if (_loadingTarget)
                const Card(child: Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator())))
              else if (_currentTarget != null)
                Column(
                  children: [
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Text(_currentTarget!.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(value: _progress, backgroundColor: Colors.grey[200], color: Colors.blue),
                            const SizedBox(height: 8),
                            Text('${(_progress * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text('Sisa: $_sisaHari Hari | Sisa: $_sisaHalaman Halaman | Streak: $_streak Hari'),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: _openLanjutBaca,
                                    icon: const Icon(Icons.play_arrow, size: 18),
                                    label: const Text('Lanjut Membaca'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookmarkScreen(db: widget.db))),
                                    icon: const Icon(Icons.bookmark, size: 18),
                                    label: const Text('Bookmark Saya'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            const Text('Penilaian', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text(_penilaian, style: const TextStyle(fontSize: 16, color: Colors.blue), textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                )
              else
                // === KALAU BELUM ADA TARGET - TAMPILKAN TOMBOL BUAT JADWAL ===
                Card(
                  color: Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Icon(Icons.flag_outlined, size: 48, color: Colors.blue),
                        const SizedBox(height: 8),
                        const Text('Belum ada target khatam', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text('Buat jadwal khatamanmu sekarang agar progres tercatat', textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _openBuatJadwal,
                            icon: const Icon(Icons.add),
                            label: const Text('Buat Jadwal Khatam'),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 8),

              // === 2. LANJUTKAN BACAAN TERAKHIR (BENDERA) ===
              AnimatedBuilder(
                animation: SettingsService.instance,
                builder: (context, _) {
                  final last = SettingsService.instance.lastReadLabel;
                  if (last.isEmpty) return const SizedBox.shrink();
                  return Card(
                    color: Colors.orange.shade50,
                    shape: RoundedRectangleBorder(side: const BorderSide(color: Colors.orange, width: 1), borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.flag, color: Colors.white),
                      ),
                      title: const Text('Lanjutkan Bacaan Terakhir', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('$last\n${SettingsService.instance.lastReadJadwalLabel}'),
                      isThreeLine: true,
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: _openLanjutBaca,
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // === 3. MENU CEPAT ===
              const Text('Menu', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: InkWell(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuranReaderScreen(db: widget.db))),
                        child: const Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(children: [Icon(Icons.menu_book, color: Colors.green, size: 32), SizedBox(height: 8), Text('Baca Qur\'an', style: TextStyle(fontWeight: FontWeight.bold))]),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Card(
                      child: InkWell(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookmarkScreen(db: widget.db))),
                        child: const Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(children: [Icon(Icons.bookmark, color: Colors.orange, size: 32), SizedBox(height: 8), Text('Bookmark', style: TextStyle(fontWeight: FontWeight.bold))]),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Card(
                      child: InkWell(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                        child: const Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(children: [Icon(Icons.settings, color: Colors.blue, size: 32), SizedBox(height: 8), Text('Pengaturan', style: TextStyle(fontWeight: FontWeight.bold))]),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // === 4. JADWAL KHATAMAN - JUZ ===
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Jadwal Khataman', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text('30 Juz • 604 Hal', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                ],
              ),
              const SizedBox(height: 8),
              _jadwalTile(title: 'Juz 1', subtitle: 'Al-Fatihah - Al-Baqarah • Hal 1 - 21', onTap: () => _openJadwal('Juz 1', 1, 21)),
              _jadwalTile(title: 'Juz 2', subtitle: 'Al-Baqarah • Hal 22 - 41', onTap: () => _openJadwal('Juz 2', 22, 41)),
              _jadwalTile(title: 'Juz 3', subtitle: 'Al-Baqarah - Ali Imran • Hal 42 - 61', onTap: () => _openJadwal('Juz 3', 42, 61)),
              _jadwalTile(title: 'Juz 30', subtitle: 'An-Naba - An-Nas • Hal 582 - 604', onTap: () => _openJadwal('Juz 30', 582, 604)),

              const SizedBox(height: 80), // ruang untuk FAB
              const Center(child: Text('Khatmilku • Semoga istiqomah', style: TextStyle(color: Colors.grey, fontSize: 12))),
            ],
          );
        },
      ),
    );
  }

  Widget _jadwalTile({required String title, required String subtitle, required VoidCallback onTap}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: Colors.green.shade100, child: const Icon(Icons.book, color: Colors.green)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}