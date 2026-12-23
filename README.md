# Smart Discipline

**Student Discipline Monitoring System**

Aplikasi Android untuk membantu sekolah memantau kedisiplinan siswa, mengelola absensi dan pelanggaran, serta menyampaikan informasi kepada orang tua. Dikembangkan menggunakan Flutter dan Firebase sebagai proyek Ujian Akhir Semester (UAS).

[![Download APK](https://img.shields.io/badge/Download_APK-v1.0.0-176451?style=for-the-badge&logo=android&logoColor=white)](https://github.com/adrianauliansyah/smart_discipline/releases/download/v1.0.0/Smart_Discipline_v1.0.apk)

![Flutter](https://img.shields.io/badge/Flutter-Mobile-02569B?logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Backend-FFCA28?logo=firebase&logoColor=black)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)

## Unduh aplikasi

**[Download Smart Discipline v1.0.0 (.apk)](https://github.com/adrianauliansyah/smart_discipline/releases/download/v1.0.0/Smart_Discipline_v1.0.apk)**

| Informasi | Keterangan |
|---|---|
| Versi | 1.0.0 |
| Platform | Android |
| Ukuran APK | 53,1 MiB (55.711.602 byte) |
| Tanggal rilis | 23 Desember 2026 |
| Build | Release dengan keystore khusus |

[GitHub Releases](https://github.com/adrianauliansyah/smart_discipline/releases/tag/v1.0.0) · [Halaman download alternatif](https://adrianauliansyah.github.io/smart_discipline/)

### Cara instalasi

1. Buka link download APK menggunakan perangkat Android.
2. Buka file `Smart_Discipline_v1.0.apk` yang telah diunduh.
3. Jika diminta, izinkan instalasi dari sumber tersebut. Pastikan file berasal dari repository ini.
4. Instal aplikasi dan buka Smart Discipline.
5. Login menggunakan akun yang tersedia atau lakukan registrasi dan verifikasi email sesuai alur autentikasi.
6. Akun baru memerlukan persetujuan admin sebelum mendapatkan akses sesuai perannya.

Aplikasi membutuhkan koneksi internet untuk autentikasi dan sinkronisasi data Firebase. Jika pernah memasang versi debug dengan sertifikat berbeda, hapus versi tersebut terlebih dahulu (data lokal dan sesi login dapat hilang).

## Fitur utama

- Autentikasi dengan email/password dan Google Sign-In, verifikasi email, serta reset password.
- Dashboard berdasarkan empat peran pengguna: admin, guru, siswa, dan orang tua.
- Manajemen data pengguna, siswa, guru, orang tua, kelas, dan relasi sekolah.
- Pencatatan absensi harian: Hadir, Sakit, Izin, dan Alfa.
- Pencatatan dan penyelesaian pelanggaran serta perhitungan skor kedisiplinan otomatis.
- Pencatatan prestasi mandiri siswa.
- Statistik sekolah dan informasi absensi serta kedisiplinan.
- Notifikasi orang tua secara real-time saat aplikasi digunakan.
- Integrasi WhatsApp untuk pengiriman pesan secara manual oleh admin.
- Monitoring aktivitas aplikasi berdasarkan perubahan data yang tersedia bagi admin.

## Hak akses pengguna

| Peran | Fungsi utama |
|---|---|
| Admin | Mengelola akun dan data sekolah, memantau rekap, statistik, serta aktivitas aplikasi. |
| Guru | Mencatat dan mengoreksi absensi serta pelanggaran siswa pada kelas yang menjadi tanggung jawabnya. |
| Siswa | Melihat absensi, pelanggaran, dan skor sendiri serta mencatat prestasi pribadi. |
| Orang tua | Memantau absensi, pelanggaran, prestasi, dan notifikasi anak yang terhubung dengan akunnya. |

## Teknologi dan arsitektur

| Teknologi | Kegunaan |
|---|---|
| Flutter dan Dart | Antarmuka serta logika aplikasi Android |
| Firebase Authentication | Registrasi, login, verifikasi, dan pengelolaan sesi |
| Cloud Firestore | Penyimpanan dan sinkronisasi data |
| Firebase Security Rules | Pembatasan akses berdasarkan autentikasi, status, peran, dan relasi pengguna |
| Firebase Emulator Suite | Pengujian aturan keamanan secara terisolasi |
| GitHub Releases | Distribusi APK |
| GitHub Pages | Halaman alternatif unduhan APK |

Alur sistem: **Pengguna → aplikasi Flutter → Firebase Authentication / Cloud Firestore → Security Rules**. Aplikasi menggunakan layanan Firebase untuk autentikasi dan penyimpanan data; Security Rules membatasi operasi Cloud Firestore.

## Struktur proyek

```text
smart_discipline/
├── android/          # Konfigurasi Android dan signing
├── lib/              # Source code Flutter
│   ├── screens/      # Halaman dan dashboard
│   ├── services/     # Autentikasi dan logika aplikasi
│   └── main.dart     # Entry point
├── test/             # Pengujian Flutter
├── rules-test/       # Pengujian Firebase Security Rules
├── docs/             # Halaman download GitHub Pages
├── web/              # Konfigurasi platform web Flutter
├── firestore.rules   # Aturan akses database
├── firebase.json     # Konfigurasi Firebase
└── pubspec.yaml      # Dependensi Flutter
```

## Hasil pengujian

| Pengujian | Hasil |
|---|---|
| Flutter Test | 27/27 berhasil |
| Firebase Security Rules Test | 133/133 berhasil |
| Pengujian Android pada Infinix HOT 30 (Android 14) | 16/16 berhasil |
| Release signing | Sertifikat release terverifikasi |
| Pengujian APK release | Berhasil |
| Unduhan APK melalui GitHub Releases | Berhasil |

Pengujian tersebut merupakan hasil pengembangan dan validasi versi 1.0.0. Notifikasi merupakan notifikasi dalam aplikasi, bukan layanan push di latar belakang. Prestasi dicatat mandiri oleh siswa dan tidak menambah skor kedisiplinan. Monitoring aktivitas menampilkan perubahan data yang tersedia, bukan audit log permanen atau pemantauan perangkat pribadi.

## Menjalankan source code

Prasyarat: Flutter SDK, Android SDK, Java yang kompatibel dengan konfigurasi Gradle, dan perangkat Android atau emulator.

```bash
git clone https://github.com/adrianauliansyah/smart_discipline.git
cd smart_discipline
git checkout feature/firebase-integration
flutter pub get
flutter run
```

Untuk menjalankan pengujian Flutter:

```bash
flutter test
```

Konfigurasi klien Firebase mengarah ke proyek aplikasi. Pengembang yang ingin menggunakan backend sendiri perlu mengonfigurasi Firebase miliknya, mengaktifkan metode autentikasi yang diperlukan, serta menerapkan aturan keamanan yang sesuai. Akses ke data sekolah tetap memerlukan akun yang sah dan persetujuan admin.

Build release bertanda tangan resmi membutuhkan keystore milik pengembang, alias `smartdiscipline`, dan environment variable `SMART_DISCIPLINE_KEYSTORE_PASSWORD`. Keystore dan password tidak disertakan dalam repository. Jangan menyimpan kredensial pribadi pada source code.

## Ruang lingkup proyek

Proyek UAS ini berfokus pada aplikasi Android. GitHub Pages digunakan hanya sebagai halaman distribusi APK, bukan sebagai aplikasi Smart Discipline berbasis web.

## Pengembang

**Adrianauliansyah** — proyek Ujian Akhir Semester.

GitHub: [@adrianauliansyah](https://github.com/adrianauliansyah)
