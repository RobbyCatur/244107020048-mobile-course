| Key | Value |
|------|-----------------------|
| Nama | Robby Catur Wicaksono |
| NIM | 244107020048 |
| Kelas | TI - 3H |
| Mata Kuliah | Pemrograman Mobile |

Praktikum ini menambahkan pencarian judul pada aplikasi catatan hasil P7. Folder `week9_search_notes/` merupakan kelanjutan kode `week7_clean_notes`, dengan fitur penyimpanan lokal, cache artikel, tema, dan sinkronisasi simulasi tetap tersedia. Perbaikan alur hapus dan repository tiruan dari P8 diterapkan pada kelanjutan proyek ini.

# Praktikum 1: Prompt dan konteks

Fitur dibatasi pada search judul dan empty state. Prompt menjelaskan peran, arsitektur, tugas, batas perubahan, serta bentuk keluaran. Konteks yang digunakan berupa entity `Note`, kontrak repository, provider daftar, dan versi dependency. Tidak ada API key atau data pribadi yang dikirim.

Prompt, draft pertama, dan keputusan implementasi tercatat pada [`docs/ai-log.md`](docs/ai-log.md).

# Praktikum 2: Implementasi dan verifikasi

## 1. Fungsi pencarian

```dart
import '../entities/note.dart';

List<Note> filterNotes(List<Note> notes, String query) {
  final normalized = query.trim().toLowerCase();
  return notes
      .where((note) => note.title.toLowerCase().contains(normalized))
      .toList();
}
```

## 2. Menghubungkan provider dan tampilan

Alur pencarian:

```text
NotesSearchField → searchQueryProvider
                           ↓
notesProvider → searchResultsProvider → filterNotes → NotesPage
```

`filterNotes` berada di domain dan hanya menerima daftar entity serta query. Fungsi mengabaikan kapitalisasi dan spasi tepi, mengembalikan list baru, serta mempertahankan urutan dan identitas catatan. Provider hasil mengamati daftar yang sudah dimuat; mengetik tidak menjalankan query SQLite baru.

UI membedakan `Belum ada catatan.` untuk database kosong dengan `Tidak ada catatan yang cocok.` untuk query yang tidak cocok. Tombol hapus pencarian membersihkan field dan menampilkan kembali seluruh daftar. State loading dan error tetap berasal dari provider daftar.

# Praktikum 3: Bug pada draft AI

Draft pertama memakai `query.toLowerCase()` tanpa `trim()`. Query `  belanja  ` menghasilkan nol catatan, padahal dua judul cocok. Test untuk query tiga spasi juga gagal. Perbaikannya berada pada normalisasi query, tanpa mengubah widget atau repository.

| Tahap | Hasil | Bukti |
|------|-----------------------|---|
| Draft sebelum perbaikan | 4 test filter lulus, 2 gagal | [`search-red.txt`](docs/evidence/search-red.txt) |
| Sesudah `trim()` | 6 test filter lulus | [`search-green.txt`](docs/evidence/search-green.txt) |
| Analisis akhir | Tidak ada issue | [`docs/evidence/analyze-emulator-retry.txt`](docs/evidence/analyze-emulator-retry.txt) |
| Seluruh unit/widget test | 45 test lulus | [`docs/evidence/tests-emulator-retry.txt`](docs/evidence/tests-emulator-retry.txt) |
| Formatter | Tidak ada perubahan tersisa pada pemeriksaan tercatat | [`docs/evidence/format-emulator-retry.txt`](docs/evidence/format-emulator-retry.txt) |

Dua contoh test dari [codelab P9](https://jti-polinema.github.io/flutter-codelab/09-minggu-9-ai-assisted-development-vibe-coding/index.html) disalin utuh ke `test/search_filter_test.dart`. Bukti pencocokan terdapat pada [`codelab-exactness.txt`](docs/evidence/codelab-exactness.txt).

# AI Challenge

Review memeriksa normalisasi query, penghitungan badge dirty, dan lokasi filter. Bug spasi diterima karena dibuktikan test merah. Usulan memindahkan setiap pencarian ke SQL ditolak untuk daftar kecil yang sudah dimuat. Badge dirty tetap dihitung dari daftar penuh, sehingga catatan yang disembunyikan search tetap terhitung.

Filter dipisahkan menjadi fungsi domain, query menjadi state provider, dan controller menjadi tanggung jawab `NotesSearchField`. Pemeriksaan import tidak menemukan akses framework di domain/core atau akses database langsung pada presentation. Lihat [`architecture.txt`](docs/evidence/architecture.txt).

## Pengujian pada emulator

Pengujian dijalankan pada emulator `10inch` (Pixel Tablet, Android 15, API 35). Dua catatan sintetis dipakai untuk memeriksa pencarian tanpa mengubah data pengguna.

| Skenario | Hasil |
|---|---|
| Query kosong | Kedua catatan tampil |
| Query `BELANJA` | Hanya judul Belanja tampil |
| Query `zzz-tak-ada` | Pesan `Tidak ada catatan yang cocok.` tampil |
| Tombol hapus pencarian | Seluruh daftar kembali |

<img src="screenshots/04-query-kosong-emulator.png" width="280"> <img src="screenshots/05-query-cocok-emulator.png" width="280"> <img src="screenshots/06-query-tidak-cocok-emulator.png" width="280">

Bukti build terdapat pada [log Android](docs/evidence/android-10inch.txt), sedangkan hasil interaksi tersimpan pada [hasil pencarian perangkat](docs/evidence/device-query-results.json). Lokasi socket Java diarahkan ke `D:/new` selama proses build melalui script `08-week-8-mid-project-review/tool/run-android.ps1`.

## Cara menjalankan

```bash
cd 09-week-9-ai-assisted-development/week9_search_notes
flutter pub get
flutter analyze
dart format --set-exit-if-changed .
flutter test
flutter run
```

Stack: Flutter, Dart, Riverpod 3, sqflite, shared_preferences, dan Dio. Tidak ada dependency baru untuk search. Data disimpan dalam SQLite; sinkronisasi catatan masih simulasi seperti pada P7.

# Refleksi

Bug yang ditemukan berupa normalisasi query yang tidak lengkap. Dua test sumber codelab tetap lulus pada draft tersebut, sehingga kasus tepi tambahan diperlukan untuk menangkap input dengan spasi.

Prompt dengan batas satu fitur membantu menjaga perubahan tetap kecil. Konteks provider daftar dan aturan dependensi membuat filter dapat diuji tanpa database atau widget. Refactor yang paling berguna adalah memisahkan filter dari tampilan, sehingga kegagalan dapat dibuktikan langsung melalui unit test.

Keputusan menolak query SQL bergantung pada ukuran dan cara pemuatan data saat ini. Ketika notes dipaginasi atau jumlahnya besar, pencarian perlu berpindah ke repository agar tidak hanya menyaring data yang kebetulan sudah dimuat.

# Referensi

- [Codelab pertemuan](https://jti-polinema.github.io/flutter-codelab/09-minggu-9-ai-assisted-development-vibe-coding/index.html)
- [Flutter: Pengujian aplikasi](https://docs.flutter.dev/testing/overview)
