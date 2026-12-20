Berikut PRD untuk aplikasi baca Al-Qur'an berbasis Flutter dengan fitur target khatam otomatis.

---

### PRODUCT REQUIREMENTS DOCUMENT (PRD)
Nama Produk: [Nama Aplikasi, misal: KhatamKu]
Platform: Flutter (Android & iOS)
Versi: 1.0 MVP

#### 1. Ringkasan Produk
Aplikasi baca Al-Qur'an offline yang membantu pengguna untuk konsisten membaca dan menyelesaikan khatam (hatam) sesuai target waktu yang ditentukan. Aplikasi akan secara otomatis membagi total bacaan menjadi jadwal harian berdasarkan frekuensi baca pengguna.

#### 2. Tujuan & Masalah yang Diselesaikan
•  Masalah: Pengguna sulit konsisten dan tidak tahu harus membaca berapa banyak per hari untuk hatam dalam waktu tertentu.
•  Tujuan: Memberikan panduan baca yang jelas, terukur, dan memotivasi dengan sistem penanda (bookmark) dan checklist jadwal.

#### 3. Target Pengguna
Muslim yang ingin rutin membaca Al-Qur'an, terutama yang sedang mengejar target khatam (misal: Ramadhan, target bulanan).

#### 4. Sumber Data Al-Qur'an
Data akan disimpan secara lokal (offline-first) menggunakan file JSON atau XML yang dibundle dalam aplikasi.

Struktur data minimal yang dibutuhkan:
•  Surah: id, name_arabic, name_latin, name_translation, total_verses, revelation_place
•  Ayat: surah_id, verse_number, text_arabic, text_latin (transliterasi), translation_id, juz, page (halaman Mushaf Madinah 604 halaman)

Rekomendasi: Gunakan JSON karena lebih ringan dan parsing di Flutter lebih cepat. Simpan di assets/data/quran.json.

#### 5. Fitur Utama (MVP)

5.1. Membaca Al-Qur'an
•  Daftar 114 Surah dengan pencarian.
•  Tampilan baca per Surah dan per Halaman (mode Mushaf).
•  Opsi tampil/sembunyi: Terjemahan Bahasa Indonesia, Transliterasi Latin.
•  Pengaturan ukuran font Arab.

5.2. Penanda (Bookmark)
Pengguna dapat menandai 2 jenis:
•  Tandai Ayat: Tekan lama pada ayat > "Tandai Ayat". Bisa ditambah catatan pribadi.
•  Tandai Halaman / Terakhir Dibaca: Tombol "Tandai Terakhir Baca" untuk menyimpan posisi terakhir. Aplikasi akan menampilkan shortcut "Lanjut Membaca" di Beranda.
•  Halaman khusus "Bookmark Saya" untuk melihat semua tanda.

5.3. Target Khatam & Penjadwalan Otomatis (Fitur Inti)

Alur Pengguna:
1. Pengguna masuk menu "Target Khatam" > "Buat Target Baru".
2. Input: 
   •  Durasi Target: 7 hari, 15 hari, 30 hari (1 bulan), 60 hari, atau kustom (pilih tanggal selesai).
   •  Frekuensi Baca per Hari: 1x, 2x, 3x, 5x (misal: setelah sholat fardhu).
   •  Titik Awal: Mulai dari Al-Fatihah (Juz 1) atau dari posisi terakhir.
3. Sistem menghitung otomatis.

Logika Perhitungan:
Total Halaman Mushaf = 604 halaman.
Total Sesi Baca = Durasi Hari x Frekuensi per Hari
Halaman per Sesi = Total Halaman / Total Sesi Baca (dibulatkan ke atas)

Contoh Skenario Sesuai Request Anda:
•  Target: 30 hari
•  Frekuensi: 5 kali sehari
•  Total Sesi = 30 x 5 = 150 sesi
•  Halaman per Sesi = 604 / 150 = 4,02 -> 4-5 halaman per sesi

Sistem akan membuat jadwal:
•  Hari 1 - Sesi 1 (Subuh): Hal. 1 - 4 (Al-Fatihah 1 s/d Al-Baqarah 25)
•  Hari 1 - Sesi 2 (Dzuhur): Hal. 5 - 8 (Al-Baqarah 26 - 48)
•  ... dan seterusnya sampai Hari 30 Sesi 5 selesai di Hal. 604.

5.4. Checklist & Progres Jadwal
•  Tampilan kalender/list jadwal per hari.
•  Setiap sesi memiliki status: Belum, Selesai.
•  Pengguna menekan tombol "Mulai Baca" pada sesi -> diarahkan ke halaman awal sesi tersebut.
•  Setelah selesai, pengguna menekan tombol "Tandai Selesai" / checkbox.
•  Dashboard menampilkan: Persentase progres (misal 25%), sisa hari, sisa halaman, dan streak (hari beruntun).
•  Jika pengguna tertinggal (melewatkan sesi), sistem menampilkan status "Terlambat" dan menawarkan opsi "Jadwal Ulang Sisa Bacaan" untuk membagi ulang sisa halaman ke sisa hari yang ada.

#### 6. User Flow Utama
Beranda -> Lihat progres & jadwal hari ini -> Klik sesi -> Halaman Baca -> Selesai -> Tandai Selesai -> Kembali ke Beranda (progres terupdate)
