import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import '../database/app_database.dart';

class CreateKhatamTargetScreen extends StatefulWidget {
  final AppDatabase db;
  const CreateKhatamTargetScreen({super.key, required this.db});

  @override
  State<CreateKhatamTargetScreen> createState() => _CreateKhatamTargetScreenState();
}

class _CreateKhatamTargetScreenState extends State<CreateKhatamTargetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController(text: 'Khatam Al-Qur\'an');
  final _startPageController = TextEditingController(text: '1');

  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 29)); // default 30 hari
  int _frequencyPerDay = 2; // default 2x sehari: Subuh & Isya
  bool _saving = false;

  static const int _totalQuranPages = 604;
  static const List<String> _sessionLabels = ['Subuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya', 'Dhuha', 'Malam'];

  @override
  void dispose() {
    _titleController.dispose();
    _startPageController.dispose();
    super.dispose();
  }

  int get _totalDays => _endDate.difference(_startDate).inDays + 1;
  int get _startPage => int.tryParse(_startPageController.text) ?? 1;
  int get _totalPages => _totalQuranPages - _startPage + 1;
  int get _totalSessions => _totalDays * _frequencyPerDay;
  double get _pagesPerSession => _totalSessions == 0 ? 0 : _totalPages / _totalSessions;

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 29));
        }
      } else {
        _endDate = picked;
      }
    });
  }

  String _formatDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_endDate.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal selesai harus setelah tanggal mulai'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      // 1. Nonaktifkan target lama
      final oldTargets = await widget.db.select(widget.db.khatamTargets).get();
      for (final t in oldTargets) {
        if (t.isActive) {
          await (widget.db.update(widget.db.khatamTargets)..where((tbl) => tbl.id.equals(t.id))).write(
            const KhatamTargetsCompanion(isActive: Value(false)),
          );
        }
      }

      // 2. Simpan target baru
      final targetId = await widget.db.into(widget.db.khatamTargets).insert(
            KhatamTargetsCompanion(
              title: Value(_titleController.text.trim()),
              startDate: Value(_startDate),
              endDate: Value(_endDate),
              totalDays: Value(_totalDays),
              frequencyPerDay: Value(_frequencyPerDay),
              startPage: Value(_startPage),
              totalPages: Value(_totalPages),
              isActive: const Value(true),
              createdAt: Value(DateTime.now()),
            ),
          );

      // 3. Generate sesi: bagi halaman rata ke semua sesi
      int currentPage = _startPage;
      int dayNumber = 1;

      for (int day = 0; day < _totalDays; day++) {
        for (int session = 0; session < _frequencyPerDay; session++) {
          final sessionIndex = day * _frequencyPerDay + session;
          final isLastSession = sessionIndex == _totalSessions - 1;

          // Halaman per sesi, dibulatkan ke atas, sesi terakhir habiskan sisa
          int pagesThisSession;
          if (isLastSession) {
            pagesThisSession = _totalQuranPages - currentPage + 1;
          } else {
            pagesThisSession = (_pagesPerSession).ceil();
            if (currentPage + pagesThisSession - 1 > _totalQuranPages) {
              pagesThisSession = _totalQuranPages - currentPage + 1;
            }
          }
          if (pagesThisSession <= 0) pagesThisSession = 1;

          final endPage = currentPage + pagesThisSession - 1;
          final label = _sessionLabels[session % _sessionLabels.length];

          await widget.db.into(widget.db.khatamSessions).insert(
                KhatamSessionsCompanion(
                  targetId: Value(targetId),
                  dayNumber: Value(dayNumber),
                  sessionNumber: Value(session + 1),
                  sessionLabel: Value(label),
                  startPage: Value(currentPage),
                  endPage: Value(endPage > _totalQuranPages ? _totalQuranPages : endPage),
                  status: const Value('BELUM'),
                  completedAt: const Value(null),
                ),
              );

          currentPage = endPage + 1;
          if (currentPage > _totalQuranPages) break;
        }
        dayNumber++;
        if (currentPage > _totalQuranPages) break;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jadwal khatam berhasil dibuat!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuat jadwal: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Jadwal Khatam')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // === JUDUL ===
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Judul Target',
                hintText: 'Contoh: Khatam 30 Hari',
                prefixIcon: Icon(Icons.title),
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
            ),
            const SizedBox(height: 16),

            // === TANGGAL ===
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _pickDate(true),
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Tanggal Mulai', prefixIcon: Icon(Icons.calendar_today), border: OutlineInputBorder()),
                      child: Text(_formatDate(_startDate)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => _pickDate(false),
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Tanggal Selesai', prefixIcon: Icon(Icons.event), border: OutlineInputBorder()),
                      child: Text(_formatDate(_endDate)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // === FREKUENSI ===
            const Text('Berapa kali baca per hari?', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('1x')),
                ButtonSegment(value: 2, label: Text('2x')),
                ButtonSegment(value: 3, label: Text('3x')),
                ButtonSegment(value: 5, label: Text('5x')),
              ],
              selected: {_frequencyPerDay},
              onSelectionChanged: (s) => setState(() => _frequencyPerDay = s.first),
            ),
            const SizedBox(height: 4),
            Text(
              _frequencyPerDay == 1
                  ? '1x sehari, misal setelah Isya'
                  : _frequencyPerDay == 2
                      ? '2x sehari, misal Subuh & Isya'
                      : _frequencyPerDay == 3
                          ? '3x sehari'
                          : '5x sehari, tiap selesai sholat',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            const SizedBox(height: 16),

            // === HALAMAN MULAI ===
            TextFormField(
              controller: _startPageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Halaman Mulai',
                hintText: '1',
                prefixIcon: Icon(Icons.book),
                border: OutlineInputBorder(),
                helperText: 'Biasanya mulai dari Hal 1',
              ),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null || n < 1 || n > 604) return 'Isi 1 - 604';
                return null;
              },
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 20),

            // === RINGKASAN OTOMATIS ===
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Ringkasan Jadwal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _summaryRow('Total Hari', '$_totalDays hari'),
                    _summaryRow('Total Sesi', '$_totalSessions sesi ($_frequencyPerDay x per hari)'),
                    _summaryRow('Total Halaman', '$_totalPages halaman (Hal $_startPage - 604)'),
                    _summaryRow('Per Sesi', '~${_pagesPerSession.ceil()} halaman'),
                    _summaryRow('Target Selesai', _formatDate(_endDate)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // === TOMBOL SIMPAN ===
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.check),
                label: Text(_saving ? 'Menyimpan...' : 'Buat Jadwal Khatam'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Sesi akan dibuat otomatis: Hari 1 Subuh Hal 1-10, Hari 1 Isya Hal 11-20, dst. Target lama akan dinonaktifkan.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[700])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}