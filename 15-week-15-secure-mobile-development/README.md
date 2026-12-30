| Key | Value |
|------|-----------------------|
| Nama | Robby Catur Wicaksono |
| NIM | 244107020048 |
| Kelas | TI - 3H |
| Mata Kuliah | Pemrograman Mobile |

Praktikum ini meninjau aplikasi catatan dari P14. Review mencakup aset, penyimpanan key, manifest Android, komunikasi jaringan, input chat, error monitoring, dan build release.

# Praktikum 1: Inventaris dan threat model

Aset yang ditinjau meliputi catatan, API key, pertanyaan chat, log error, cache artikel, signing key, serta dependency. [`docs/threat-model.md`](docs/threat-model.md) menghubungkan aset dengan ancaman, kontrol awal, dan tingkat risiko.

Aplikasi belum mempunyai backend login atau JWT. Karena itu, otorisasi objek, refresh token server, dan pencabutan sesi belum menjadi alur yang dapat diuji pada aplikasi ini.

# Praktikum 2: Hardening

| Perbaikan | Sebelum | Sesudah |
|------|-----------------------|---|
| Backup Android | Belum dibatasi eksplisit | `android:allowBackup="false"` |
| Jaringan Android | Belum ada network security config | Cleartext ditolak dan CA dibatasi ke CA sistem |
| Error monitoring | Objek error asli diteruskan | Label tetap dengan stack trace |
| Error SQLite | Pesan exception dimasukkan ke UI | Pesan tetap tanpa detail exception |
| Input chat | Validasi panjang dan persetujuan | Tambahan penolakan pola email, nomor panjang, dan bearer token |
| File sensitif | Aturan ignore template | Ignore untuk key, keystore, dan konfigurasi lokal |
| Permission iklan | Ditambahkan dependency Analytics | Advertising ID, atribusi, dan install referrer dihapus dari manifest gabungan |
| Layar Android | Dapat ditangkap seperti activity biasa | `FLAG_SECURE` |

`TokenStore` dan helper `buildPinnedDio` mengikuti [codelab P15](https://jti-polinema.github.io/flutter-codelab/15-minggu-15-secure-mobile-development/index.html). Cuplikan asli dan hasil pencocokan berada pada `docs/codelab/source-blocks.json` dan `docs/evidence/codelab-verification.json`. Helper pinning belum dihubungkan karena belum ada backend/CA milik sendiri.

# Praktikum 3: Pengujian dan build release

Test memeriksa penghapusan token, penolakan input sensitif sebelum I/O, serta regresi fitur catatan. Uji Android memakai token sintetis pada namespace storage terpisah, membandingkan keberadaan nilai uji pada preferensi biasa dan secure storage, lalu menghapus data uji.

Analisis bersih, 69 unit/widget test lulus, dan 2 integration test lulus pada emulator `10inch` (Pixel Tablet, Android 15, API 35). Coverage: 348/426 baris (81,69%). APK dan AAB release berhasil dibuat. Alur tambah-cari-hapus juga lulus pada APK release yang dipasang di emulator. Secure storage native berhasil menyimpan, membaca, dan menghapus token sintetis; nilai uji tidak muncul sebagai teks biasa pada file preferensi. Activity release memiliki `FLAG_SECURE`, dan package release tidak berstatus debuggable.

Build release memakai perintah obfuscation dari halaman:

```bash
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
flutter build apk --release --obfuscate --split-debug-info=build/symbols
```

APK/AAB dan simbol tersimpan di direktori `build/`; hash serta ukuran tercatat pada `docs/evidence/android-build-results.json`. Signing masih memakai debug key untuk latihan lokal.

<img src="screenshots/03-query-tidak-cocok-widget.png" width="240"> <img src="screenshots/05-monitoring-lokal-widget.png" width="240">

Gambar berasal dari render widget dengan data sintetis. Verifikasi flag layar Android dicatat pada bukti perangkat, tanpa melewati pembatasan screenshot.

# AI Prompt Challenge

Review AI memetakan source ke OWASP Mobile Top 10 (2024). Temuan backup, exception mentah, dan validasi input diperiksa melalui perbandingan source lalu diperbaiki. Prompt, koreksi atas hasil review, bukti sebelum/sesudah, dan status setiap temuan ada pada [`docs/security-review.md`](docs/security-review.md).

# Refactoring Challenge

Perbaikan backup, pesan error, validasi input, dan permission ditelusuri melalui [`docs/evidence/hardening-diff.txt`](docs/evidence/hardening-diff.txt). Hasil pengujian tetap mencakup regresi fitur catatan.

Usulan menguji refresh JWT ditolak karena alur autentikasi tersebut belum ada. Pinning domain pihak ketiga juga tidak diterapkan karena rotasi sertifikatnya berada di luar kendali proyek.

# Tugas

- [`docs/threat-model.md`](docs/threat-model.md): inventaris aset, ancaman, dan kontrol.
- [`docs/security-review.md`](docs/security-review.md): temuan, dampak, perbaikan, serta verifikasi.
- [`docs/risk-register.md`](docs/risk-register.md): risiko sisa, keputusan teknis, dan rencana satu sprint.

# Mini Project

Tiga aset utama untuk skenario catatan kampus adalah isi catatan, key layanan, dan signing key. Dua kontrol sebelum distribusi adalah perlindungan data sesuai klasifikasinya serta pemisahan secret layanan dari klien. SQLite biasa untuk data contoh dan batas request per sesi diterima sementara untuk latihan lokal.

## Cara menjalankan

```bash
flutter pub get
flutter analyze --fatal-infos
flutter test --coverage
flutter test integration_test/app_test.dart -d emulator-5554
flutter run
```

# Refleksi

Isi catatan pada SQLite biasa dan penggunaan key langsung di klien menjadi risiko utama bila aplikasi didistribusikan. Penggunaan data contoh membatasi ruang lingkup latihan, sedangkan penggunaan nyata memerlukan keputusan penyimpanan dan backend perantara.

Filter input membantu menahan beberapa pengiriman yang tidak disengaja, tetapi tidak mengenali seluruh data pribadi. Keputusan menerima risiko perlu ditinjau ulang saat aplikasi digunakan orang lain. Hasil test dan hardening yang tersedia tidak membuktikan seluruh risiko telah tertutup.

# Referensi

- [Codelab pertemuan](https://jti-polinema.github.io/flutter-codelab/15-minggu-15-secure-mobile-development/index.html)
- [OWASP Mobile Top 10](https://owasp.org/www-project-mobile-top-10/)
- [Flutter: Obfuscation](https://docs.flutter.dev/deployment/obfuscate)
