class Ayah {
  final int surahId;
  final int verseNumber;
  final String textArabic;
  final String textLatin;
  final String translationId;
  final int juz;
  final int page;

  Ayah({
    required this.surahId,
    required this.verseNumber,
    required this.textArabic,
    required this.textLatin,
    required this.translationId,
    required this.juz,
    required this.page,
  });

  factory Ayah.fromJson(Map<String, dynamic> json) {
    return Ayah(
      surahId: json['surah_id'],
      verseNumber: json['verse_number'],
      textArabic: json['text_arabic'],
      textLatin: json['text_latin'],
      translationId: json['translation_id'],
      juz: json['juz'],
      page: json['page'],
    );
  }
}