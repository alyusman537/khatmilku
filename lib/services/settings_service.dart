import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingsService extends ChangeNotifier {
  static final SettingsService instance = SettingsService._();
  SettingsService._();

  bool showTranslation = true;
  bool showLatin = true;
  ThemeMode themeMode = ThemeMode.light;

  double arabicFontSize = 26;
  double latinFontSize = 13;
  double translationFontSize = 14;

  // === BARU: PILIH FONT ARAB ===
  // 'Amiri Quran' atau 'Scheherazade New'
  String arabicFont = 'Amiri Quran';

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
    (await SharedPreferences.getInstance()).setString('themeMode', mode == ThemeMode.dark ? 'dark' : 'light');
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

  // === BARU: GANTI FONT ===
  Future<void> setArabicFont(String font) async {
    arabicFont = font;
    (await SharedPreferences.getInstance()).setString('arabicFont', font);
    notifyListeners();
  }

  Future<void> resetFontSize() async {
    await setArabicFontSize(26);
    await setLatinFontSize(13);
    await setTranslationFontSize(14);
  }

  // === HELPER: AMBIL STYLE ARAB SESUAI PILIHAN ===
  TextStyle arabicStyle({double? size, double height = 1.9, Color? color}) {
    final s = size ?? arabicFontSize;
    if (arabicFont == 'Scheherazade New') {
      return GoogleFonts.scheherazadeNew(fontSize: s, height: height, color: color);
    }
    // Default: Amiri Quran
    return GoogleFonts.amiriQuran(fontSize: s, height: height, color: color);
  }
}