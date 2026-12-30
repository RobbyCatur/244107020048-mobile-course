| Key | Value |
|------|-----------------------|
| Nama | Robby Catur Wicaksono |
| NIM | 244107020048 |
| Kelas | TI - 3H |
| Mata Kuliah | Pemrograman Mobile |

Praktikum ini melanjutkan aplikasi dan pengujian P12. Fokus P13 adalah menjalankan pemeriksaan yang sama melalui GitHub Actions dan menyiapkan APK serta AAB sebagai artefak.

# Praktikum 1: Workflow CI

Workflow [`.github/workflows/flutter-ci.yml`](../.github/workflows/flutter-ci.yml) mengikuti urutan [codelab P13](https://jti-polinema.github.io/flutter-codelab/13-minggu-13-ci-cd-automation/index.html): checkout, setup Flutter, dependency, format, analisis, dan test. Permission memakai `contents: read`; concurrency membatalkan run lama pada referensi yang sama.

Repo berisi beberapa proyek Flutter, sehingga workflow memakai matrix P13-P15 dan `working-directory` untuk setiap proyek. Setup Java 17 ditambahkan untuk build Android. Cuplikan asli halaman tersimpan di [`docs/codelab/source-blocks.json`](docs/codelab/source-blocks.json).

# Praktikum 2: Build dan artefak

Setelah test lulus, workflow membangun APK dan AAB release, lalu menyimpannya dengan retensi tujuh hari. Nama dan lokasi artefak dibedakan per proyek. Build P15 memakai obfuscation dan menyimpan simbol secara terpisah.

Script [`tool/check-local.ps1`](tool/check-local.ps1) menjalankan urutan lokal dan berhenti saat sebuah perintah gagal. Untuk lingkungan Windows ini, script memakai lokasi socket sementara Java serta batas dua worker Gradle yang sudah diuji pada P9-P12.

# Praktikum 3: Versioning dan konfigurasi

Versi kandidat P13 adalah `1.1.0+13`. Token privat, password, dan keystore tidak dimasukkan ke workflow. Nama model merupakan konfigurasi publik, sedangkan nilai `--dart-define` tetap ikut terkompilasi ke aplikasi.

Kandidat memakai debug signing untuk pengujian lokal. Riwayat Git folder P13 mencatat perubahan source; tag rilis serta artefak GitHub Actions belum dibuat.

# Tugas: Hasil pemeriksaan

Analisis bersih, 63 unit/widget test lulus, dan 1 integration test lulus pada emulator `10inch` (Pixel Tablet, Android 15, API 35). Coverage: 308/381 baris (80,84%). APK dan AAB release berhasil dibuat. Alur tambah-cari-hapus juga lulus pada APK release yang dipasang di emulator.

Bukti dan penyesuaian workflow tercatat di [`docs/ci-report.md`](docs/ci-report.md). Workflow sudah diperiksa strukturnya secara lokal. Run GitHub Actions dan unduhan artefak remote belum dilakukan. Workflow dapat dijalankan melalui pemicu manual atau pull request ke main.

<img src="screenshots/06-catatan-release-10inch.png" width="280">

Bukti tampilan berasal dari APK release pada emulator.

## Cara menjalankan

```powershell
./tool/check-local.ps1
```

# Refleksi

Formatter, analisis, dan test membantu menemukan perubahan yang bermasalah sebelum build. Untuk menyelidiki kegagalan, diperlukan perintah, versi Flutter/Java/Gradle, source yang digunakan, serta stack trace.

Signing, konfigurasi layanan, dan hasil pengujian perangkat perlu diperiksa sebelum distribusi. Keberhasilan build lokal menjadi bukti build pada lingkungan tersebut; hasil run Actions harus diperiksa tersendiri.

# Referensi

- [Codelab pertemuan](https://jti-polinema.github.io/flutter-codelab/13-minggu-13-ci-cd-automation/index.html)
- [GitHub Actions](https://docs.github.com/en/actions)
- [Flutter: Build and release an Android app](https://docs.flutter.dev/deployment/android)
