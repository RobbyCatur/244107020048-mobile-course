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
