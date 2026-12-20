import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import 'settings_screen.dart';
import 'quran_page_screen.dart';
import '../theme/app_colors.dart';

class BookmarkScreen extends StatefulWidget {
  final AppDatabase db;
  const BookmarkScreen({super.key, required this.db});

  @override
  State<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends State<BookmarkScreen> {
  List<Bookmark> _bookmarks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    setState(() => _isLoading = true);
    final list = await (widget.db.select(widget.db.bookmarks)
          ..orderBy([(b) => OrderingTerm.desc(b.createdAt)]))
        .get();
    if (!mounted) return;
    setState(() {
      _bookmarks = list;
      _isLoading = false;
    });
  }

  Future<void> _deleteBookmark(Bookmark b) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus Bookmark?'),
        content: Text('${b.surahName} : ${b.ayahNumber}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('BATAL')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('HAPUS', style: TextStyle(color: AppColors.danger))),
        ],
      ),
    );
    if (confirm != true) return;
    await (widget.db.delete(widget.db.bookmarks)..where((t) => t.id.equals(b.id))).go();
    _loadBookmarks();
  }

  void _openBookmark(Bookmark b) {
    // Buka halaman ayat yang di-bookmark
    final page = b.page > 0 ? b.page : 1;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuranPageScreen(
          db: widget.db,
          startPage: page,
          endPage: page,
          label: '${b.surahName} : ${b.ayahNumber}',
        ),
      ),
    );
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmark Saya'),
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
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loadBookmarks,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _bookmarks.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.bookmark_border, size: 80, color: Theme.of(context).colorScheme.onSurfaceVariant),
                        const SizedBox(height: 16),
                        const Text(
                          'Belum ada bookmark',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Bookmark ayat dari halaman detail Qur\'an,\nayat akan muncul di sini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _goHome,
                          icon: const Icon(Icons.home),
                          label: const Text('KEMBALI KE HOME'),
                          style: ElevatedButton.styleFrom(),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadBookmarks,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _bookmarks.length,
                    itemBuilder: (context, i) {
                      final b = _bookmarks[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                            child: Text('${b.ayahNumber}', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
                          ),
                          title: Text(
                            '${b.surahName} : ${b.ayahNumber}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            b.page > 0
                                ? 'Halaman ${b.page}${b.note.isNotEmpty ? '\nCatatan: ${b.note}' : ''}'
                                : (b.note.isNotEmpty ? 'Catatan: ${b.note}' : 'Tap untuk baca'),
                          ),
                          isThreeLine: b.note.isNotEmpty,
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: AppColors.danger),
                            onPressed: () => _deleteBookmark(b),
                            tooltip: 'Hapus',
                          ),
                          onTap: () => _openBookmark(b),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}