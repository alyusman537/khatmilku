import 'ayah.dart';

class Surah {
  final int id;
  final String nameArabic;
  final String nameLatin;
  final String nameTranslation;
  final int totalVerses;
  final String revelationPlace;
  final List<Ayah> ayahs;

  Surah({
    required this.id,
    required this.nameArabic,
    required this.nameLatin,
    required this.nameTranslation,
    required this.totalVerses,
    required this.revelationPlace,
    required this.ayahs,
  });

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      id: json['id'],
      nameArabic: json['name_arabic'],
      nameLatin: json['name_latin'],
      nameTranslation: json['name_translation'],
      totalVerses: json['total_verses'],
      revelationPlace: json['revelation_place'],
      ayahs: (json['ayahs'] as List)
          .map((ayahJson) => Ayah.fromJson(ayahJson))
          .toList(),
    );
  }
}