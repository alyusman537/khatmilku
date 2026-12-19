import 'dart:convert';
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
  const QuranPageScreen({
    super.key,
    required this.db,
    required this.startPage,
    required this.endPage,
    required this.label,
  });

  @override
  State<QuranPageScreen> createState() => _QuranPageScreenState();
}

class _QuranPageScreenState extends State<QuranPageScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final raw = await rootBundle.loadString('assets/data/quran.json');
    final decoded = json.decode(raw);
    final List surahs = decoded['surahs'] as List;

    final List<Map<String, dynamic>> out = [];
    for (final s in surahs) {
      final surah = Map<String, dynamic>.from(s as Map);
      for (final a in (surah['ayahs'] as List)) {
        final ayah = Map<String, dynamic>.from(a as Map);
        final page = (ayah['page'] as int?) ?? 0;
        if (page >= widget.startPage && page <= widget.endPage) {
          out.add({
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
    if (!mounted) return;
    setState(() {
      _items = out;
      _loading = false;
    });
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
    final settings = SettingsService.instance;
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.label} • Hal ${widget.startPage}-${widget.endPage}'),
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
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('Ayat untuk halaman ini tidak ditemukan'))
              : AnimatedBuilder(
                  animation: settings,
                  builder: (context, _) => ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _items.length,
                    itemBuilder: (context, i) {
                      final it = _items[i];
                      final showSurahHeader = i == 0 || _items[i - 1]['surahName'] != it['surahName'];
                      final arab = it['arab']?.toString() ?? '';
                      final latin = it['latin']?.toString() ?? '';
                      final trans = it['trans']?.toString() ?? '';

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showSurahHeader)
                            Padding(
                              padding: const EdgeInsets.only(top: 8, bottom: 12),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        it['surahName'].toString(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      it['surahArabic'].toString(),
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontFamily: 'Uthmanic',
                                        fontSize: settings.arabicFontSize * 0.7,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      CircleAvatar(radius: 15, child: Text('${it['verse']}')),
                                      Text(
                                        'Juz ${it['juz']} • Hal ${it['page']}',
                                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  // === ARAB - FONT UTHMANIC + SIZE ===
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
                                    const SizedBox(height: 8),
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
                          ),
                        ],
                      );
                    },
                  ),
                ),
    );
  }
}