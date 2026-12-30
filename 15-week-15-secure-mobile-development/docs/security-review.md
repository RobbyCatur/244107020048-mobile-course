# Security review P15

## Metode

Review memakai source aplikasi sendiri, konfigurasi Android, inventaris dependency, unit/widget test, dan percobaan build. Tidak ada kredensial produksi atau data pengguna nyata. Perbandingan sebelum/sesudah menggunakan snapshot P14 dan P15.

## Temuan dan tindak lanjut

| ID | Temuan dan bukti | Dampak | Perbaikan | Verifikasi dan status |
|---|---|---|---|---|
| SEC-001 | P14 tidak menetapkan `allowBackup` pada manifest | Data lokal berpotensi masuk mekanisme backup sesuai platform | `allowBackup=false` pada P15 | Manifest APK release mengonfirmasi allowBackup=false; pemulihan backup belum diuji |
| SEC-002 | Tidak ada network security config eksplisit | Kebijakan cleartext/CA kurang terlihat pada proyek | Manifest + XML menolak cleartext, hanya CA sistem | Test manifest/XML dan manifest APK release lulus; koneksi negatif belum diuji |
| SEC-003 | Handler Firebase P14 meneruskan `FlutterErrorDetails` dan objek error | Pesan error dapat mengandung data input | Handler P15 memakai `StateError` berlabel tetap, mempertahankan stack trace | Test source memeriksa label; dashboard belum tersedia |
| SEC-004 | Repository notes memasukkan `$e` ke `LocalFailure` | Detail internal SQLite dapat tampil pada UI | Pesan tetap, exception tidak digabungkan | Pemeriksaan source sebelum/sesudah di `evidence/hardening-diff.txt` |
| SEC-005 | Pertanyaan AI dapat berisi email, nomor panjang, atau bearer token | Pengiriman data yang tidak perlu ke layanan eksternal | Pemeriksaan pola sebelum panggilan repository | Unit test memeriksa penolakan dan 0 panggilan repository |
| SEC-006 | Aturan ignore belum mencakup keystore/env/config lokal | Risiko file sensitif ikut ditambahkan pada perubahan berikutnya | Tambahan ignore | Pemeriksaan aturan; tidak menghapus atau menulis ulang history |
| SEC-007 | Layar dapat direkam pada activity default | Isi catatan/key dapat tertangkap pada screenshot OS | `FLAG_SECURE` pada activity | Source diperiksa; hasil flag activity Android dicatat pada `evidence/device-release-check.json` |
| SEC-008 | Manifest gabungan P14 menambahkan permission advertising ID, atribusi, dan install referrer | Kemampuan akses data iklan yang tidak diperlukan aplikasi catatan | Hapus empat permission melalui manifest merger P15 | Bandingkan `evidence/permissions-before.txt` dengan manifest APK release |

## Pemetaan OWASP Mobile Top 10

| Kategori | Relevansi dan keputusan |
|---|---|
| M1 Improper Credential Usage | Key berada di secure storage dan header. Klien tetap bukan tempat ideal untuk secret bersama; backend diperlukan untuk produksi. |
| M2 Inadequate Supply Chain Security | Lockfile, daftar dependency dan versi tersedia. Belum ada bukti audit kerentanan menyeluruh. |
| M3 Insecure Authentication/Authorization | Tidak ada login/backend privat. Tidak mengklaim test IDOR, refresh, atau otorisasi server. |
| M4 Insufficient Input/Output Validation | Validasi judul dan panjang query/chat diuji; P15 menambah pemeriksaan pola input. Kontrol ini tidak mengenali seluruh PII. |
| M5 Insecure Communication | HTTPS dipakai dan cleartext dibatasi. Helper pinning tersedia untuk CA milik sendiri, belum dipasang pada endpoint pihak ketiga. |
| M6 Inadequate Privacy Controls | Catatan tidak otomatis dikirim ke AI; event beta memakai parameter tetap; pesan error direduksi. Retensi server belum diverifikasi. |
| M7 Insufficient Binary Protections | Build obfuscation memakai perintah codelab; hasil aktual dan hash artefak dicatat pada `evidence/android-build-results.json`. Obfuscation tidak dianggap pengamanan secret. |
| M8 Security Misconfiguration | Backup, cleartext, CA, dan screenshot diperketat. Manifest release hasil build diperiksa pada `evidence/release-manifest.txt`. |
| M9 Insecure Data Storage | Key memakai secure storage; isi notes masih SQLite biasa. Risiko data sensitif tetap terbuka. |
| M10 Insufficient Cryptography | Tidak ada algoritma kriptografi buatan sendiri. Plugin storage dan TLS sistem dipakai; review ini tidak menilai kekuatan algoritmanya. |

## Secure storage dan pinning

`TokenStore` mengikuti contoh codelab. Test mock memeriksa save/read/clear. Integration test juga menjalankan plugin Android dengan token sintetis pada namespace `p15_storage_demo`, memeriksa pembacaan dan penghapusan kedua key, serta membandingkan file preferensi. Hasilnya tercatat pada `evidence/integration-10inch.txt`. Pengujian ini tidak menilai kekuatan algoritma atau kondisi perangkat yang sudah dikuasai pihak lain. Tidak ada token nyata pada bukti.

`buildPinnedDio` tersedia sebagai helper. Belum ada sertifikat backend milik sendiri, sehingga helper tidak dipasang pada Gemini/JSONPlaceholder dan uji rotasi/pin gagal belum dijalankan. Tidak ada callback yang menerima semua sertifikat.

## AI Prompt Challenge

```text
Peran: reviewer keamanan aplikasi mobile.
Konteks: aplikasi Flutter dengan Dio, SQLite, secure storage, chat opsional, dan monitoring opsional. Aplikasi belum memiliki autentikasi JWT.
Tugas: petakan potongan manifest, handler error, dan validasi input ke OWASP Mobile Top 10 (2024). Untuk setiap temuan, berikan kategori, alasan, dampak, bukti yang perlu diperiksa, dan langkah verifikasi. Tandai ketidakpastian. Jangan mengarang API atau perilaku paket.
```

Review Codex menggunakan potongan source tanpa key atau data pribadi. Temuan backup tidak eksplisit, exception mentah, dan tidak adanya pemeriksaan input dibuktikan dengan perbandingan source lalu ditangani. Klaim bahwa aplikasi memiliki kelemahan refresh JWT ditolak karena aplikasi tidak mempunyai alur autentikasi tersebut. Usulan pinning pada domain pihak ketiga ditolak karena sertifikatnya tidak dikelola pemilik repo.

## Batas hasil

Hasil build release, instalasi perangkat, manifest, dan storage dicatat pada bukti Android terbaru. Uji pinning gagal belum dilakukan karena belum ada backend/CA sendiri. Distribusi dan telemetry dashboard belum dijalankan. MobSF tidak dijalankan. Tidak ada kesimpulan aplikasi aman hanya dari pencarian pola atau unit test.

## Secret scanning dan dependency

`tool/check-secrets.py` memeriksa pola Google API key, token GitHub, dan private key pada source platform serta Dart. Nilai yang cocok tidak dicetak; proses keluar dengan status gagal bila ada temuan. Workflow menjalankannya sebelum build P15. Hasil lokal tersimpan pada `evidence/secret-scan.txt`. Pemeriksaan pola ini tidak mendeteksi semua bentuk secret.

Dependency dipertahankan sesuai lockfile. `evidence/dependencies.txt` dan `evidence/outdated.txt` mencatat inventaris serta versi yang tersedia. Versi lebih baru tidak langsung diperlakukan sebagai kerentanan; pembaruan perlu diperiksa bersama changelog dan pengujian kompatibilitas.

## Hasil verifikasi Android

Analisis bersih, 69 unit/widget test lulus, dan 2 integration test lulus pada emulator `10inch` (Pixel Tablet, Android 15, API 35). Coverage: 348/426 baris (81,69%). APK dan AAB release berhasil dibuat. Alur tambah-cari-hapus juga lulus pada APK release yang dipasang di emulator. Secure storage native berhasil menyimpan, membaca, dan menghapus token sintetis; nilai uji tidak muncul sebagai teks biasa pada file preferensi. Activity release memiliki `FLAG_SECURE`, dan package release tidak berstatus debuggable.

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

Versi: `1.1.0+15`. Source berasal dari working tree di atas HEAD `938e9181e73e72b8b271eff85cd7b28ead3f61d7` pada saat pengujian. HEAD tersebut merupakan titik awal, bukan commit hasil P13-P15. Daftar hash source ada pada `evidence/source-manifest.json`; ukuran dan hash artefak ada pada `evidence/android-build-results.json`. Artefak berada pada folder `build/` lokal dan tidak dimasukkan ke Git.

| Artefak lokal | Ukuran byte | SHA-256 |
|---|---:|---|
| `build/app/outputs/flutter-apk/app-release.apk` | 51,408,675 | `e145416269eb8f69d022f5f020c281d05ddc48fba05af8e9a69a38176c14d22a` |
| `build/app/outputs/bundle/release/app-release.aab` | 51,382,248 | `bc3da136e1edf55106dff401c9bef507c78a5b6ef47acc54940c77d6239a8e30` |
| `build/symbols/app.android-arm.symbols` | 2,412,308 | `0d2c1ad81fd66db363a8598794969daa34ba2e76fa1bac46dbb0056443993491` |
| `build/symbols/app.android-arm64.symbols` | 2,833,656 | `b5f517a8d4b82bbfa4174404a99438ccbe70644ee0596fd5f08b862e27a7c233` |
| `build/symbols/app.android-x64.symbols` | 2,833,968 | `bbf6e8edd2ee2152c838742cf21854e860c7768d487938318cc6a455e771c06a` |

Signing memakai debug key untuk latihan. Belum ada keystore produksi atau distribusi ke tester eksternal.

## Kompatibilitas Firebase Android

Build awal menemukan metadata Kotlin 2.4.0 pada play-services-measurement 24.0.0, sementara compiler proyek masih 2.2.20. Kotlin Gradle Plugin diperbarui ke 2.4.21 dan R8 dioverride ke 9.1.57 melalui pluginManagement. Target JVM 17 dimigrasikan ke `kotlin.compilerOptions`; AGP 8.11.1 serta Gradle 8.14 dipertahankan. Versi dipilih berdasarkan [tabel kompatibilitas Kotlin](https://kotlinlang.org/docs/gradle-configure-project.html), [dukungan Kotlin pada Android](https://developer.android.com/build/kotlin-support), dan [petunjuk override R8](https://r8.googlesource.com/r8/+/refs/heads/main/README.md). Konfigurasi serta sumber rujukan tercatat pada `evidence/kotlin-compatibility.json`.

## Hasil storage dan layar Android

Dua integration test lulus: regresi catatan/monitoring dan secure storage native. Marker sintetis preferensi biasa ditemukan pada file preferensi aplikasi, sedangkan marker access/refresh token tidak ditemukan sebagai teks biasa; plugin tetap dapat membaca kedua nilai dan menghapusnya. Namespace storage terpisah menjaga key aplikasi yang sudah ada. Semua marker uji dihapus setelah pengujian. Log hanya mencatat putusan pemeriksaan.

`device-release-check.json` mencatat `FLAG_SECURE` pada window Android, versi release, serta status non-debuggable. Bukti ini memeriksa flag window; tidak mengklaim pengujian semua jalur rekaman atau perangkat yang sudah dikuasai. Tidak ada upaya melewati pembatasan tangkapan layar.
