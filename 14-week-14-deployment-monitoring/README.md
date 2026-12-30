| Key | Value |
|------|-----------------------|
| Nama | Robby Catur Wicaksono |
| NIM | 244107020048 |
| Kelas | TI - 3H |
| Mata Kuliah | Pemrograman Mobile |

Praktikum ini melanjutkan P13 dengan kandidat beta `1.1.0+14`, halaman pemeriksaan beta, serta adapter Firebase Crashlytics dan Analytics. Pengujian memakai kolektor lokal karena konfigurasi Firebase belum tersedia.

# Praktikum 1: Kandidat beta

Versi dan build number ditetapkan pada `pubspec.yaml`. Pemeriksaan format, analisis, test, build APK/AAB, serta identitas source dicatat dalam [`docs/release-report.md`](docs/release-report.md).

Kandidat dipasang pada emulator `10inch` untuk memeriksa alur utama. Signing masih menggunakan debug key untuk latihan lokal. Distribusi melalui Play Internal testing atau Firebase App Distribution belum dilakukan.

# Praktikum 2: Monitoring

`Monitoring` menyediakan operasi `feedbackSent()` dan `recordTestError()`. `LocalMonitoring` menyimpan event serta jumlah error uji di memori. Mode tersebut tampil pada halaman Pemeriksaan Beta.

Adapter mengikuti [codelab P14](https://jti-polinema.github.io/flutter-codelab/14-minggu-14-deployment-monitoring/index.html). Event `beta_feedback_sent` memakai parameter tetap `screen_name: home`, tanpa isi catatan atau pertanyaan chat. Tombol error mencatat error nonfatal buatan.

Firebase diinisialisasi jika build memakai `ENABLE_FIREBASE=true`. Jika konfigurasi platform belum tersedia, aplikasi memakai kolektor lokal. Cuplikan halaman disimpan pada [`docs/codelab/source-blocks.json`](docs/codelab/source-blocks.json).

# Praktikum 3: Pengujian dan tindak lanjut

Unit/widget test memeriksa kolektor, isi event, dan interaksi tombol. Integration test memeriksa tambah-cari-hapus pada SQLite, navigasi ke halaman beta, pencatatan event, serta pencatatan error nonfatal di Android.

Analisis bersih, 65 unit/widget test lulus, dan 1 integration test lulus pada emulator `10inch` (Pixel Tablet, Android 15, API 35). Coverage: 334/412 baris (81,07%). APK dan AAB release berhasil dibuat. Alur tambah-cari-hapus juga lulus pada APK release yang dipasang di emulator.

<img src="screenshots/06-catatan-release-10inch.png" width="240"> <img src="screenshots/07-monitoring-release-10inch.png" width="240">

Bukti berasal dari APK release yang dipasang pada emulator. Halaman beta menunjukkan kolektor lokal.

# Tugas: Laporan rilis

[`docs/release-report.md`](docs/release-report.md) mencatat identitas kandidat, hasil uji, temuan, dampak, keputusan, dan penggunaan AI. Dashboard Crashlytics/Analytics serta distribusi belum diuji karena proyek Firebase dan akses distribusi belum tersedia. Kolektor lokal menjadi demonstrasi alternatif sesuai ketentuan codelab.

## Cara menjalankan

```bash
flutter pub get
flutter analyze --fatal-infos
flutter test --coverage
flutter run
```

Setelah konfigurasi FlutterFire tersedia, gunakan `flutter run --dart-define=ENABLE_FIREBASE=true` untuk menguji adapter layanan.

# Refleksi

Sebelum memperluas beta, diperlukan kandidat yang dapat ditelusuri, hasil uji perangkat, umpan balik tester, serta event/error yang sudah cocok dengan versi pada dashboard. Distribusi ditahan selama signing dan konfigurasi layanan belum siap.

Isi catatan, pertanyaan, key, email, serta pengenal pengguna tidak diperlukan untuk event beta ini. Review AI memakai konteks sintetis dan diperiksa melalui source serta test.

# Referensi

- [Codelab pertemuan](https://jti-polinema.github.io/flutter-codelab/14-minggu-14-deployment-monitoring/index.html)
- [FlutterFire setup](https://firebase.google.com/docs/flutter/setup)
- [Firebase Crashlytics](https://firebase.google.com/docs/crashlytics/flutter/get-started)
