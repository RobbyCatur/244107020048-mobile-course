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

# Praktikum 3: Static analysis, formatter, dan pengujian

## 1. Menjalankan pemeriksaan proyek

Dari folder `07-week-7-clean-architecture/week7_clean_notes`:

```bash
flutter analyze --no-pub --fatal-infos
dart format --output=none --set-exit-if-changed lib test
flutter test --no-pub --coverage
```

| Pemeriksaan | Hasil |
|---|---|
| Static analysis | `No issues found!` |
| Formatter | 46 file diperiksa, 0 perubahan |
| Unit dan widget test | 35 test lulus |
| Pemeriksaan batas layer | Lima kelompok pola menghasilkan 0 kecocokan |

Output lengkap tersimpan pada [hasil verifikasi](docs/evidence/verification-after-device.txt).

## 2. Menyiapkan CI

Workflow `.github/workflows/ci.yml` memeriksa aplikasi P7 pada event Pull Request. Langkah verifikasinya:

```yaml
- run: flutter pub get
- run: dart format --output=none --set-exit-if-changed lib test
- run: flutter analyze --fatal-infos
- run: flutter test
```

`working-directory` diarahkan ke `07-week-7-clean-architecture/week7_clean_notes`. Workflow sudah disiapkan secara lokal.

## 3. Hasil pengujian pada HP

APK debug berhasil dibangun dan dipasang pada 2409BRN2CY dengan Android 15. Pengujian memakai source aplikasi P7 yang telah memuat perbaikan P8.

| Skenario | Hasil |
|---|---|
| Membuka aplikasi setelah pembaruan | Dua catatan lama tetap terbaca. |
| Menyimpan judul kosong | Muncul pesan `Judul tidak boleh kosong`. |
| Menambah catatan uji | Catatan baru tampil bersama data sebelumnya. |
| Menghentikan lalu membuka ulang aplikasi | Catatan uji tetap tersimpan. |
| Menjalankan sinkronisasi simulasi | Status catatan uji menjadi tersinkron. |
| Mengaktifkan tema gelap dan membuka ulang aplikasi | Tema tetap tersimpan. |
| Mengaktifkan `forceOffline` | Artikel tetap tampil pada mode offline simulasi. |
| Menghapus catatan uji | Catatan uji hilang; dua catatan awal tetap ada. |

<img src="../07-week-7-clean-architecture/screenshots/pengujian-ulang-p7-p8/02-validasi-judul-kosong.png" width="280"> <img src="../07-week-7-clean-architecture/screenshots/pengujian-ulang-p7-p8/04-catatan-tetap-ada-setelah-restart.png" width="280">

<img src="../07-week-7-clean-architecture/screenshots/pengujian-ulang-p7-p8/06-pengaturan-mode-gelap.png" width="280"> <img src="../07-week-7-clean-architecture/screenshots/pengujian-ulang-p7-p8/09-hapus-catatan-uji-berhasil.png" width="280">

## 4. Hasil widget test untuk penghapusan

Widget test memakai repository tiruan untuk memeriksa pesan kegagalan dan empty state setelah catatan terakhir dihapus.

<img src="screenshots/02-gagal-hapus-widget.png" width="280"> <img src="screenshots/03-hapus-berhasil-widget.png" width="280">

# AI Challenge

## AI Prompt Challenge

```text
Review PR Flutter ini sebagai senior Flutter dev.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, GoRouter, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 5 temuan teratas + level (blocker/saran)
+ alasan + usulan potongan kode perbaikan.
```

Review diterapkan pada source lokal aplikasi P7 yang menggunakan Navigator named routes.

## Verifikasi usulan AI

| Usulan | Keputusan | Hasil verifikasi |
|---|---|---|
| Tampilkan kegagalan hapus | Diterapkan | Widget test gagal menemukan pesan error sebelum perbaikan, lalu lulus setelahnya. |
| Perbaiki state repository tiruan | Diterapkan | Tes membuktikan data awal hilang setelah penambahan dan operasi hapus tidak mengubah daftar. |
| Pindahkan wiring repository ke `app/` | Tidak diterapkan | Domain tetap memakai interface dan tidak mengimpor implementasi data; wiring yang ada dipertahankan. |
| Tambahkan regresi | Diterapkan | Delapan tes baru mencakup fake repository dan alur hapus pada UI. |
| Pisahkan callback hapus | Diterapkan | Metode `_deleteNote` menangani operasi asinkron dan pesan kegagalan. |

Enam tes pertama dijalankan sebelum perbaikan: lima gagal dan satu lulus. Setelah perbaikan dan penambahan dua tes ID/status sinkron, seluruh suite menghasilkan 35 tes lulus.

Prompt dan output review tersimpan pada [review awal AI](docs/ai-review-awal.md). Bukti penerimaan dan penolakan usulan terdapat pada [verifikasi keputusan](docs/ai-review-vs-keputusan.md).

# Refactoring Challenge

Perbaikan dipisahkan menjadi dua patch: kontrak repository tiruan dan penanganan kegagalan hapus. Masing-masing berada di bawah 300 baris perubahan. Formatter, analyzer, serta test dimasukkan ke workflow agar pemeriksaan yang berulang dapat dijalankan otomatis.

# Refleksi

## 1. Apa beda LGTM buta dengan approve yang bertanggung jawab?

Approve perlu didasarkan pada pembacaan perubahan dan hasil pengujian. Pemanggilan notifier dari tombol hapus terlihat benar, tetapi pemeriksaan alur gagal menunjukkan bahwa pesan error tidak sampai kepada pengguna. Persetujuan tanpa memeriksa alur tersebut dapat meloloskan masalah yang baru terlihat saat database gagal.

## 2. Kapan komentar harus berstatus request changes dan kapan cukup saran?

Masalah yang memengaruhi data, menutupi kegagalan, atau membuat hasil tes menyesatkan perlu diperbaiki sebelum merge. Pemilihan nama atau pemindahan wiring yang masih memenuhi dependency rule dapat disampaikan sebagai saran dengan alasan yang jelas.

## 3. Saran AI apa yang ditolak dan mengapa?

Pemindahan wiring repository dari presentation ke `app/` tidak diterapkan. Provider menjadi titik penyusunan dependensi P7, sedangkan domain tetap memakai interface. Perbaikan difokuskan pada alur hapus dan perilaku repository tiruan yang sudah dibuktikan melalui tes.

## 4. Apa dampak perbaikan setelah review?

Review AI menghasilkan penanganan error hapus yang dapat dilihat pengguna serta fake repository yang mengikuti perubahan data. Lima kegagalan regresi sebelum perbaikan menjadi lulus. Review sejawat belum dilaksanakan.

# Referensi

- [Codelab P8: Mid Project Review & Code Review](https://jti-polinema.github.io/flutter-codelab/08-minggu-8-mid-project-review-code-review/index.html)
- [Laporan P7: Clean Architecture](../07-week-7-clean-architecture/week7_clean_notes/README.md)
