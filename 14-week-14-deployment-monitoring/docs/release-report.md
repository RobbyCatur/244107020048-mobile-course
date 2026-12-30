# Laporan kandidat beta P14

## Kandidat

Kandidat lokal `1.1.0+14` melanjutkan P13 dengan adapter Firebase dan halaman Pemeriksaan Beta. Tag rilis dan tester eksternal belum ditetapkan. Pengujian dilakukan pada emulator milik pengembang.

## Hasil verifikasi Android

Analisis bersih, 65 unit/widget test lulus, dan 1 integration test lulus pada emulator `10inch` (Pixel Tablet, Android 15, API 35). Coverage: 334/412 baris (81,07%). APK dan AAB release berhasil dibuat. Alur tambah-cari-hapus juga lulus pada APK release yang dipasang di emulator.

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

Versi: `1.1.0+14`. Source berasal dari working tree di atas HEAD `938e9181e73e72b8b271eff85cd7b28ead3f61d7` pada saat pengujian. HEAD tersebut merupakan titik awal, bukan commit hasil P13-P15. Daftar hash source ada pada `evidence/source-manifest.json`; ukuran dan hash artefak ada pada `evidence/android-build-results.json`. Artefak berada pada folder `build/` lokal dan tidak dimasukkan ke Git.

| Artefak lokal | Ukuran byte | SHA-256 |
|---|---:|---|
| `build/app/outputs/flutter-apk/app-release.apk` | 54,635,483 | `1a3ff536de0dd9998c5b208c8b4f1981cfcd823e61170bef0af347c7c1396cc9` |
| `build/app/outputs/bundle/release/app-release.aab` | 54,736,746 | `a3f38bc1abb2f0947e9211e49e863272b1d6d6197d40794b4c76c2e4bde07100` |

Signing memakai debug key untuk latihan. Belum ada keystore produksi atau distribusi ke tester eksternal.

## Kompatibilitas Firebase Android

Build awal menemukan metadata Kotlin 2.4.0 pada play-services-measurement 24.0.0, sementara compiler proyek masih 2.2.20. Kotlin Gradle Plugin diperbarui ke 2.4.21 dan R8 dioverride ke 9.1.57 melalui pluginManagement. Target JVM 17 dimigrasikan ke `kotlin.compilerOptions`; AGP 8.11.1 serta Gradle 8.14 dipertahankan. Versi dipilih berdasarkan [tabel kompatibilitas Kotlin](https://kotlinlang.org/docs/gradle-configure-project.html), [dukungan Kotlin pada Android](https://developer.android.com/build/kotlin-support), dan [petunjuk override R8](https://r8.googlesource.com/r8/+/refs/heads/main/README.md). Konfigurasi serta sumber rujukan tercatat pada `evidence/kotlin-compatibility.json`.

## Demonstrasi alternatif dan hasil uji

APK release diuji pada emulator `10inch`: tambah, cari, dan hapus catatan berhasil; halaman beta menampilkan mode lokal; event `beta_feedback_sent` dan error nonfatal buatan berhasil dicatat oleh kolektor lokal. Integration test juga memeriksa satu event `beta_feedback_sent:home` dan satu error pada objek monitoring. Screenshot `screenshots/06-catatan-release-10inch.png` serta `screenshots/07-monitoring-release-10inch.png` berasal dari APK release Android.

Adapter Firebase sudah termasuk dalam build Android. Belum ada konfigurasi proyek Firebase, sehingga pengiriman jaringan, event/error pada dashboard, crash-free users/sessions, serta distribusi melalui Play/Firebase belum diuji. Kolektor lokal hanya memverifikasi alur aplikasi.

## Temuan, dampak, dan keputusan

| Temuan | Dampak | Keputusan |
|---|---|---|
| Konfigurasi Firebase belum tersedia | Dashboard dan telemetry cloud belum dapat diverifikasi | Gunakan kolektor lokal sebagai demonstrasi alternatif |
| Signing masih debug key | Kandidat belum sesuai distribusi produksi | Tahan distribusi eksternal |
| Build dan alur utama Android berhasil | Kandidat lokal dapat diuji pada emulator | Lanjutkan konfigurasi layanan ketika akses tersedia |
| Handler P14 meneruskan objek error asli | Exception dapat memuat input sensitif | Redaksi label error diterapkan dan diuji pada P15 |

## Penggunaan AI

Codex membantu review adapter dan test dengan source serta exception sintetis. Konteks yang dibagikan hanya nama event tetap, mode konfigurasi, dan alur pemanggilan. Tidak ada log pengguna atau credential yang dibagikan.

```text
Tinjau alur monitoring Flutter ini. Jangan menganggap fake sebagai bukti Firebase.
Periksa inisialisasi, nama event, parameter pribadi, jalur kegagalan, dan batas konfigurasi.
Sertakan bukti yang masih diperlukan sebelum distribusi.
```

Saran diverifikasi melalui source, unit/widget test, integration test, dan APK release. Klaim dashboard berhasil dari keberhasilan kolektor lokal ditolak.

## Keputusan rilis dan langkah berikutnya

Kandidat tetap lokal. Setelah proyek Firebase serta signing tersedia, selesaikan konfigurasi FlutterFire, jalankan satu event dan satu error nonfatal buatan, lalu cocokkan versi/perangkat/stack trace pada dashboard. Setelah itu unggah kandidat secara privat, undang tester yang ditentukan, dan kumpulkan laporan berisi versi, OS, langkah reproduksi, hasil yang diharapkan, hasil aktual, serta bukti yang disamarkan.

Perluasan beta ditahan sampai konfigurasi layanan, signing, dan bukti tester tersedia. Tidak ada kesimpulan mengenai crash-free users/sessions dari pengujian lokal ini.
