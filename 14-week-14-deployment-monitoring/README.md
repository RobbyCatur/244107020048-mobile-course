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
