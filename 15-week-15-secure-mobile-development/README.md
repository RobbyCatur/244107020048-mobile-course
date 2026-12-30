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
