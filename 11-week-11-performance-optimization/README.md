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

# Praktikum 2: Optimasi

| Teknik | Lokasi | Tujuan |
|------|-----------------------|---|
| Indeks judul dinormalisasi | `features/notes/domain/usecases/search_notes.dart` | Mengurangi normalisasi string berulang |
| Riverpod `select` | `notes_providers.dart` | Membatasi nilai yang diamati badge ke jumlah dirty |
| Ekstraksi widget dan key stabil | `widgets/note_tile.dart`, `notes_list.dart` | Memisahkan baris dan aksi, mempertahankan lazy list |

Contoh generik pada [codelab P11](https://jti-polinema.github.io/flutter-codelab/11-minggu-11-performance-optimization/index.html) memakai `Item`, Hive, dan provider yang tidak ada pada aplikasi ini. Cuplikan sumber disimpan utuh pada `docs/codelab/source-blocks.json`; penerapannya disesuaikan dengan entity `Note` dan SQLite yang sudah digunakan.

## 1. Indeks judul

```dart
import '../entities/note.dart';

/// Indeks hanya hidup selama snapshot daftar sumber tidak berubah.
class SearchNotes {
  SearchNotes(List<Note> notes)
    : _notes = List.unmodifiable(notes),
      _titles = notes.map((note) => note.title.toLowerCase()).toList();

  final List<Note> _notes;
  final List<String> _titles;

  List<Note> call(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return List.of(_notes);
    return [
      for (var i = 0; i < _notes.length; i++)
        if (_titles[i].contains(normalized)) _notes[i],
    ];
  }
}
```
