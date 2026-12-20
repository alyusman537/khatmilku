import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import '../services/settings_service.dart';
import 'settings_screen.dart';

class QuranPageScreen extends StatefulWidget {
  final AppDatabase db;
  final int startPage;
  final int endPage;
  final String label;
  final int? sessionId;
  const QuranPageScreen({super.key, required this.db, required this.startPage, required this.endPage, required this.label, this.sessionId});
  @override
  State<QuranPageScreen> createState() => _QuranPageScreenState();
}

class _QuranPageScreenState extends State<QuranPageScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  final ScrollController _scrollController = ScrollController();

  // === PERBAIKAN: Simpan bookmark di Set, bukan FutureBuilder ===
  // Key: "surahId_verse" contoh "2_255"
  Set<String> _bookmarkedKeys = {};
  String? _lastReadKey;

  String _keyFor(Map<String, dynamic> it) => '${it['surahId']}_${it['verse']}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final raw = await rootBundle.loadString('assets/data/quran.json');
    final decoded = json.decode(raw);
    final List surahs = decoded['surahs'] as List;
    final List<Map<String, dynamic>> out = [];
    for (final s in surahs) {
      final surah = Map<String, dynamic>.from(s as Map);
      final surahId = (surah['id'] as int?) ?? 0;
      for (final a in (surah['ayahs'] as List)) {
        final ayah = Map<String, dynamic>.from(a as Map);
        final page = (ayah['page'] as int?) ?? 0;
        if (page >= widget.startPage && page <= widget.endPage) {
          out.add({
            'surahId': surahId,
            'surahName': surah['name_latin'],
            'surahArabic': surah['name_arabic'],
            'verse': ayah['verse_number'],
            'arab': ayah['text_arabic'],
            'latin': ayah['text_latin'],
            'trans': ayah['translation_id'],
            'page': page,
            'juz': ayah['juz'],
          });
        }
      }
    }

    // === LOAD SEMUA BOOKMARK SEKALI SAJA ===
    final allBookmarks = await widget.db.select(widget.db.bookmarks).get();
    final Set<String> keys = {};
    for (final b in allBookmarks) {
      keys.add('${b.surahNumber}_${b.ayahNumber}');
    }

    // === LOAD POSISI TERAKHIR DIBACA ===
    final settings = SettingsService.instance;
    await settings.loadLastRead();
    String? lastKey;
    if (settings.lastReadSurah.isNotEmpty) {
      // Cari item yang sama dengan last read
      for (final it in out) {
        if (it['surahName'].toString() == settings.lastReadSurah &&
            it['verse'] == settings.lastReadAyah &&
            it['page'] == settings.lastReadPage) {
          lastKey = _keyFor(it);
          break;
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _items = out;
      _bookmarkedKeys = keys;
      _lastReadKey = lastKey;
      _loading = false;
    });
  }

  // === TOMBOL BOOKMARK - SUDAH DIPERBAIKI ===
  Future<void> _toggleBookmark(Map<String, dynamic> it, {bool askNote = false}) async {
    final key = _keyFor(it);
    final surahId = it['surahId'] as int;
    final verse = it['verse'] as int;
    final isMarked = _bookmarkedKeys.contains(key);

    if (isMarked) {
      final existing = await (widget.db.select(widget.db.bookmarks)
            ..where((b) => b.surahNumber.equals(surahId) & b.ayahNumber.equals(verse)))
          .getSingleOrNull();
      if (existing != null) {
        await (widget.db.delete(widget.db.bookmarks)..where((b) => b.id.equals(existing.id))).go();
      }
      setState(() => _bookmarkedKeys.remove(key));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bookmark dihapus')));
    } else {
      String note = '';
      if (askNote) {
        final controller = TextEditingController();
        final ok = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('Tandai Ayat'),
            content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Catatan (opsional)', border: OutlineInputBorder()), maxLines: 2),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('BATAL')),
              ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('SIMPAN')),
            ],
          ),
        );
        if (ok != true) return;
        note = controller.text.trim();
      }
      await widget.db.into(widget.db.bookmarks).insert(
            BookmarksCompanion(
              surahNumber: Value(surahId),
              surahName: Value(it['surahName'].toString()),
              ayahNumber: Value(verse),
              page: Value(it['page'] as int),
              note: Value(note),
              createdAt: Value(DateTime.now()),
            ),
          );
      setState(() => _bookmarkedKeys.add(key));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Bookmark: ${it['surahName']} : $verse')));
    }
  }

  // === TOMBOL BENDERA - TANDAI / HAPUS TERAKHIR DIBACA ===
  Future<void> _toggleLastRead(Map<String, dynamic> it) async {
    final key = _keyFor(it);
    if (_lastReadKey == key) {
      await SettingsService.instance.clearLastRead();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Penanda terakhir baca dihapus')),
      );
      setState(() => _lastReadKey = null);
      return;
    }

    await SettingsService.instance.saveLastRead(
      surahName: it['surahName'].toString(),
      ayahNumber: it['verse'] as int,
      page: it['page'] as int,
      label: widget.label,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Disimpan! Terakhir dibaca: ${it['surahName']} : ${it['verse']}'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
    setState(() => _lastReadKey = key);
  }

  void _goHome() => Navigator.popUntil(context, (route) => route.isFirst);
  void _goSettings() => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));

  @override
  Widget build(BuildContext context) {
    final settings = SettingsService.instance;
    final isSinglePage = widget.startPage == widget.endPage;
    return Scaffold(
      appBar: AppBar(
        title: Text(isSinglePage ? '${widget.label} • Hal ${widget.startPage}' : '${widget.label} • Hal ${widget.startPage}-${widget.endPage}'),
        actions: [
          IconButton(icon: const Icon(Icons.home), tooltip: 'Home / Dashboard', onPressed: _goHome),
          IconButton(icon: const Icon(Icons.settings), tooltip: 'Pengaturan', onPressed: _goSettings),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('Ayat untuk halaman ini tidak ditemukan'))
              : AnimatedBuilder(
                  animation: settings,
                  builder: (context, _) => ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _items.length + 1,
                    itemBuilder: (context, i) {
                      if (i == _items.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 16, bottom: 32),
                          child: Column(
                            children: [
                              const Divider(),
                              const SizedBox(height: 8),
                              Text(widget.sessionId != null ? 'Sudah selesai baca sesi ini?' : 'Selesai baca rentang halaman ini?', style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    if (widget.sessionId != null) {
                                      await (widget.db.update(widget.db.khatamSessions)..where((s) => s.id.equals(widget.sessionId!))).write(
                                        KhatamSessionsCompanion(status: const Value('SELESAI'), completedAt: Value(DateTime.now())),
                                      );
                                    }
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: const Text('Alhamdulillah, sesi ini ditandai selesai!'), backgroundColor: Theme.of(context).colorScheme.primary),
                                    );
                                    Navigator.pop(context, true);
                                  },
                                  icon: const Icon(Icons.check_circle),
                                  label: Text(widget.sessionId != null ? 'Tandai Sesi Selesai' : 'Selesai'),
                                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final it = _items[i];
                      final showSurahHeader = i == 0 || _items[i - 1]['surahName'] != it['surahName'];
                      final arab = it['arab']?.toString() ?? '';
                      final latin = it['latin']?.toString() ?? '';
                      final trans = it['trans']?.toString() ?? '';
                      final key = _keyFor(it);
                      final isMarked = _bookmarkedKeys.contains(key);
                      final isLastRead = _lastReadKey == key;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showSurahHeader)
                            Padding(
                              padding: const EdgeInsets.only(top: 8, bottom: 12),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(10)),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: Text(it['surahName'].toString(), style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontWeight: FontWeight.bold, fontSize: 16))),
                                    Text(it['surahArabic'].toString(), style: settings.arabicStyle(size: settings.arabicFontSize * 0.7, height: 1.2, color: Theme.of(context).colorScheme.onPrimary)),
                                  ],
                                ),
                              ),
                            ),
                          Card(
                            color: isLastRead ? Theme.of(context).colorScheme.secondaryContainer : null,
                            shape: isLastRead ? RoundedRectangleBorder(side: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5), borderRadius: BorderRadius.circular(12)) : null,
                            margin: const EdgeInsets.only(bottom: 12),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _toggleLastRead(it),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(children: [
                                        CircleAvatar(radius: 15, child: Text('${it['verse']}')),
                                        const SizedBox(width: 8),
                                        Text('Juz ${it['juz']} • Hal ${it['page']}', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
                                      ]),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          // BENDERA
                                          IconButton(
                                            icon: Icon(isLastRead ? Icons.flag : Icons.flag_outlined, color: isLastRead ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant),
                                            tooltip: isLastRead ? 'Hapus tanda terakhir baca' : 'Tandai terakhir dibaca',
                                            onPressed: () => _toggleLastRead(it),
                                          ),
                                          // BOOKMARK - SEKARANG TANPA FutureBuilder, LANGSUNG BISA DIKLIK
                                          IconButton(
                                            icon: Icon(isMarked ? Icons.bookmark : Icons.bookmark_border, color: isMarked ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant),
                                            tooltip: 'Bookmark ayat ini (tahan untuk tambah catatan)',
                                            onPressed: () => _toggleBookmark(it),
                                            onLongPress: () => _toggleBookmark(it, askNote: true),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  if (isLastRead)
                                    Container(
                                      margin: const EdgeInsets.only(top: 8, bottom: 4),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondaryContainer, borderRadius: BorderRadius.circular(8), border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2))),
                                      child: Row(children: [Icon(Icons.flag, size: 16, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 6), Text('Terakhir dibaca sampai sini', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface))]),
                                    ),
                                  const SizedBox(height: 10),
                                  Text(arab, textAlign: TextAlign.right, style: settings.arabicStyle()),
                                  if (latin.isNotEmpty && settings.showLatin) ...[
                                    const SizedBox(height: 8),
                                    Text(latin, style: TextStyle(fontStyle: FontStyle.italic, color: Theme.of(context).colorScheme.primary, fontSize: settings.latinFontSize)),
                                  ],
                                  if (trans.isNotEmpty && settings.showTranslation) ...[
                                    const SizedBox(height: 8),
                                    const Divider(),
                                    Text(trans, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: settings.translationFontSize, height: 1.5)),
                                  ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
    );
  }
}