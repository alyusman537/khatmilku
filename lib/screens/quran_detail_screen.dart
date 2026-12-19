import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../services/settings_service.dart';
import 'settings_screen.dart';

class QuranDetailScreen extends StatefulWidget {
  final AppDatabase db;
  final Map<String, dynamic> surah;
  const QuranDetailScreen({super.key, required this.db, required this.surah});

  @override
  State<QuranDetailScreen> createState() => _QuranDetailScreenState();
}

class _QuranDetailScreenState extends State<QuranDetailScreen> {
  final Map<int, bool> _bookmarkCache = {};

  // ===== SESUAI JSON KAMU =====
  int get _surahId => (widget.surah['id'] as int?) ?? 0;
  String get _nameLatin => widget.surah['name_latin']?.toString() ?? 'Surah $_surahId';
  String get _nameArabic => widget.surah['name_arabic']?.toString() ?? '';
  String get _translation => widget.surah['name_translation']?.toString() ?? '';
  String get _place => widget.surah['revelation_place']?.toString() ?? '';

  List<Map<String, dynamic>> get _ayahs {
    final raw = widget.surah['ayahs'] as List? ?? [];
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
  // =============================

  Future<bool> _isBookmarked(int verseNumber) async {
    if (_bookmarkCache.containsKey(verseNumber)) return _bookmarkCache[verseNumber]!;
    final res = await (widget.db.select(widget.db.bookmarks)
          ..where((b) => b.surahNumber.equals(_surahId) & b.ayahNumber.equals(verseNumber)))
        .getSingleOrNull();
    _bookmarkCache[verseNumber] = res != null;
    return res != null;
  }

  Future<void> _toggleBookmark(Map<String, dynamic> ayah) async {
    final verseNumber = (ayah['verse_number'] as int?) ?? 0;
    final page = (ayah['page'] as int?) ?? 0;

    final existing = await (widget.db.select(widget.db.bookmarks)
          ..where((b) => b.surahNumber.equals(_surahId) & b.ayahNumber.equals(verseNumber)))
        .getSingleOrNull();

    if (existing != null) {
      await (widget.db.delete(widget.db.bookmarks)..where((b) => b.id.equals(existing.id))).go();
      _bookmarkCache[verseNumber] = false;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bookmark dihapus')));
    } else {
      await widget.db.into(widget.db.bookmarks).insert(
            BookmarksCompanion(
              surahNumber: Value(_surahId),
              surahName: Value(_nameLatin),
              ayahNumber: Value(verseNumber),
              page: Value(page),
              note: const Value(''),
              createdAt: Value(DateTime.now()),
            ),
          );
      _bookmarkCache[verseNumber] = true;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bookmark: $_nameLatin : $verseNumber')),
      );
    }
    setState(() {});
  }

  void _goHome() {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  void _goSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ayahs = _ayahs;
    final settings = SettingsService.instance;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_nameLatin),
            Text(
              '$_translation • ${ayahs.length} ayat • $_place',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: 'Home / Dashboard',
            onPressed: _goHome,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Pengaturan',
            onPressed: _goSettings,
          ),
          if (_nameArabic.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Text(
                  _nameArabic,
                  style: TextStyle(fontFamily: 'Uthmanic', fontSize: settings.arabicFontSize * 0.8),
                ),
              ),
            ),
        ],
      ),
      body: AnimatedBuilder(
        animation: settings,
        builder: (context, _) {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: ayahs.length,
            itemBuilder: (context, i) {
              final ayah = ayahs[i];
              final verseNumber = (ayah['verse_number'] as int?) ?? i + 1;
              final arab = ayah['text_arabic']?.toString() ?? '';
              final latin = ayah['text_latin']?.toString() ?? '';
              final trans = ayah['translation_id']?.toString() ?? '';
              final juz = ayah['juz']?.toString() ?? '';
              final page = ayah['page']?.toString() ?? '';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(radius: 16, child: Text('$verseNumber')),
                              const SizedBox(width: 8),
                              Text('Juz $juz • Hal $page', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                            ],
                          ),
                          FutureBuilder<bool>(
                            future: _isBookmarked(verseNumber),
                            builder: (c, snap) {
                              final marked = snap.data ?? false;
                              return IconButton(
                                icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border,
                                    color: marked ? Colors.green : Colors.grey),
                                onPressed: () => _toggleBookmark(ayah),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // === ARAB - FONT UTHMANIC + SIZE DARI SETTING ===
                      Text(
                        arab,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontFamily: 'Uthmanic',
                          fontSize: settings.arabicFontSize,
                          height: 1.9,
                        ),
                      ),
                      // === LATIN - HIDE / UNHIDE + SIZE ===
                      if (latin.isNotEmpty && settings.showLatin) ...[
                        const SizedBox(height: 10),
                        Text(
                          latin,
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            color: Colors.green,
                            fontSize: settings.latinFontSize,
                          ),
                        ),
                      ],
                      // === TERJEMAHAN - HIDE / UNHIDE + SIZE ===
                      if (trans.isNotEmpty && settings.showTranslation) ...[
                        const SizedBox(height: 8),
                        const Divider(),
                        Text(
                          trans,
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: settings.translationFontSize,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}