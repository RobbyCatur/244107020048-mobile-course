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
