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
