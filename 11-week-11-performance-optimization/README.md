| Key | Value |
|------|-----------------------|
| Nama | Robby Catur Wicaksono |
| NIM | 244107020048 |
| Kelas | TI - 3H |
| Mata Kuliah | Pemrograman Mobile |

Praktikum ini melanjutkan aplikasi P10 dengan indeks pencarian, pemilihan nilai provider yang lebih sempit, dan pemisahan baris catatan. Ketiga perubahan berada pada fitur yang sudah ada. Tidak ada penambahan gambar, pagination, atau dependency cache untuk memenuhi daftar teknik secara paksa.

# Praktikum 1: Baseline dan temuan

Filter P10 menormalisasi seluruh judul pada setiap query. P11 menyimpan indeks judul sepanjang snapshot daftar tidak berubah. Pengukuran fungsi sebelum dan sesudah memakai data serta query yang sama. Rincian ada pada [`docs/performance-findings.md`](docs/performance-findings.md) dan [`docs/performance-report.md`](docs/performance-report.md).

P10 sebagai baseline dan P11 sebagai versi optimasi berhasil dijalankan dalam mode profile pada emulator `10inch`. Rekaman mencakup waktu frame, timeline, allocation profile, dan heap snapshot sebelum serta sesudah skenario yang sama.
