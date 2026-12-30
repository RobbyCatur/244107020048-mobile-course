# Laporan CI P13

## Konfigurasi workflow

Workflow root `.github/workflows/flutter-ci.yml` mengikuti urutan codelab: checkout, setup Flutter, dependency, format, analisis, test, APK, AAB, dan upload artefak. Event memakai push/pull request ke `main` serta pemicu manual, permission `contents: read`, dan concurrency per referensi.

Matrix dan `working-directory` menyesuaikan tiga folder Flutter P13-P15. Java 17 disiapkan untuk Android. Nama/path artefak dibedakan per proyek; retensi tujuh hari. P15 menambahkan pemeriksaan pola credential, build obfuscation, serta artefak simbol terpisah. Cuplikan asli tersimpan pada `codelab/source-blocks.json` dan hasil pemeriksaan YAML pada `evidence/workflow-validation.txt`.

## Hasil verifikasi Android

Analisis bersih, 63 unit/widget test lulus, dan 1 integration test lulus pada emulator `10inch` (Pixel Tablet, Android 15, API 35). Coverage: 308/381 baris (80,84%). APK dan AAB release berhasil dibuat. Alur tambah-cari-hapus juga lulus pada APK release yang dipasang di emulator.

| Pemeriksaan | Bukti |
|---|---|
| Dependency | `evidence/pub-get-android-retry.txt` |
| Format | `evidence/format-android-retry.txt` |
| Analisis | `evidence/analyze-android-retry.txt` |
| Unit/widget dan coverage | `evidence/tests-android-retry.txt`, `evidence/android-validation.json` |
| Integrasi SQLite dan plugin | `evidence/integration-10inch.txt` |
| Build APK/AAB | `evidence/release-apk.txt`, `evidence/release-aab.txt` |
| Manifest APK release | `evidence/release-manifest.txt` |
| Instalasi dan alur release | `evidence/device-release-check.json` |

Build memakai pengaturan proses Java/Gradle yang sudah diuji pada P9-P12: direktori socket `D:/new`, dua worker, kompilasi Kotlin dalam proses, serta heap Gradle 2 GB. Perubahan variabel lingkungan hanya berlaku pada proses build. Log `build-apk.txt`/`build-aab.txt` lama merekam percobaan sebelum perbaikan; bukti terbaru memakai nama `release-apk.txt` dan `release-aab.txt`.

## Identitas kandidat dan artefak

Versi: `1.1.0+13`. Source berasal dari working tree di atas HEAD `938e9181e73e72b8b271eff85cd7b28ead3f61d7` pada saat pengujian. HEAD tersebut merupakan titik awal, bukan commit hasil P13-P15. Daftar hash source ada pada `evidence/source-manifest.json`; ukuran dan hash artefak ada pada `evidence/android-build-results.json`. Artefak berada pada folder `build/` lokal dan tidak dimasukkan ke Git.

| Artefak lokal | Ukuran byte | SHA-256 |
|---|---:|---|
| `build/app/outputs/flutter-apk/app-release.apk` | 53,583,314 | `2d67c2aa0c1391f173f12be32ccf2cce8a0ccacd67ede1e3dddb17e5204cdf76` |
| `build/app/outputs/bundle/release/app-release.aab` | 52,759,170 | `6ebf6db0c51eb472264651ee7cde5fc5391389f2a6a2e8c7b964e287e56c0d00` |

Signing memakai debug key untuk latihan. Belum ada keystore produksi atau distribusi ke tester eksternal.

## Hasil lokal dan Actions

Format, analisis, test, build, serta instalasi release sudah diverifikasi secara lokal. Workflow tidak mengabaikan kegagalan test. Belum ada URL run atau artefak Actions. Workflow dipicu oleh push ke main, pull request ke main, atau pemicu manual; push branch praktikum saja tidak menjalankannya. Kegagalan test pada runner GitHub dan unduhan artefak masih perlu dibuktikan melalui run remote.

Kandidat berikutnya pada P14 memakai `1.1.0+14`; nomor build dinaikkan untuk membedakan artefaknya. Riwayat Git folder praktikum mencatat source final; tag rilis belum dibuat. Signing dan konfigurasi layanan perlu diperiksa sebelum distribusi.
