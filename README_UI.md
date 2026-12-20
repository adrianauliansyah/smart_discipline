# Smart Discipline — Modern UI

Versi redesign antarmuka dari project asli. Warna teal/mint dipertahankan sebagai identitas dengan aksen yang lebih kontras, kartu putih, latar lembut, dan navigasi adaptif. Semua animasi memakai Flutter SDK, tanpa penambahan dependency.

## Menjalankan project

1. Simpan ZIP asli sebagai cadangan. Ekstrak ZIP revisi ke folder baru (jangan menimpa project yang sedang dikerjakan).
2. Buka folder `smart_discipline` yang berisi `pubspec.yaml` di VS Code.
3. Gunakan versi Flutter yang sama dengan project asli atau versi kompatibel dengan Dart >= 3.11 (lihat `pubspec.lock`).
4. Di terminal dalam folder tersebut, jalankan:

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

Untuk Chrome: `flutter run -d chrome`. Untuk memeriksa perangkat tersedia: `flutter devices`.
Untuk merapikan format Dart dengan formatter resmi: `dart format lib/ui lib/screens/active lib/widgets/main.dart lib/shared/smart_deciplane_shared.dart lib/screens/admin/admin_smart_deciplane.dart`.

## Struktur UI aktif

```text
lib/
  main.dart                         # Entry point asli (tidak berubah)
  widgets/main.dart                 # MaterialApp dan penghubung part
  ui/
    discipline_colors.dart           # Warna global
    discipline_theme.dart            # ThemeData, input, tombol, navigasi
    discipline_surfaces.dart         # BoxDecoration, gradient, shadow
    discipline_motion.dart           # Fade/slide dan animated progress
    discipline_layout.dart           # Grid statistik dan sidebar desktop
  screens/active/
    welcome_login.dart               # Splash dan login aktif
    main_shell.dart                  # Navigasi seluruh role
    teacher_pages.dart               # Guru
    parent_pages.dart                # Orang tua
    student_pages.dart               # Siswa dan prestasi
    profile_page.dart                # Profil seluruh role
  screens/admin/admin_smart_deciplane.dart # Admin
  shared/smart_deciplane_shared.dart       # Model/data demo dan widget bersama
```

File `screens/active/` menggunakan Dart `part` agar class dan identifier lama tetap berada dalam library yang sama. Import lama ke `widgets/main.dart` tetap bekerja. Halaman lama lain (termasuk `screens/login_screen.dart` dan `theme/app_theme.dart`) tidak dihapus atau di-redesign; alur aktif memakai tema `DisciplineTheme`. Enam file halaman lama memiliki 15 import relatif yang salah pada ZIP asli; jalurnya telah dibetulkan dari `../../` menjadi `../` tanpa perubahan isi fungsi.

## Perubahan visual

- Splash dan login dengan latar gradient teal, aksen geometris, form terpusat dan scrollable.
- Empat dashboard dan halaman profil memakai gradient gelap, warna teks lebih kontras, kartu dengan shadow halus.
- Kartu statistik menyesuaikan lebar ruang: 1, 2, atau 4 kolom. Tidak lagi mengunci tinggi berdasarkan aspect ratio.
- Navigasi bawah di ponsel dan sidebar mulai 900 logical pixels, memakai destinasi dan role yang sama.
- Fade/slide halaman dan animasi progress bar. Pengaturan reduce motion dihormati.
- `IndexedStack` tetap digunakan untuk menjaga state halaman ketika tab dipindah. Data yang diteruskan ke grafik/progress tetap sama.

## Batasan dan verifikasi

- Autentikasi asli masih mode demo lokal, bukan backend/database. Tidak ada fitur autentikasi baru.
- Model, data contoh, AdminDemoStore, alur login, validasi, pencarian, filter, form, aksi CRUD demo dan logout dipertahankan. Tidak ada package baru. `pubspec.yaml` dan `pubspec.lock` tetap sama.
- File cache `.dart_tool`, `build`, `.git`, konfigurasi IDE dan konfigurasi lokal SDK tidak disertakan di ZIP revisi. Flutter akan membangun kembali file hasil generate yang dibutuhkan. Riwayat Git asli tetap ada pada ZIP asli.
- Pemeriksaan struktur sumber, keseimbangan delimiter, dan lokasi import/part mencakup 36 file Dart dan tidak menemukan masalah tersisa pada pemeriksaan terbatas tersebut. Semua 30 class dari library aktif, fungsi login, konfigurasi role, model/data contoh, dan AdminDemoStore telah dibandingkan dengan ZIP asli. Flutter/Dart SDK tidak tersedia di lingkungan penyuntingan, sehingga `flutter analyze`, `flutter test`, dan kompilasi perangkat belum dapat dijalankan di sini. File `test/active_ui_smoke_test.dart` ditambahkan untuk membantu pengujian login, tab semua role, dan perubahan ukuran desktop ke mobile. Test lama tetap ada. Tidak ada klaim bebas error sebelum pengujian tersebut berhasil.
