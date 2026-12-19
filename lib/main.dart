import 'package:flutter/material.dart';
import 'services/quran_loader.dart';
import 'models/surah.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final List<Surah> surahs = await QuranLoader.loadQuran();
  runApp(MyApp(surahs: surahs));
}

class MyApp extends StatelessWidget {
  final List<Surah> surahs;

  const MyApp({Key? key, required this.surahs}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KhatamKu',
      home: Scaffold(
        appBar: AppBar(
          title: Text('KhatamKu'),
        ),
        body: ListView.builder(
          itemCount: surahs.length,
          itemBuilder: (context, index) {
            return ListTile(
              title: Text(surahs[index].nameArabic),
              subtitle: Text(surahs[index].nameLatin),
            );
          },
        ),
      ),
    );
  }
}