import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import 'quran_detail_screen.dart';
import 'settings_screen.dart';
import '../services/settings_service.dart';

class QuranReaderScreen extends StatefulWidget {
  final AppDatabase db;
  const QuranReaderScreen({super.key, required this.db});

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  List<Map<String, dynamic>> _surahs = [];
  List<Map<String, dynamic>> _filtered = [];
  bool _isLoading = true;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadQuran();
  }

  @override
  void dispose() {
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
      setState(() {
        _surahs = surahs;
        _filtered = surahs;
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

  void _onSearch(String q) {
    final query = q.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _filtered = _surahs;
      } else {
        _filtered = _surahs.where((s) {
          final latin = (s['name_latin'] ?? '').toString().toLowerCase();
          final id = (s['id'] ?? '').toString();
          return latin.contains(query) || id == query;
        }).toList();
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Al-Qur\'an'),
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
      body: AnimatedBuilder(
        animation: SettingsService.instance,
        builder: (context, _) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _searchCtrl,
                onChanged: _onSearch,
                decoration: const InputDecoration(
                  hintText: 'Cari surah... misal: Al-Faatiha / 1',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(
              child: _filtered.isEmpty
                  ? const Center(child: Text('Surah tidak ditemukan'))
                  : ListView.builder(
                      itemCount: _filtered.length,
                      itemBuilder: (context, i) {
                        final s = _filtered[i];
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
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  QuranDetailScreen(db: widget.db, surah: s),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
