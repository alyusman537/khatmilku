import 'package:flutter/material.dart';
import '../models/khatam_target.dart';
import '../services/progress_service.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  KhatamTarget? _currentTarget;
  double _progress = 0;
  String _penilaian = '';
  int _sisaHari = 0;
  int _sisaHalaman = 0;
  int _streak = 0;

  @override
  void initState() {
    super.initState();
    _loadCurrentTarget();
  }

  Future<void> _loadCurrentTarget() async {
    final target = await ProgressService.getCurrentTarget();
    if (target != null) {
      setState(() {
        _currentTarget = target;
        _progress = ProgressService.calculateProgress(target);
        _penilaian = ProgressService.getPenilaian(_progress, target);
        _sisaHari = ProgressService.getSisaHari(target);
        _sisaHalaman = ProgressService.getSisaHalaman(target);
        _streak = ProgressService.getStreak(target);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard Khatam'),
      ),
      body: _currentTarget != null
          ? Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Card Progress Utama
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text(
                            _currentTarget!.title,
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: _progress,
                            backgroundColor: Colors.grey[200],
                            color: Colors.blue,
                          ),
                          SizedBox(height: 8),
                          Text(
                            '${(_progress * 100).toStringAsFixed(0)}%',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Text('Sisa: $_sisaHari Hari | Sisa: $_sisaHalaman Halaman | Streak: $_streak Hari'),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  // Card Penilaian
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text(
                            'Penilaian',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Text(
                            _penilaian,
                            style: TextStyle(fontSize: 16, color: Colors.blue),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  // Tombol Akses Cepat
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          // Navigasi ke halaman terakhir baca
                        },
                        child: Text('Lanjut Membaca'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          // Navigasi ke halaman bookmark
                        },
                        child: Text('Bookmark Saya'),
                      ),
                    ],
                  ),
                ],
              ),
            )
          : Center(
              child: Text('Belum ada target khatam'),
            ),
    );
  }
}