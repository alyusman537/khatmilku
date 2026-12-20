import 'package:flutter/material.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsService.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: 'Home / Dashboard',
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: settings,
        builder: (context, _) {
          final isDark = settings.themeMode == ThemeMode.dark;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // === TAMPILAN ===
              const Text('Tampilan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Mode Gelap (Dark Mode)'),
                      subtitle: Text(isDark ? 'Aktif - Dark' : 'Nonaktif - Light'),
                      secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: Theme.of(context).colorScheme.primary),
                      value: isDark,
                      onChanged: (v) => settings.setThemeMode(v ? ThemeMode.dark : ThemeMode.light),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.palette),
                      title: const Text('Tema'),
                      trailing: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode)),
                          ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode)),
                        ],
                        selected: {settings.themeMode},
                        onSelectionChanged: (s) => settings.setThemeMode(s.first),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // === QUR'AN: HIDE / UNHIDE ===
              const Text('Al-Qur\'an', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Tampilkan Terjemahan'),
                      subtitle: const Text('Terjemahan Indonesia'),
                      secondary: Icon(Icons.translate, color: Theme.of(context).colorScheme.primary),
                      value: settings.showTranslation,
                      onChanged: (v) => settings.setShowTranslation(v),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Tampilkan Transliterasi Latin'),
                      subtitle: const Text('Teks latin - Bismillaahir...'),
                      secondary: Icon(Icons.text_fields, color: Theme.of(context).colorScheme.primary),
                      value: settings.showLatin,
                      onChanged: (v) => settings.setShowLatin(v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // === MODE BACA ===
              const Text('Mode Baca', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    RadioListTile<String>(
                      title: const Text('Daftar ayat (lama)'),
                      subtitle: const Text('Scroll vertikal seperti biasa'),
                      secondary: Icon(Icons.view_agenda_outlined, color: Theme.of(context).colorScheme.primary),
                      value: 'list',
                      groupValue: settings.readingMode,
                      onChanged: (v) => settings.setReadingMode(v!),
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      title: const Text('Per halaman (mushaf)'),
                      subtitle: const Text('Geser kiri/kanan pindah halaman, atas/bawah scroll isi halaman'),
                      secondary: Icon(Icons.menu_book_outlined, color: Theme.of(context).colorScheme.primary),
                      value: 'page',
                      groupValue: settings.readingMode,
                      onChanged: (v) => settings.setReadingMode(v!),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // === PILIH FONT ARAB - GOOGLE FONTS ===
              const Text('Font Arab', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    RadioListTile<String>(
                      title: const Text(
                        'Amiri Quran',
                        style: TextStyle(fontFamily: 'Amiri Quran', fontSize: 24, height: 1.4),
                      ),
                      subtitle: const Text('Klasik, mirip mushaf Uthmani'),
                      value: 'Amiri Quran',
                      groupValue: settings.arabicFont,
                      onChanged: (v) => settings.setArabicFont(v!),
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      title: const Text(
                        'Scheherazade New',
                        style: TextStyle(fontFamily: 'Scheherazade New', fontSize: 24, height: 1.4),
                      ),
                      subtitle: const Text('Bersih & modern, mudah dibaca'),
                      value: 'Scheherazade New',
                      groupValue: settings.arabicFont,
                      onChanged: (v) => settings.setArabicFont(v!),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // === UKURAN FONT ===
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Ukuran Font', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    onPressed: () => settings.resetFontSize(),
                    icon: const Icon(Icons.restart_alt, size: 18),
                    label: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // ARAB
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Teks Arab (${settings.arabicFont})', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Chip(label: Text('${settings.arabicFontSize.toInt()}')),
                        ],
                      ),
                      Slider(
                        value: settings.arabicFontSize,
                        min: 18,
                        max: 40,
                        divisions: 22,
                        label: settings.arabicFontSize.toInt().toString(),
                        onChanged: (v) => settings.setArabicFontSize(v),
                      ),
                      // LATIN
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Teks Latin', style: TextStyle(fontWeight: FontWeight.bold)),
                          Chip(label: Text('${settings.latinFontSize.toInt()}')),
                        ],
                      ),
                      Slider(
                        value: settings.latinFontSize,
                        min: 10,
                        max: 22,
                        divisions: 12,
                        label: settings.latinFontSize.toInt().toString(),
                        onChanged: (v) => settings.setLatinFontSize(v),
                      ),
                      // TERJEMAHAN
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Terjemahan', style: TextStyle(fontWeight: FontWeight.bold)),
                          Chip(label: Text('${settings.translationFontSize.toInt()}')),
                        ],
                      ),
                      Slider(
                        value: settings.translationFontSize,
                        min: 11,
                        max: 22,
                        divisions: 11,
                        label: settings.translationFontSize.toInt().toString(),
                        onChanged: (v) => settings.setTranslationFontSize(v),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // === PRATINJAU ===
              const Text('Pratinjau', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                        textAlign: TextAlign.right,
                        style: settings.arabicStyle(),
                      ),
                      if (settings.showLatin) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Bismillaahir Rahmaanir Raheem',
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: settings.latinFontSize,
                          ),
                        ),
                      ],
                      if (settings.showTranslation) ...[
                        const SizedBox(height: 8),
                        const Divider(),
                        Text(
                          'Dengan menyebut nama Allah Yang Maha Pemurah lagi Maha Penyayang.',
                          style: TextStyle(fontSize: settings.translationFontSize),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // === INFO ===
              Card(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Font Arab memakai Google Fonts (Amiri Quran & Scheherazade New). Butuh internet saat pertama kali dipakai, setelah itu tersimpan otomatis.',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}