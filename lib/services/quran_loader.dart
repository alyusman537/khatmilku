import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/foundation.dart' show compute;
import 'dart:isolate';
import '../models/surah.dart';

class QuranLoader {
  static Future<List<Surah>> loadQuran() async {
    final ReceivePort receivePort = ReceivePort();
    await Isolate.spawn(_parseQuranInIsolate, receivePort.sendPort);
    final List<Surah> surahs = await receivePort.first;
    return surahs;
  }

  static Future<void> _parseQuranInIsolate(SendPort sendPort) async {
    final String jsonString = await rootBundle.loadString('assets/data/quran.json');
    final jsonData = jsonDecode(jsonString);
    final List<Surah> surahs = (jsonData['surahs'] as List)
        .map((jsonSurah) => Surah.fromJson(jsonSurah))
        .toList();
    sendPort.send(surahs);
  }
}