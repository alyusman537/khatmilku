import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../services/khatam_service.dart';


class CreateTargetScreen extends StatefulWidget {
  final AppDatabase db;
  const CreateTargetScreen({super.key, required this.db});

  @override
  State<CreateTargetScreen> createState() => _CreateTargetScreenState();
}

class _CreateTargetScreenState extends State<CreateTargetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController(text: 'Khatam 30 Hari');

  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 29));
  int _frequency = 5; // 1-5x sehari
  int _totalPages = 604;

  bool _isLoading = false;

  // Hitung preview
  int get totalDays => _endDate.difference(_startDate).inDays + 1;
  int get totalSessions => totalDays * _frequency;
  double get pagesPerSession => totalSessions > 0 ? _totalPages / totalSessions : 0;

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_endDate.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal selesai tidak boleh sebelum tanggal mulai')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final service = KhatamService(widget.db);
      await service.createTarget(
        title: _titleController.text.trim(),
        startDate: _startDate,
        endDate: _endDate,
        frequencyPerDay: _frequency,
        startPage: 1,
        totalPages: _totalPages,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Target berhasil dibuat!')),
      );
      Navigator.pop(context, true); // kirim true = perlu refresh home
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Target Khatam')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 1. Nama Target
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Nama Target',
                hintText: 'Contoh: Khatam Ramadhan',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.book),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 16),

            // 2. Tanggal
            Row(
              children: [
                Expanded(
                  child: _DateTile(
                    label: 'Mulai',
                    date: _startDate,
                    onTap: () => _pickDate(true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DateTile(
                    label: 'Selesai',
                    date: _endDate,
                    onTap: () => _pickDate(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 3. Frekuensi
            const Text('Berapa kali baca per hari?',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('1x')),
                ButtonSegment(value: 2, label: Text('2x')),
                ButtonSegment(value: 3, label: Text('3x')),
                ButtonSegment(value: 5, label: Text('5x')),
              ],
              selected: {_frequency},
              onSelectionChanged: (s) => setState(() => _frequency = s.first),
            ),
            const SizedBox(height: 4),
            Text(
              _frequency == 5
                  ? 'Disarankan: tiap habis sholat'
                  : 'Disarankan: $_frequency kali sehari',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            const SizedBox(height: 16),

            // 4. Total Halaman
            DropdownButtonFormField<int>(
              value: _totalPages,
              decoration: const InputDecoration(
                labelText: 'Total Halaman Mushaf',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 604, child: Text('604 - Standar Madinah')),
                DropdownMenuItem(value: 485, child: Text('485 - Mushaf Indonesia')),
                DropdownMenuItem(value: 6236, child: Text('6236 - Per Ayat')),
              ],
              onChanged: (v) => setState(() => _totalPages = v ?? 604),
            ),
            const SizedBox(height: 20),

            // 5. Preview Card
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Preview Jadwal',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _PreviewRow(label: 'Total Hari', value: '$totalDays hari'),
                    _PreviewRow(label: 'Total Sesi', value: '$totalSessions sesi'),
                    _PreviewRow(
                      label: 'Per Sesi',
                      value: '${pagesPerSession.toStringAsFixed(1)} halaman',
                    ),
                    _PreviewRow(
                      label: 'Per Hari',
                      value:
                          '${(pagesPerSession * _frequency).toStringAsFixed(1)} halaman',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 6. Tombol Simpan
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('BUAT TARGET & GENERATE JADWAL',
                        style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;
  const _DateTile({required this.label, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            const SizedBox(height: 4),
            Text(
              '${date.day}/${date.month}/${date.year}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  final String label;
  final String value;
  const _PreviewRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}