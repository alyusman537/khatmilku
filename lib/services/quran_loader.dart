import 'dart:convert';
<<<<<<< HEAD

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show rootBundle;

=======
import 'package:flutter/services.dart' show rootBundle;
import 'dart:isolate';
>>>>>>> c8bc6203498195ff0d4b67e670c11d07cbe8dacf
import '../models/surah.dart';

class QuranLoader {
  static Future<List<Surah>> loadQuran() async {
    final String jsonString =
        await rootBundle.loadString('assets/data/quran.json');
    return compute(_parseSurahs, jsonString);
  }

  static List<Surah> _parseSurahs(String jsonString) {
    final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
    final List<dynamic> surahList = jsonData['surahs'] as List<dynamic>;
    return surahList
        .map((jsonSurah) => Surah.fromJson(jsonSurah as Map<String, dynamic>))
        .toList();
  }
}