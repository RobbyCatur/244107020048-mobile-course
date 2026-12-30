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
