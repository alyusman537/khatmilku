import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../services/khatam_service.dart';
import '../services/settings_service.dart';
import '../theme/app_colors.dart';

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
  DateTime _endDate = DateTime.now().add(const Duration(days: 29));
  int _frequencyPerDay = 2;
  int? _presetDays = 30;
  bool _startFromLastRead = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    SettingsService.instance.loadLastRead().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _startPageController.dispose();
    super.dispose();
  }

  int get _totalDays => _endDate.difference(DateTime(_startDate.year, _startDate.month, _startDate.day)).inDays + 1;
  int get _startPage => int.tryParse(_startPageController.text) ?? 1;
  int get _totalPages => (KhatamService.mushafTotalPages - _startPage + 1).clamp(1, KhatamService.mushafTotalPages);
  int get _totalSessions => (_totalDays * _frequencyPerDay).clamp(1, 100000);
  double get _pagesPerSession => _totalPages / _totalSessions;

  void _applyPreset(int days) {
    setState(() {
      _presetDays = days;
      _endDate = DateTime(_startDate.year, _startDate.month, _startDate.day).add(Duration(days: days - 1));
    });
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = DateTime(picked.year, picked.month, picked.day);
        if (_presetDays != null) {
          _endDate = _startDate.add(Duration(days: _presetDays! - 1));
        } else if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate;
        }
      } else {
        _endDate = DateTime(picked.year, picked.month, picked.day);
        _presetDays = null;
      }
    });
  }

  String _formatDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _confirmAndSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_endDate.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tanggal selesai harus setelah tanggal mulai'), backgroundColor: AppColors.danger));
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Buat Target Baru?'),
        content: const Text('Target khatam aktif yang lama akan dinonaktifkan dan diganti dengan target/jadwal baru ini. Lanjutkan?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('BATAL')),
          ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('LANJUT')),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _saving = true);
    try {
      final service = KhatamService(widget.db);
      await service.createTarget(
        title: _titleController.text.trim(),
        startDate: _startDate,
        endDate: _endDate,
        frequencyPerDay: _frequencyPerDay,
        startPage: _startPage,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Jadwal khatam berhasil dibuat!'), backgroundColor: Theme.of(context).colorScheme.primary));
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal membuat jadwal: $e'), backgroundColor: AppColors.danger));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lastRead = SettingsService.instance.lastReadPage;
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Target Khatam')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _confirmAndSave,
                icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.check),
                label: Text(_saving ? 'Menyimpan...' : 'Buat Target Khatam'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              ),
            ),
            const SizedBox(height: 8),
            Text('Konfirmasi akan muncul sebelum target dibuat. Target aktif lama akan diganti.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Judul Target', hintText: 'Contoh: Khatam Ramadhan', prefixIcon: Icon(Icons.flag), border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            const Text('Durasi Target', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in [7, 15, 30, 60])
                  ChoiceChip(label: Text('$d hari'), selected: _presetDays == d, onSelected: (_) => _applyPreset(d)),
                ChoiceChip(label: const Text('Kustom'), selected: _presetDays == null, onSelected: (_) => setState(() => _presetDays = null)),
              ],
            ),
            const SizedBox(height: 12),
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
            const Text('Frekuensi Baca per Hari', style: TextStyle(fontWeight: FontWeight.bold)),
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
            Text(KhatamService.labelsForFrequency(_frequencyPerDay).join(' • '), style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
            const SizedBox(height: 16),
            const Text('Titik Awal', style: TextStyle(fontWeight: FontWeight.bold)),
            RadioListTile<bool>(
              value: false,
              groupValue: _startFromLastRead,
              title: const Text('Mulai dari Al-Fatihah (Hal. 1)'),
              onChanged: (v) => setState(() { _startFromLastRead = false; _startPageController.text = '1'; }),
              contentPadding: EdgeInsets.zero,
            ),
            RadioListTile<bool>(
              value: true,
              groupValue: _startFromLastRead,
              title: const Text('Mulai dari posisi terakhir'),
              subtitle: Text(lastRead > 0 ? 'Halaman $lastRead (${SettingsService.instance.lastReadLabel})' : 'Belum ada posisi terakhir tersimpan'),
              onChanged: lastRead > 0
                  ? (v) => setState(() { _startFromLastRead = true; _startPageController.text = '$lastRead'; })
                  : null,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _startPageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Halaman Mulai', hintText: '1', prefixIcon: Icon(Icons.book), border: OutlineInputBorder(), helperText: 'Mushaf Madinah: 1 - 604'),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null || n < 1 || n > 604) return 'Isi 1 - 604';
                return null;
              },
              onChanged: (_) => setState(() => _startFromLastRead = (_startPage == lastRead && lastRead > 0)),
            ),
            const SizedBox(height: 20),
            Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Ringkasan Jadwal (Otomatis)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  _summaryRow('Total Hari', '$_totalDays hari'),
                  _summaryRow('Total Sesi', '$_totalSessions sesi (${_frequencyPerDay}x/hari)'),
                  _summaryRow('Total Halaman', '$_totalPages halaman (Hal $_startPage - 604)'),
                  _summaryRow('Per Sesi', '~${_pagesPerSession.ceil()} halaman/sesi'),
                  _summaryRow('Selesai Target', _formatDate(_endDate)),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            Text('Sistem akan membagi halaman otomatis per sesi dan menandai sesi terlewat sebagai terlambat.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        Flexible(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.end)),
      ]),
    );
  }
}
