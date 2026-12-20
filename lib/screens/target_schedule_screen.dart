import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../services/khatam_service.dart';
import 'quran_page_screen.dart';
import '../theme/app_colors.dart';

class TargetScheduleScreen extends StatefulWidget {
  final AppDatabase db;
  const TargetScheduleScreen({super.key, required this.db});

  @override
  State<TargetScheduleScreen> createState() => _TargetScheduleScreenState();
}

class _TargetScheduleScreenState extends State<TargetScheduleScreen> {
  late final KhatamService _service;
  KhatamTarget? _target;
  List<KhatamSession> _sessions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _service = KhatamService(widget.db);
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final target = await _service.getActiveTarget();
    if (target == null) {
      if (!mounted) return;
      setState(() { _target = null; _sessions = []; _loading = false; });
      return;
    }
    await _service.markLateSessions(target.id, KhatamService.dayNumberFor(target.startDate, DateTime.now()));
    final sessions = await _service.getSessions(target.id);
    if (!mounted) return;
    setState(() { _target = target; _sessions = sessions; _loading = false; });
  }

  Future<void> _toggle(KhatamSession s) async {
    await _service.toggleSession(s);
    await _load();
  }

  Future<void> _openSession(KhatamSession s) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => QuranPageScreen(
          db: widget.db,
          startPage: s.startPage,
          endPage: s.endPage,
          label: 'Hari ${s.dayNumber} • ${s.sessionLabel}',
          sessionId: s.id,
        ),
      ),
    );
    if (changed == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final byDay = <int, List<KhatamSession>>{};
    for (final s in _sessions) {
      byDay.putIfAbsent(s.dayNumber, () => []).add(s);
    }
    final days = byDay.keys.toList()..sort();
    final todayDay = _target == null ? 0 : KhatamService.dayNumberFor(_target!.startDate, DateTime.now());

    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal Khatam')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _target == null
              ? const Center(child: Text('Belum ada target aktif'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(_target!.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text('${_target!.totalDays} hari • ${_target!.frequencyPerDay}x/hari • Hal ${_target!.startPage}-${_target!.startPage + _target!.totalPages - 1}'),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final day in days)
                        Card(
                          child: ExpansionTile(
                            initiallyExpanded: day == todayDay,
                            title: Text('Hari $day', style: TextStyle(fontWeight: FontWeight.bold, color: day == todayDay ? Theme.of(context).colorScheme.primary : null)),
                            subtitle: Text(_daySubtitle(byDay[day]!, day, todayDay)),
                            children: [
                              for (final s in byDay[day]!)
                                ListTile(
                                  leading: Icon(_statusIcon(s.status), color: _statusColor(s.status)),
                                  title: Text('Sesi ${s.sessionNumber} (${s.sessionLabel})'),
                                  subtitle: Text('Hal ${s.startPage} - ${s.endPage} • ${s.status}'),
                                  trailing: Wrap(spacing: 4, children: [
                                    IconButton(icon: const Icon(Icons.play_arrow), tooltip: 'Mulai Baca', onPressed: () => _openSession(s)),
                                    Checkbox(value: s.status == 'SELESAI', onChanged: (_) => _toggle(s)),
                                  ]),
                                  onTap: () => _openSession(s),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }

  String _daySubtitle(List<KhatamSession> sessions, int day, int todayDay) {
    final done = sessions.where((s) => s.status == 'SELESAI').length;
    final late = sessions.where((s) => s.status == 'TERLAMBAT').length;
    final label = day == todayDay ? 'Hari ini • ' : '';
    final lateLabel = late > 0 ? ' • $late terlambat' : '';
    return '$label$done/${sessions.length} sesi selesai$lateLabel';
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'SELESAI':
        return Icons.check_circle;
      case 'TERLAMBAT':
        return Icons.warning_amber_rounded;
      default:
        return Icons.radio_button_unchecked;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'SELESAI':
        return Theme.of(context).colorScheme.primary;
      case 'TERLAMBAT':
        return AppColors.danger;
      default:
        return Theme.of(context).colorScheme.onSurfaceVariant;
    }
  }
}
