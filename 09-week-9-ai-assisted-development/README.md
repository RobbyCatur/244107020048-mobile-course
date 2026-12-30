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
