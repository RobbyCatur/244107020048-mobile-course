| Key | Value |
|------|-----------------------|
| Nama | Robby Catur Wicaksono |
| NIM | 244107020048 |
| Kelas | TI - 3H |
| Mata Kuliah | Pemrograman Mobile |

# Praktikum 1: Audit Git dan branching

## 1. Audit riwayat repository

Review menggunakan aplikasi `week7_clean_notes`. Pemeriksaan dilakukan dari root repository:

```bash
git log --oneline -15
git branch -a
git status --short
```

Branch aktif saat audit adalah `main`. Branch `develop` belum tersedia, sedangkan source P7 masih berupa file untracked. Beberapa pesan commit belum menjelaskan lingkup perubahan, seperti `feat: AI Challenge` dan `refactor: wrong NIM`.

Hasil perintah tersimpan pada [log riwayat](docs/evidence/git-log-before.txt), [daftar branch](docs/evidence/git-branches-before.txt), dan [status repository](docs/evidence/git-status-before.txt).

## 2. Membuat branch kerja

```bash
git branch develop
git switch -c feature/p8-mid-project-review develop
```

`develop` menjadi dasar branch `feature/p8-mid-project-review` untuk pengerjaan review dan perbaikan aplikasi catatan.

## 3. Simulasi perbaikan pesan commit

Tiga pesan ditulis ulang menggunakan format `tipe(scope): deskripsi`. Simulasi ini tidak mengubah riwayat commit.

| Pesan sebelumnya | Usulan perbaikan | Alasan |
|---|---|---|
| `feat: AI Challenge` | `feat(week4): tambah repository komentar dan bukti AI Challenge` | Menjelaskan minggu dan komponen yang ditambahkan. |
| `feat: Tugas, refleksi, dan referensi` | `docs(week4): tambah tugas, refleksi, dan referensi` | Perubahan berisi dokumentasi pada README P4. |
| `refactor: wrong NIM` | `fix(identity): koreksi NIM` | Menjelaskan tujuan koreksi identitas. |

