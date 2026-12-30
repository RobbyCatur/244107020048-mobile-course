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

# Praktikum 3: Verifikasi performa dan memori

Satu eksekusi microbenchmark mencatat filter awal 779.944 mikrodetik dan filter berindeks 443.941 mikrodetik untuk 180 query atas 20.000 catatan. Kedua pendekatan menghasilkan jumlah kecocokan yang sama. Nilai ini tidak dipakai sebagai klaim peningkatan FPS.

Analisis bersih dan 59 unit/widget test lulus pada pemeriksaan fitur. Bukti aktual tersimpan dalam [`docs/evidence/analyze-emulator-retry.txt`](docs/evidence/analyze-emulator-retry.txt) dan [`docs/evidence/tests-emulator-retry.txt`](docs/evidence/tests-emulator-retry.txt).

| Pengukuran emulator | P10 sebelum | P11 sesudah |
|---|---:|---:|
| Frame terekam | 306 | 297 |
| Rata-rata UI | 3,119 ms | 3,496 ms |
| Rata-rata raster | 12,877 ms | 12,601 ms |
| Frame UI atau raster > 16,67 ms | 50 (16,34%) | 46 (15,49%) |

<img src="screenshots/before-timeline.png" width="720">

<img src="screenshots/after-timeline.png" width="720">

Grafik merupakan visualisasi event `Flutter.Frame` dan rentang timeline VM asli, bukan screenshot DevTools. Data, metode, serta hasil heap snapshot tersedia pada [laporan performa](docs/performance-report.md). Lima kali navigasi pengaturan terverifikasi pada kedua versi. Jumlah `TextEditingController`, `ScrollController`, dan `FocusNode` tetap pada akhir skenario.

## Cara menjalankan

```bash
cd 11-week-11-performance-optimization
flutter pub get
flutter analyze
flutter test
dart run tool/search_benchmark.dart
flutter run --profile
```

Stack tetap Flutter, Dart, Riverpod 3, SQLite, SharedPreferences, Dio, HTTP, dan secure storage. Chat tidak memanggil layanan tanpa konfigurasi.

# Refleksi

Indeks judul memiliki dampak yang terukur pada microbenchmark ini karena mengurangi pekerjaan yang berulang. Biayanya adalah penyimpanan string normalisasi tambahan dan kebutuhan membangun ulang indeks ketika data berubah.

Kesetaraan hasil diperiksa melalui test. Pada satu putaran emulator, rata-rata UI meningkat meskipun rata-rata raster dan proporsi frame lambat turun sedikit. Hasil ini belum cukup untuk menyatakan kelancaran UI meningkat secara konsisten. Pengukuran perlu diulang pada perangkat fisik sebelum menarik kesimpulan tersebut.

Optimasi lain ditunda sampai ada bukti masalah. Daftar sudah lazy dan tidak memuat gambar, sehingga menambah cache gambar atau pagination akan menambah pekerjaan yang tidak berkaitan dengan temuan saat ini.

# Referensi

- [Codelab pertemuan](https://jti-polinema.github.io/flutter-codelab/11-minggu-11-performance-optimization/index.html)
- [Flutter: Pengujian aplikasi](https://docs.flutter.dev/testing/overview)
