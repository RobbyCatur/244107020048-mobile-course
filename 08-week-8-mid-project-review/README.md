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

# Praktikum 2: Code review dan tindak lanjut

## 1. Menyiapkan issue dan Pull Request

Perbaikan dibagi menjadi dua unit agar setiap perubahan membahas satu masalah:

| Perubahan | Issue | Pull Request | Ukuran patch |
|---|---|---|---|
| Perbaikan state repository tiruan | [Draf issue 01](docs/drafts/issue-01.md) | [Draf PR 01](docs/drafts/pr-01.md) | 108 baris tambah/hapus |
| Penanganan kegagalan hapus pada UI | [Draf issue 02](docs/drafts/issue-02.md) | [Draf PR 02](docs/drafts/pr-02.md) | 60 baris tambah/hapus |

Kedua draf memuat masalah, solusi, dan cara pengujian. Patch masing-masing lolos `git apply --check`. Issue dan PR masih berupa draf lokal; review sejawat dan merge belum dilaksanakan.

## 2. Temuan review

| Bagian | Temuan | Tindak lanjut |
|---|---|---|
| Kebenaran | Callback hapus mengabaikan `Failure?` dari notifier. | Menunggu hasil operasi dan menampilkan pesan kegagalan. |
| Kebenaran | Repository tiruan menyembunyikan data awal setelah tambah dan tidak menghapus data. | Menggunakan satu list penyimpanan, ID bertambah, dan mutasi saat operasi berhasil. |
| Arsitektur | Provider presentation menjadi tempat wiring repository. | Mempertahankan wiring P7; domain tetap bergantung pada interface. |
| Pengujian | Belum ada regresi untuk retensi data fake dan hasil hapus pada UI. | Menambahkan enam unit test fake dan dua widget test. |
| Keterbacaan | Penanganan hapus membutuhkan beberapa langkah asinkron. | Memisahkan alurnya ke metode `_deleteNote`. |

## 3. Penanganan kegagalan hapus

Pada `lib/features/notes/presentation/widgets/notes_list.dart`, hasil `delete()` diperiksa sebelum menampilkan pesan kepada pengguna:

```dart
Future<void> _deleteNote(BuildContext context, WidgetRef ref, int id) async {
  final failure = await ref.read(notesProvider.notifier).delete(id);
  if (failure != null && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(failure.message)));
  }
}
```

`context.mounted` diperiksa setelah `await` agar akses ke UI dilakukan ketika widget masih terpasang.

## 4. Perbaikan repository tiruan

`FakeNoteRepository` menggunakan salinan data awal sebagai penyimpanan. Hasil baca dikembalikan sebagai salinan agar perubahan pada list hasil tidak mengubah state internal.

```dart
Future<({Failure? failure})> deleteNote(int id) async {
  if (deleteFailure != null) return (failure: deleteFailure);
  _stored.removeWhere((note) => note.id == id);
  return (failure: null);
}
```

Tes memeriksa retensi catatan awal, ID setelah penghapusan, salinan hasil baca, kegagalan hapus, serta perubahan jumlah catatan dirty setelah tambah, sinkronisasi, dan hapus.

