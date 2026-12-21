import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsService.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: 'Home / Dashboard',
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: settings,
        builder: (context, _) {
          final isDark = settings.themeMode == ThemeMode.dark;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // === TAMPILAN ===
              const Text('Tampilan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Mode Gelap (Dark Mode)'),
                      subtitle: Text(isDark ? 'Aktif - Dark' : 'Nonaktif - Light'),
                      secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: Theme.of(context).colorScheme.primary),
                      value: isDark,
                      onChanged: (v) => settings.setThemeMode(v ? ThemeMode.dark : ThemeMode.light),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.palette),
                      title: const Text('Tema'),
                      trailing: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode)),
                          ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode)),
                        ],
                        selected: {settings.themeMode},
                        onSelectionChanged: (s) => settings.setThemeMode(s.first),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // === QUR'AN: HIDE / UNHIDE ===
              const Text('Al-Qur\'an', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Tampilkan Terjemahan'),
                      subtitle: const Text('Terjemahan Indonesia'),
                      secondary: Icon(Icons.translate, color: Theme.of(context).colorScheme.primary),
                      value: settings.showTranslation,
                      onChanged: (v) => settings.setShowTranslation(v),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Tampilkan Transliterasi Latin'),
                      subtitle: const Text('Teks latin - Bismillaahir...'),
                      secondary: Icon(Icons.text_fields, color: Theme.of(context).colorScheme.primary),
                      value: settings.showLatin,
                      onChanged: (v) => settings.setShowLatin(v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // === MODE BACA ===
              const Text('Mode Baca', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    RadioListTile<String>(
                      title: const Text('Daftar ayat (lama)'),
                      subtitle: const Text('Scroll vertikal seperti biasa'),
                      secondary: Icon(Icons.view_agenda_outlined, color: Theme.of(context).colorScheme.primary),
                      value: 'list',
                      groupValue: settings.readingMode,
                      onChanged: (v) => settings.setReadingMode(v!),
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      title: const Text('Per halaman (mushaf)'),
                      subtitle: const Text('Geser kiri/kanan pindah halaman, atas/bawah scroll isi halaman'),
                      secondary: Icon(Icons.menu_book_outlined, color: Theme.of(context).colorScheme.primary),
                      value: 'page',
                      groupValue: settings.readingMode,
                      onChanged: (v) => settings.setReadingMode(v!),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // === NAVIGASI CEPAT (SURAH PILIHAN) ===
              const Text('Navigasi Cepat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: Icon(Icons.bolt, color: Theme.of(context).colorScheme.primary),
                  title: const Text('Surah pilihan di Beranda'),
                  subtitle: Text(settings.quickSurahIds.isEmpty
                      ? 'Belum ada surah dipilih'
                      : '${settings.quickSurahIds.length} surah dipilih'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final result = await Navigator.push<List<int>>(
                      context,
                      MaterialPageRoute(builder: (_) => QuickSurahPickerScreen(initialSelected: settings.quickSurahIds)),
                    );
                    if (result != null) {
                      await settings.setQuickSurahIds(result);
                    }
                  },
                ),
              ),
              const SizedBox(height: 20),

              // === PILIH FONT ARAB - GOOGLE FONTS ===
              const Text('Font Arab', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    RadioListTile<String>(
                      title: const Text(
                        'Amiri Quran',
                        style: TextStyle(fontFamily: 'Amiri Quran', fontSize: 24, height: 1.4),
                      ),
                      subtitle: const Text('Klasik, mirip mushaf Uthmani'),
                      value: 'Amiri Quran',
                      groupValue: settings.arabicFont,
                      onChanged: (v) => settings.setArabicFont(v!),
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      title: const Text(
                        'Scheherazade New',
                        style: TextStyle(fontFamily: 'Scheherazade New', fontSize: 24, height: 1.4),
                      ),
                      subtitle: const Text('Bersih & modern, mudah dibaca'),
                      value: 'Scheherazade New',
                      groupValue: settings.arabicFont,
                      onChanged: (v) => settings.setArabicFont(v!),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // === UKURAN FONT ===
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Ukuran Font', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    onPressed: () => settings.resetFontSize(),
                    icon: const Icon(Icons.restart_alt, size: 18),
                    label: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // ARAB
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Teks Arab (${settings.arabicFont})', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Chip(label: Text('${settings.arabicFontSize.toInt()}')),
                        ],
                      ),
                      Slider(
                        value: settings.arabicFontSize,
                        min: 18,
                        max: 40,
                        divisions: 22,
                        label: settings.arabicFontSize.toInt().toString(),
                        onChanged: (v) => settings.setArabicFontSize(v),
                      ),
                      // LATIN
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Teks Latin', style: TextStyle(fontWeight: FontWeight.bold)),
                          Chip(label: Text('${settings.latinFontSize.toInt()}')),
                        ],
                      ),
                      Slider(
                        value: settings.latinFontSize,
                        min: 10,
                        max: 22,
                        divisions: 12,
                        label: settings.latinFontSize.toInt().toString(),
                        onChanged: (v) => settings.setLatinFontSize(v),
                      ),
                      // TERJEMAHAN
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Terjemahan', style: TextStyle(fontWeight: FontWeight.bold)),
                          Chip(label: Text('${settings.translationFontSize.toInt()}')),
                        ],
                      ),
                      Slider(
                        value: settings.translationFontSize,
                        min: 11,
                        max: 22,
                        divisions: 11,
                        label: settings.translationFontSize.toInt().toString(),
                        onChanged: (v) => settings.setTranslationFontSize(v),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // === PRATINJAU ===
              const Text('Pratinjau', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                        textAlign: TextAlign.right,
                        style: settings.arabicStyle(),
                      ),
                      if (settings.showLatin) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Bismillaahir Rahmaanir Raheem',
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: settings.latinFontSize,
                          ),
                        ),
                      ],
                      if (settings.showTranslation) ...[
                        const SizedBox(height: 8),
                        const Divider(),
                        Text(
                          'Dengan menyebut nama Allah Yang Maha Pemurah lagi Maha Penyayang.',
                          style: TextStyle(fontSize: settings.translationFontSize),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // === INFO ===
              Card(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Font Arab memakai Google Fonts (Amiri Quran & Scheherazade New). Butuh internet saat pertama kali dipakai, setelah itu tersimpan otomatis.',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
class QuickSurahPickerScreen extends StatefulWidget {
  final List<int> initialSelected;
  const QuickSurahPickerScreen({super.key, required this.initialSelected});

  @override
  State<QuickSurahPickerScreen> createState() => _QuickSurahPickerScreenState();
}

class _QuickSurahPickerScreenState extends State<QuickSurahPickerScreen> {
  List<Map<String, dynamic>> _surahs = [];
  List<Map<String, dynamic>> _filtered = [];
  late Set<int> _selected;
  bool _loading = true;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSelected.toSet();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final raw = await rootBundle.loadString('assets/data/quran.json');
    final decoded = json.decode(raw);
    final List list = decoded is Map && decoded['surahs'] is List
        ? decoded['surahs'] as List
        : (decoded is List ? decoded : const []);
    final surahs = list.map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      return {
        'id': (m['id'] as int?) ?? 0,
        'name_latin': (m['name_latin'] ?? '').toString(),
        'name_arabic': (m['name_arabic'] ?? '').toString(),
        'name_translation': (m['name_translation'] ?? '').toString(),
        'total_verses': (m['total_verses'] ?? 0) as int,
      };
    }).toList();
    if (!mounted) return;
    setState(() {
      _surahs = surahs;
      _filtered = surahs;
      _loading = false;
    });
  }

  void _onSearch(String q) {
    final query = q.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _filtered = _surahs;
      } else {
        _filtered = _surahs.where((s) {
          final latin = (s['name_latin'] as String).toLowerCase();
          final trans = (s['name_translation'] as String).toLowerCase();
          final id = s['id'].toString();
          return latin.contains(query) || trans.contains(query) || id == query;
        }).toList();
      }
    });
  }

  void _save() {
    final ordered = _surahs
        .where((s) => _selected.contains(s['id'] as int))
        .map((s) => s['id'] as int)
        .toList();
    Navigator.pop(context, ordered);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Surah Cepat'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('SIMPAN', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: _onSearch,
                    decoration: const InputDecoration(
                      hintText: 'Cari surah... (nama / nomor)',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Row(
                    children: [
                      Text('${_selected.length} dipilih', style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
                      const Spacer(),
                      TextButton(onPressed: () => setState(() => _selected.clear()), child: const Text('Kosongkan')),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    itemCount: _filtered.length,
                    itemBuilder: (context, i) {
                      final s = _filtered[i];
                      final id = s['id'] as int;
                      final checked = _selected.contains(id);
                      return CheckboxListTile(
                        value: checked,
                        onChanged: (v) {
                          setState(() {
                            if (v == true) {
                              _selected.add(id);
                            } else {
                              _selected.remove(id);
                            }
                          });
                        },
                        secondary: CircleAvatar(
                          backgroundColor: scheme.secondaryContainer,
                          child: Text('$id', style: TextStyle(fontWeight: FontWeight.bold, color: scheme.primary, fontSize: 12)),
                        ),
                        title: Text(s['name_latin'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${s['name_translation']} • ${s['total_verses']} ayat'),
                        controlAffinity: ListTileControlAffinity.trailing,
                      );
                    },
                  ),
                ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text('Simpan (${_selected.length} surah)'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ),
        ),
      ),
    );
  }
}
