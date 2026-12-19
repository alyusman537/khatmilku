import '../models/khatam_target.dart';

class ProgressService {
  static double calculateProgress(KhatamTarget target) {
    // Logika hitung progress
    return 0.5; // Contoh
  }

  static String getPenilaian(double progress, KhatamTarget target) {
    // Logika penilaian
    return 'SANGAT BAIK'; // Contoh
  }

  static int getSisaHari(KhatamTarget target) {
    // Logika hitung sisa hari
    return 10; // Contoh
  }

  static int getSisaHalaman(KhatamTarget target) {
    // Logika hitung sisa halaman
    return 100; // Contoh
  }

  static int getStreak(KhatamTarget target) {
    // Logika hitung streak
    return 5; // Contoh
  }

  static Future<KhatamTarget?> getCurrentTarget() async {
    // Logika ambil target saat ini
    return KhatamTarget(
      id: 1,
      title: 'Khatam Ramadhan',
      startDate: DateTime.now(),
      endDate: DateTime.now().add(Duration(days: 30)),
    );
  }
}