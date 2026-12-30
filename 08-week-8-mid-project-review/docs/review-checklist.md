# Checklist mid project review

## Audit awal Git

Perintah `git log --oneline -15`, `git branch -a`, dan `git status --short` sudah dijalankan. Output awal tersimpan di `evidence/git-*-before.txt`. HEAD awal tercatat di `evidence/git-head.txt`; hash itu bukan commit hasil P8.

Temuan audit:

- Branch aktif semula `main`; `develop` belum ada. Branch `develop` kemudian dibuat pada HEAD yang sama, disusul branch kerja `feature/p8-mid-project-review` dari `develop`. Tidak dilakukan pull, push, merge, atau perubahan riwayat.
- Source P7 dan hasil P9-P15 belum tercatat di Git. Jika semuanya dimasukkan sekaligus, review satu fitur akan sulit. Source dasar P7 perlu menjadi baseline tersendiri sebelum patch P8 diterbitkan.
- Ada branch lokal lain (`backup-perbaikan`, `fix-from-A`). Umur, pemilik, dan kelayakan penghapusannya belum diverifikasi; tidak dihapus.
- Ada HTML dan direktori pendukung P5 yang belum tercatat. Berkas tersebut sudah ada sebelum pengerjaan ini dan tidak diubah.
- Pesan commit yang terlalu umum ada di riwayat. Log tidak cukup untuk memastikan branch asal setiap commit atau apakah tiap commit melewati PR.

## Simulasi perbaikan pesan commit

Ini latihan menulis ulang, bukan `amend` atau `rebase`. Path perubahan ketiga commit diperiksa dengan `git show --stat`; diff README AI Challenge juga dibaca agar konteks minggu tidak ditebak dari urutan log.

| Hash | Pesan asli | Usulan pesan | Alasan |
|---|---|---|---|
| `95ddf73` | `feat: AI Challenge` | `feat(week4): tambah repository komentar dan bukti AI Challenge` | Menunjukkan konteks minggu dan komponen yang tampak pada diff. |
| `35d48e8` | `feat: Tugas, refleksi, dan referensi` | `docs(week4): tambah tugas, refleksi, dan referensi` | Commit hanya mengubah README P4; dokumentasi dipisahkan dari fitur aplikasi. |
| `27f81d5` | `refactor: wrong NIM` | `fix(identity): koreksi NIM` | Menyebut tujuan koreksi, tanpa menebak file yang diubah. |

## Checklist bukti

| Syarat | Status | Keterangan |
|---|---|---|
| Objek review melanjutkan P5-P7 | Selesai lokal | Source aplikasi P7 dipakai langsung. |
| Feature-first dan dependency rule diperiksa | Selesai lokal | Scan di `evidence/architecture.json`, serta pembacaan provider/domain. |
| Analyze bersih | Selesai lokal | `evidence/analyze.txt`. |
| Format bersih | Selesai lokal dengan penyesuaian cakupan | `lib test`; cache build lama membuat traversal `.` gagal. |
| Unit/widget test hijau | Selesai lokal | 35 tes; delapan di antaranya regresi P8. |
| Minimal dua temuan AI terbukti | Selesai lokal | R1/R2, red-test sebelum perbaikan. |
| Minimal satu saran AI ditolak dengan alasan | Selesai lokal | R3, lihat tabel keputusan. |
| README, gambar, cara menjalankan | Selesai lokal | Render widget dan screenshot HP dipisahkan; hasil perangkat dicatat. |
| Branch dari develop | Selesai lokal | Belum ada commit perubahan P8. |
| Satu issue + satu PR kecil | Belum | Draf siap; tidak ada push/publikasi. Source baseline P7 juga belum tercatat. |
| Review sejawat 15 menit | Belum | Tidak ada reviewer manusia dalam pengerjaan ini. |
| Minimal tiga komentar ditindaklanjuti sampai approve | Belum untuk review sejawat | Ada tindak lanjut AI R1/R2/R4/R5; itu tidak dihitung sebagai persetujuan sejawat. |
| Re-review dan merge via review | Belum | Memerlukan PR dan reviewer; tidak disimulasikan sebagai hasil nyata. |
| Aplikasi berjalan identik dengan akhir P7 | Sebagian diverifikasi pada perangkat | Alur utama source terkini lulus di HP, data lama bertahan; perbandingan menyeluruh dengan APK sebelum refactor belum diulang. |

## Urutan kolaborasi berikutnya

1. Catat baseline P7 secara terpisah, lalu pisahkan perubahan repository tiruan dan error hapus sesuai draf PR.
2. Terbitkan issue/PR hanya setelah instruksi tanpa push dicabut oleh pemilik repo. Target PR `develop`; pakai `Closes` dengan nomor issue nyata setelah tersedia.
3. Reviewer manusia menjalankan tes dan rencana manual, lalu memberi minimal dua temuan kebenaran, satu arsitektur, satu tes, dan satu keterbacaan sesuai codelab.
4. Tindak lanjuti `request changes`, minta re-review, lalu merge hanya setelah approve. Status tersebut belum terjadi.

CI lokal tidak sama dengan branch protection. Workflow dapat melaporkan kegagalan; agar merge benar-benar ditolak, required status check harus diaktifkan di GitHub setelah workflow tersedia.
