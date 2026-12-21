import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService extends ChangeNotifier {
  static final SettingsService instance = SettingsService._();
  SettingsService._();

  bool showTranslation = true;
  bool showLatin = true;
  ThemeMode themeMode = ThemeMode.light;

  double arabicFontSize = 26;
  double latinFontSize = 13;
  double translationFontSize = 14;

  // 'Amiri Quran' atau 'Scheherazade New'
  String arabicFont = 'Amiri Quran';

  // 'list' = daftar ayat (lama), 'page' = per halaman
  String readingMode = 'list';

  List<int> quickSurahIds = [36, 18, 56, 67];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    showTranslation = prefs.getBool('showTranslation') ?? true;
    showLatin = prefs.getBool('showLatin') ?? true;
    final theme = prefs.getString('themeMode') ?? 'light';
    themeMode = theme == 'dark' ? ThemeMode.dark : ThemeMode.light;
    arabicFontSize = prefs.getDouble('arabicFontSize') ?? 26;
    latinFontSize = prefs.getDouble('latinFontSize') ?? 13;
    translationFontSize = prefs.getDouble('translationFontSize') ?? 14;
    arabicFont = prefs.getString('arabicFont') ?? 'Amiri Quran';
    readingMode = prefs.getString('readingMode') ?? 'list';
    final storedQuick = prefs.getStringList('quickSurahIds');
    if (storedQuick != null) {
      quickSurahIds = storedQuick.map((e) => int.tryParse(e)).whereType<int>().toList();
    }
    notifyListeners();
  }

  Future<void> setShowTranslation(bool v) async {
    showTranslation = v;
    (await SharedPreferences.getInstance()).setBool('showTranslation', v);
    notifyListeners();
  }

  Future<void> setShowLatin(bool v) async {
    showLatin = v;
    (await SharedPreferences.getInstance()).setBool('showLatin', v);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    (await SharedPreferences.getInstance()).setString(
      'themeMode',
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
    notifyListeners();
  }

  Future<void> setArabicFontSize(double v) async {
    arabicFontSize = v;
    (await SharedPreferences.getInstance()).setDouble('arabicFontSize', v);
    notifyListeners();
  }

  Future<void> setLatinFontSize(double v) async {
    latinFontSize = v;
    (await SharedPreferences.getInstance()).setDouble('latinFontSize', v);
    notifyListeners();
  }

  Future<void> setTranslationFontSize(double v) async {
    translationFontSize = v;
    (await SharedPreferences.getInstance()).setDouble('translationFontSize', v);
    notifyListeners();
  }

  Future<void> setArabicFont(String font) async {
    arabicFont = font;
    (await SharedPreferences.getInstance()).setString('arabicFont', font);
    notifyListeners();
  }

  Future<void> setReadingMode(String mode) async {
    readingMode = mode;
    (await SharedPreferences.getInstance()).setString('readingMode', mode);
    notifyListeners();
  }

  Future<void> setQuickSurahIds(List<int> ids) async {
    quickSurahIds = List<int>.from(ids);
    (await SharedPreferences.getInstance()).setStringList(
      'quickSurahIds',
      quickSurahIds.map((e) => e.toString()).toList(),
    );
    notifyListeners();
  }

  Future<void> resetFontSize() async {
    await setArabicFontSize(26);
    await setLatinFontSize(13);
    await setTranslationFontSize(14);
  }

  // === SATU-SATUNYA CARA AMBIL FONT ARAB DI SEMUA HALAMAN ===
  TextStyle arabicStyle({
    double? size,
    double height = 1.9,
    Color? color,
    FontWeight? fontWeight,
  }) {
    final s = size ?? arabicFontSize;
    return TextStyle(
      fontFamily: arabicFont,
      fontSize: s,
      height: height,
      color: color,
      fontWeight: fontWeight,
    );
  }

  // === TERAKHIR DIBACA - PER HALAMAN ===
  String lastReadLabel = '';
  String lastReadSurah = '';
  int lastReadAyah = 0;
  int lastReadPage = 0;
  String lastReadJadwalLabel = '';

  Future<void> saveLastRead({
    required String surahName,
    required int ayahNumber,
    required int page,
    required String label,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lastRead_surah', surahName);
    await prefs.setInt('lastRead_ayah', ayahNumber);
    await prefs.setInt('lastRead_page', page);
    await prefs.setString('lastRead_label', label);
    lastReadSurah = surahName;
    lastReadAyah = ayahNumber;
    lastReadPage = page;
    lastReadJadwalLabel = label;
    lastReadLabel = 'Halaman $page • $surahName';
    notifyListeners();
  }

  Future<void> loadLastRead() async {
    final prefs = await SharedPreferences.getInstance();
    lastReadSurah = prefs.getString('lastRead_surah') ?? '';
    lastReadAyah = prefs.getInt('lastRead_ayah') ?? 0;
    lastReadPage = prefs.getInt('lastRead_page') ?? 0;
    lastReadJadwalLabel = prefs.getString('lastRead_label') ?? '';
    if (lastReadPage > 0) {
      lastReadLabel = lastReadSurah.isNotEmpty ? 'Halaman $lastReadPage • $lastReadSurah' : 'Halaman $lastReadPage';
    } else {
      lastReadLabel = '';
    }
    notifyListeners();
  }

  Future<void> clearLastRead() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('lastRead_surah');
    await prefs.remove('lastRead_ayah');
    await prefs.remove('lastRead_page');
    await prefs.remove('lastRead_label');
    lastReadSurah = '';
    lastReadAyah = 0;
    lastReadPage = 0;
    lastReadJadwalLabel = '';
    lastReadLabel = '';
    notifyListeners();
  }
}
