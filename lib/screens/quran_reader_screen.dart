import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import 'quran_detail_screen.dart';
import 'quran_page_screen.dart';
import 'settings_screen.dart';
import '../services/settings_service.dart';

class QuranReaderScreen extends StatefulWidget {
  final AppDatabase db;
  const QuranReaderScreen({super.key, required this.db});

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _surahs = [];
  List<Map<String, dynamic>> _filteredSurahs = [];
  List<Map<String, dynamic>> _juzs = [];
  List<Map<String, dynamic>> _filteredJuzs = [];
  bool _isLoading = true;
  final _searchCtrl = TextEditingController();
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabChange);
    _loadQuran();
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) return;
    if (!mounted) return;
    _searchCtrl.clear();
    _onSearch('');
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadQuran() async {
    try {
      final raw = await rootBundle.loadString('assets/data/quran.json');
      final decoded = json.decode(raw);

      List list = [];
      if (decoded is Map && decoded['surahs'] is List) {
        list = decoded['surahs'];
      } else if (decoded is List) {
        list = decoded;
      }

      final surahs = list
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final juzs = _buildJuzIndex(surahs);
      setState(() {
        _surahs = surahs;
        _filteredSurahs = surahs;
        _juzs = juzs;
        _filteredJuzs = juzs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal load quran.json: $e')));
    }
  }

  List<Map<String, dynamic>> _buildJuzIndex(List<Map<String, dynamic>> surahs) {
    final Map<int, Map<String, dynamic>> byJuz = {};
    for (final s in surahs) {
      final surahId = (s['id'] as int?) ?? 0;
      final surahName = (s['name_latin'] ?? '').toString();
      final ayahs = (s['ayahs'] as List?) ?? const [];
      for (final a in ayahs) {
        final ayah = Map<String, dynamic>.from(a as Map);
        final juz = (ayah['juz'] as int?) ?? 0;
        final page = (ayah['page'] as int?) ?? 0;
        final verse = (ayah['verse_number'] as int?) ?? 0;
        if (juz <= 0 || page <= 0) continue;
        final rec = byJuz.putIfAbsent(juz, () {
          return <String, dynamic>{
            'juz': juz,
            'startPage': page,
            'endPage': page,
            'startSurah': surahName,
            'startSurahId': surahId,
            'startVerse': verse,
            'endSurah': surahName,
            'endVerse': verse,
          };
        });
        if (page < (rec['startPage'] as int)) {
          rec['startPage'] = page;
          rec['startSurah'] = surahName;
          rec['startSurahId'] = surahId;
          rec['startVerse'] = verse;
        }
        if (page > (rec['endPage'] as int)) {
          rec['endPage'] = page;
          rec['endSurah'] = surahName;
          rec['endVerse'] = verse;
        }
      }
    }
    final list = byJuz.values.toList()
      ..sort((a, b) => (a['juz'] as int).compareTo(b['juz'] as int));
    return list;
  }

  void _onSearch(String q) {
    final query = q.toLowerCase().trim();
    setState(() {
      if (_tabController.index == 0) {
        if (query.isEmpty) {
          _filteredSurahs = _surahs;
        } else {
          _filteredSurahs = _surahs.where((s) {
            final latin = (s['name_latin'] ?? '').toString().toLowerCase();
            final id = (s['id'] ?? '').toString();
            return latin.contains(query) || id == query;
          }).toList();
        }
      } else {
        if (query.isEmpty) {
          _filteredJuzs = _juzs;
        } else {
          final numQuery = int.tryParse(query.replaceAll(RegExp(r'[^0-9]'), ''));
          _filteredJuzs = _juzs.where((j) {
            final juz = j['juz'] as int;
            final label = 'juz $juz';
            if (numQuery != null) return juz == numQuery;
            return label.contains(query) || '$juz'.contains(query);
          }).toList();
        }
      }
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

  int _surahStartPage(Map<String, dynamic> surah) {
    final ayahs = (surah['ayahs'] as List?) ?? const [];
    int? minPage;
    for (final a in ayahs) {
      final p = ((a as Map)['page'] as int?) ?? 0;
      if (p <= 0) continue;
      if (minPage == null || p < minPage) minPage = p;
    }
    return minPage ?? 1;
  }

  int _surahEndPage(Map<String, dynamic> surah) {
    final ayahs = (surah['ayahs'] as List?) ?? const [];
    int maxPage = 1;
    for (final a in ayahs) {
      final p = ((a as Map)['page'] as int?) ?? 0;
      if (p > maxPage) maxPage = p;
    }
    return maxPage;
  }

  void _openSurah(Map<String, dynamic> s) {
    final mode = SettingsService.instance.readingMode;
    if (mode == 'page') {
      final start = _surahStartPage(s);
      final end = _surahEndPage(s);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => QuranPageScreen(
            db: widget.db,
            startPage: start,
            endPage: end,
            label: (s['name_latin'] ?? 'Surah').toString(),
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => QuranDetailScreen(db: widget.db, surah: s),
        ),
      );
    }
  }

  void _openJuz(Map<String, dynamic> j) {
    final juz = j['juz'] as int;
    final start = j['startPage'] as int;
    final end = j['endPage'] as int;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuranPageScreen(
          db: widget.db,
          startPage: start,
          endPage: end,
          label: 'Juz $juz',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Al-Qur'an"),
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
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Per Surat'),
            Tab(text: 'Per Juz'),
          ],
        ),
      ),
      body: AnimatedBuilder(
        animation: SettingsService.instance,
        builder: (context, _) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _searchCtrl,
                onChanged: _onSearch,
                decoration: InputDecoration(
                  hintText: _tabController.index == 0
                      ? 'Cari surah... misal: Al-Faatiha / 1'
                      : 'Cari juz... misal: 1 / 30',
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildSurahList(context),
                  _buildJuzList(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurahList(BuildContext context) {
    if (_filteredSurahs.isEmpty) {
      return const Center(child: Text('Surah tidak ditemukan'));
    }
    return ListView.builder(
      itemCount: _filteredSurahs.length,
      itemBuilder: (context, i) {
        final s = _filteredSurahs[i];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
            child: Text(
              '${s['id']}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          title: Text(
            s['name_latin']?.toString() ?? '-',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            '${s['name_translation'] ?? ''} • ${s['total_verses'] ?? 0} ayat • ${s['revelation_place'] ?? ''}',
          ),
          trailing: Text(
            s['name_arabic']?.toString() ?? '',
            style: SettingsService.instance.arabicStyle(
              size: 22,
              height: 1.2,
            ),
          ),
          onTap: () => _openSurah(s),
        );
      },
    );
  }

  Widget _buildJuzList(BuildContext context) {
    if (_filteredJuzs.isEmpty) {
      return const Center(child: Text('Juz tidak ditemukan'));
    }
    return ListView.builder(
      itemCount: _filteredJuzs.length,
      itemBuilder: (context, i) {
        final j = _filteredJuzs[i];
        final juz = j['juz'] as int;
        final startPage = j['startPage'] as int;
        final endPage = j['endPage'] as int;
        final startSurah = (j['startSurah'] ?? '').toString();
        final endSurah = (j['endSurah'] ?? '').toString();
        final range = startSurah == endSurah
            ? startSurah
            : '$startSurah - $endSurah';
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
            child: Text(
              '$juz',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          title: Text(
            'Juz $juz',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text('Hal. $startPage-$endPage • $range'),
          trailing: Icon(
            Icons.chevron_right,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          onTap: () => _openJuz(j),
        );
      },
    );
  }
}
