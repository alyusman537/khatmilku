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
  final int? initialPage;
  const QuranPageScreen({
    super.key,
    required this.db,
    required this.startPage,
    required this.endPage,
    required this.label,
    this.sessionId,
    this.initialPage,
  });
  @override
  State<QuranPageScreen> createState() => _QuranPageScreenState();
}

class _QuranPageScreenState extends State<QuranPageScreen> {
  final Map<int, List<Map<String, dynamic>>> _pageItems = {};
  List<int> _pages = [];
  bool _loading = true;
  late PageController _pageController;
  int _currentPage = 1;

  Set<int> _bookmarkedPages = {};
  int? _lastReadPage;

  bool get _isFreeMode => widget.sessionId == null && widget.startPage == widget.endPage;
  int get _minPage => _isFreeMode ? 1 : widget.startPage;
  int get _maxPage => _isFreeMode ? 604 : widget.endPage;

  @override
  void initState() {
    super.initState();
    _currentPage = (widget.initialPage ?? widget.startPage).clamp(_minPage, _maxPage);
    _pageController = PageController(initialPage: 0);
    _load();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final raw = await rootBundle.loadString('assets/data/quran.json');
    final decoded = json.decode(raw);
    final List surahs = decoded['surahs'] as List;
    final Map<int, List<Map<String, dynamic>>> grouped = {};
    for (final s in surahs) {
      final surah = Map<String, dynamic>.from(s as Map);
      final surahId = (surah['id'] as int?) ?? 0;
      for (final a in (surah['ayahs'] as List)) {
        final ayah = Map<String, dynamic>.from(a as Map);
        final page = (ayah['page'] as int?) ?? 0;
        if (page < _minPage || page > _maxPage) continue;
        grouped.putIfAbsent(page, () => []).add({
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
    final pages = grouped.keys.toList()..sort();
    if (pages.isEmpty) {
      for (int p = _minPage; p <= _maxPage; p++) {
        pages.add(p);
      }
    }
    final allBookmarks = await widget.db.select(widget.db.bookmarks).get();
    final bookmarkedPages = <int>{};
    for (final b in allBookmarks) {
      if (b.page > 0) bookmarkedPages.add(b.page);
    }
    await SettingsService.instance.loadLastRead();
    final lastReadPage = SettingsService.instance.lastReadPage > 0 ? SettingsService.instance.lastReadPage : null;
    final initial = pages.contains(_currentPage) ? _currentPage : (pages.isNotEmpty ? pages.first : _minPage);
    final initialIndex = pages.indexOf(initial);
    if (!mounted) return;
    setState(() {
      _pageItems
        ..clear()
        ..addAll(grouped);
      _pages = pages;
      _bookmarkedPages = bookmarkedPages;
      _lastReadPage = lastReadPage;
      _currentPage = initial;
      _loading = false;
    });
    if (initialIndex > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pageController.hasClients) _pageController.jumpToPage(initialIndex);
      });
    }
  }

  List<Map<String, dynamic>> get _flatItems {
    final out = <Map<String, dynamic>>[];
    for (final p in _pages) {
      out.addAll(_pageItems[p] ?? const []);
    }
    return out;
  }

  Map<String, dynamic>? _firstAyahOfPage(int page) {
    final items = _pageItems[page];
    if (items == null || items.isEmpty) return null;
    return items.first;
  }

  Future<void> _toggleBookmarkForCurrentPage({bool askNote = false}) async {
    final page = _currentPage;
    final isMarked = _bookmarkedPages.contains(page);
    if (isMarked) {
      await (widget.db.delete(widget.db.bookmarks)..where((b) => b.page.equals(page))).go();
      setState(() => _bookmarkedPages.remove(page));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Bookmark halaman $page dihapus')));
      return;
    }

    String note = '';
    if (askNote) {
      final controller = TextEditingController();
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Tandai Halaman'),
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
    final first = _firstAyahOfPage(page);
    await widget.db.into(widget.db.bookmarks).insert(
      BookmarksCompanion(
        surahNumber: Value((first?['surahId'] as int?) ?? 0),
        surahName: Value((first?['surahName'] ?? 'Halaman $page').toString()),
        ayahNumber: Value((first?['verse'] as int?) ?? 1),
        page: Value(page),
        note: Value(note),
        createdAt: Value(DateTime.now()),
      ),
    );
    setState(() => _bookmarkedPages.add(page));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Bookmark disimpan: Halaman $page')));
  }

  Future<void> _toggleLastReadForCurrentPage() async {
    final page = _currentPage;
    if (_lastReadPage == page) {
      await SettingsService.instance.clearLastRead();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Penanda terakhir baca dihapus')));
      setState(() => _lastReadPage = null);
      return;
    }
    final first = _firstAyahOfPage(page);
    final surahName = (first?['surahName'] ?? 'Halaman $page').toString();
    final ayah = (first?['verse'] as int?) ?? 1;
    await SettingsService.instance.saveLastRead(
      surahName: surahName,
      ayahNumber: ayah,
      page: page,
      label: widget.label,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Disimpan! Terakhir dibaca: Halaman $page'), backgroundColor: Theme.of(context).colorScheme.primary),
    );
    setState(() => _lastReadPage = page);
  }

  void _goHome() => Navigator.popUntil(context, (route) => route.isFirst);
  void _goSettings() => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));

  @override
  Widget build(BuildContext context) {
    final settings = SettingsService.instance;
    final isPageMode = _isFreeMode || settings.readingMode == 'page';
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.label} • Hal $_currentPage'),
        actions: [
          IconButton(
            icon: Icon(_lastReadPage == _currentPage ? Icons.flag : Icons.flag_outlined),
            tooltip: _lastReadPage == _currentPage ? 'Hapus tanda terakhir baca halaman ini' : 'Tandai halaman ini sebagai terakhir dibaca',
            onPressed: _toggleLastReadForCurrentPage,
          ),
          IconButton(
            icon: Icon(_bookmarkedPages.contains(_currentPage) ? Icons.bookmark : Icons.bookmark_border),
            tooltip: 'Bookmark halaman ini (tahan untuk catatan)',
            onPressed: _toggleBookmarkForCurrentPage,
            onLongPress: () => _toggleBookmarkForCurrentPage(askNote: true),
          ),
          IconButton(icon: const Icon(Icons.home), tooltip: 'Home / Dashboard', onPressed: _goHome),
          IconButton(icon: const Icon(Icons.settings), tooltip: 'Pengaturan', onPressed: _goSettings),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _pages.isEmpty
              ? const Center(child: Text('Ayat untuk halaman ini tidak ditemukan'))
              : AnimatedBuilder(
                  animation: settings,
                  builder: (context, _) => isPageMode ? _buildPageMode(settings) : _buildListMode(settings),
                ),
    );
  }

  Widget _buildPageMode(SettingsService settings) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: PageView.builder(
        controller: _pageController,
        itemCount: _pages.length,
        onPageChanged: (i) => setState(() => _currentPage = _pages[i]),
        itemBuilder: (context, index) {
          final page = _pages[index];
          final items = _pageItems[page] ?? const [];
          final isLastPage = page == widget.endPage;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _pageHeader(page, items),
              ..._buildAyahCards(items, settings),
              if (widget.sessionId != null && isLastPage) _sessionDoneButton(),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  Widget _buildListMode(SettingsService settings) {
    final items = _flatItems;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length + 1,
      itemBuilder: (context, i) {
        if (i == items.length) {
          return widget.sessionId != null ? _sessionDoneButton() : const SizedBox(height: 24);
        }
        final it = items[i];
        final showSurahHeader = i == 0 || items[i - 1]['surahName'] != it['surahName'] || items[i - 1]['page'] != it['page'];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showSurahHeader) _surahHeader(it, settings),
            _ayahCard(it, settings),
          ],
        );
      },
    );
  }

  Widget _pageHeader(int page, List<Map<String, dynamic>> items) {
    final first = items.isNotEmpty ? items.first : null;
    final juz = first?['juz'] ?? '-';
    final surah = (first?['surahName'] ?? '').toString();
    final isBookmarked = _bookmarkedPages.contains(page);
    final isLastRead = _lastReadPage == page;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Halaman $page • Juz $juz', style: const TextStyle(fontWeight: FontWeight.bold)),
              if (surah.isNotEmpty) Text(surah, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
              if (isLastRead) Text('Terakhir dibaca', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ),
          if (isBookmarked) Icon(Icons.bookmark, color: Theme.of(context).colorScheme.primary, size: 20),
        ],
      ),
    );
  }

  List<Widget> _buildAyahCards(List<Map<String, dynamic>> items, SettingsService settings) {
    final widgets = <Widget>[];
    for (int i = 0; i < items.length; i++) {
      final it = items[i];
      final showSurahHeader = i == 0 || items[i - 1]['surahName'] != it['surahName'];
      if (showSurahHeader) widgets.add(_surahHeader(it, settings));
      widgets.add(_ayahCard(it, settings));
    }
    return widgets;
  }

  Widget _surahHeader(Map<String, dynamic> it, SettingsService settings) {
    return Padding(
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
    );
  }

  Widget _ayahCard(Map<String, dynamic> it, SettingsService settings) {
    final arab = it['arab']?.toString() ?? '';
    final latin = it['latin']?.toString() ?? '';
    final trans = it['trans']?.toString() ?? '';
    final page = it['page'] as int? ?? 0;
    final isCurrentPageBookmarked = _bookmarkedPages.contains(page);
    final isCurrentPageLastRead = _lastReadPage == page;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(radius: 15, child: Text('${it['verse']}')),
                const SizedBox(width: 8),
                Expanded(child: Text('Juz ${it['juz']} • Hal $page', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12))),
                if (isCurrentPageLastRead) Icon(Icons.flag, size: 16, color: Theme.of(context).colorScheme.primary),
                if (isCurrentPageBookmarked) Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Icon(Icons.bookmark, size: 16, color: Theme.of(context).colorScheme.primary),
                ),
              ],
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
    );
  }

  Widget _sessionDoneButton() {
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
                final messenger = ScaffoldMessenger.of(context);
                final scheme = Theme.of(context).colorScheme;
                final navigator = Navigator.of(context);
                messenger.showSnackBar(
                  SnackBar(content: const Text('Alhamdulillah, sesi ini ditandai selesai!'), backgroundColor: scheme.primary),
                );
                navigator.pop(true);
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
}
