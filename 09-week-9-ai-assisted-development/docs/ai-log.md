# AI Log: P9: AI-Assisted Development

Sumber instruksi: [Codelab P9](https://jti-polinema.github.io/flutter-codelab/09-minggu-9-ai-assisted-development-vibe-coding/index.html), revisi halaman 18 Oktober 2026.

Asisten yang digunakan: Codex pada sesi pengerjaan repository ini. Log ini mencatat draft dan eksekusi nyata; bukan percakapan dengan layanan AI lain. Proyek dasar adalah hasil P7 dengan perbaikan P8 pada alur hapus dan repository tiruan.

## 1. Prompt inti dan konteks

```text
Peran: senior Flutter dev
Konteks: feature-first, Riverpod, SQLite+Dio
Tugas: tambah search judul notes + empty state
Batas: jangan ubah arsitektur, maks 80 baris
Output: kode + 3 test case + cara uji
```

Konteks tambahan dari repository yang dibaca:

- Sumber: `07-week-7-clean-architecture/week7_clean_notes`, dilanjutkan dalam snapshot `week9_search_notes`; bukan hasil `flutter create`.
- Alur lama: `NotesPage` membaca `notesProvider`; `NotesNotifier.build()` memanggil `GetNotes`; repository domain mengembalikan record `({List<Note> notes, Failure? failure})`.
- Entity `Note`: `id`, `title`, `body`, `updatedAt`, `dirty`. SQLite dan JSON tetap di data layer.
- `unsyncedNoteCountProvider` menghitung seluruh daftar, sehingga tidak boleh ikut berubah ketika pencarian menyembunyikan catatan dirty.
- Versi dependency aplikasi dipertahankan: `flutter_riverpod ^3.3.2`, `sqflite ^2.4.2+1`, `shared_preferences ^2.5.5`, `dio ^5.11.1`. Tidak ada paket search tambahan.
- Dua contoh test di codelab harus disalin persis. Screenshot berasal dari aplikasi yang dijalankan, bukan gambar rancangan.

## 2. Output awal AI

Draft fungsi pertama yang benar-benar ditulis dan diuji tersimpan di [`evidence/initial-filter-notes.dart.txt`](evidence/initial-filter-notes.dart.txt):

```dart
import '../entities/note.dart';

List<Note> filterNotes(List<Note> notes, String query) {
  final normalized = query.toLowerCase();
  return notes
      .where((note) => note.title.toLowerCase().contains(normalized))
      .toList();
}
```

Draft tersebut menangani perbedaan kapitalisasi, tetapi belum merapikan spasi pada tepi query. Usulan integrasinya: state query memakai `Notifier<String>`, hasil memakai provider turunan dari `notesProvider`, dan UI membedakan database kosong dengan hasil pencarian kosong. Tiga skenario awal: query kosong, query cocok dengan kapitalisasi berbeda, dan query yang tidak cocok. Pengujian kemudian diperluas ke spasi dan immutability.

## 3. Bukti bug, reproduksi, dan perbaikan

1. Data contoh memiliki judul `Belanja Mingguan` dan `BELANJA Buku`.
2. Jalankan `flutter test test/search_filter_test.dart --reporter expanded` terhadap draft pertama.
3. Input `  belanja  ` menghasilkan 0 kecocokan, padahal hasil yang diharapkan 2. Input tiga spasi juga menghasilkan daftar kosong, padahal seharusnya setara query kosong.
4. Bukti aktual: [`evidence/search-red.txt`](evidence/search-red.txt), 4 test lulus dan 2 gagal, exit code 1.
5. Perbaikan hanya pada normalisasi: `query.toLowerCase()` menjadi `query.trim().toLowerCase()` di use case domain.
6. Bukti setelah perbaikan: [`evidence/search-green.txt`](evidence/search-green.txt), 6 test lulus, exit code 0.

Ini bug logika pada draft AI, bukan halusinasi method/package. Tidak ada method fiktif yang perlu dibuat untuk memenuhi tugas. Filter mengembalikan list baru dan tetap memakai objek `Note` asli; `id`, urutan, dan flag dirty tidak diubah.

## 4. AI Prompt Challenge dan output review

```text
Review kode search Flutter ini sebagai senior dev.
Konteks: feature-first (presentation->domain<-data),
Riverpod, SQLite + Dio.
Fokus: kebenaran, arsitektur, test. Abaikan style.
Beri 3 temuan + level blocker/saran + alasan.
```

Review dilakukan terhadap draft filter dan integrasi search dalam sesi Codex yang sama. Konteks disesuaikan dengan proyek nyata: P7 memakai named routes Flutter, bukan GoRouter. Review ini bukan pengganti keputusan atau penjelasan mahasiswa saat demo.

| Temuan/usulan AI | Level | Bukti dan keputusan implementasi |
|---|---|---|
| Normalisasi query belum membuang spasi tepi; hasil pencarian yang seharusnya cocok menjadi kosong | Blocker | Terbukti pada dua test merah. Diterima dan diperbaiki dengan `trim()`; test yang sama menjadi hijau. |
| Perhitungan badge dirty harus tetap bersumber dari daftar penuh, bukan hasil search | Saran | Diterima sebagai batas regresi. Test `query tidak mengubah sumber dan badge dirty seluruh daftar` menyembunyikan satu catatan dirty tetapi badge tetap 1. Provider badge lama dipertahankan. |
| Pindahkan search ke query SQL agar penyaringan selalu berada di repository | Saran | Ditolak untuk lingkup ini. Seluruh catatan sudah dimuat, filter hanya memproyeksikan daftar dalam memori, dan tidak ada pagination notes. Memindahkan setiap ketikan ke SQLite menambah I/O dan kontrak baru tanpa kebutuhan. Gunakan pencarian repository ketika data besar atau dipaginasi. |

Temuan pertama dibuktikan benar dan diperbaiki. Penolakan usulan SQL bukan penolakan terhadap repository pattern: pembacaan catatan tetap `widget → provider → GetNotes → NoteRepository → SQLite`. Sesudah daftar tersedia, pencarian hanya memanggil fungsi domain yang murni.

## 5. Keputusan tiap file

| File relatif terhadap `week9_search_notes/` | Keputusan | Alasan |
|---|---|---|
| `lib/features/notes/domain/usecases/filter_notes.dart` | Terima + perbaiki | Tambahkan `trim()` berdasarkan test merah; tidak mengimpor framework. |
| `lib/features/notes/presentation/providers/search_providers.dart` | Terima | `Notifier` Riverpod 3 dan `whenData` mempertahankan loading/error dari sumber data. |
| `lib/features/notes/presentation/widgets/notes_search_field.dart` | Terima + pisahkan | Controller dikelola widget stateful, dibuang pada `dispose`; query tetap melalui provider. Tombol hapus membersihkan field dan hasil bersama-sama. |
| `lib/features/notes/presentation/pages/notes_page.dart` | Terima + refactor | Susunan search dan hasil dipisahkan; kondisi database kosong tidak disamakan dengan query tidak cocok. |
| `test/search_filter_test.dart` | Terima + perluas | Dua test codelab utuh, ditambah query kosong, spasi, judul saja, dan input immutable. |
| `test/search_widget_test.dart` | Terima | Uji UI dan regresi badge menggunakan repository palsu tanpa SQLite/jaringan. |
| `pubspec.yaml`, `pubspec.lock`, import package | Penyesuaian snapshot | Nama paket P9 dibedakan dari P7. `flutter pub get` memperbarui paket test transitif sesuai SDK terpasang; bukan upgrade dependency aplikasi. |
| File P7 lain | Pertahankan perilaku + format | Disalin dari proyek sebelumnya; formatter Dart SDK saat ini merapikan snapshot P9. P7 asli tetap utuh. |

## 6. Verifikasi dan refactor

- API baru dibatasi pada Dart `String.trim`, `toLowerCase`, `contains`, `Iterable.where`, dan Riverpod `NotifierProvider`/`AsyncValue.whenData` yang benar-benar berhasil dikompilasi dan diuji.
- Use case filter 9 baris; tidak ada fungsi search yang melebihi 40 baris. Batas 80 baris dipakai untuk lingkup usulan kecil, bukan seluruh aplikasi P7 yang dilanjutkan. Draft fungsi sudah di bawah 80 baris, sehingga tidak diklaim ada draft besar yang dipangkas.
- Tidak ada import Flutter, Riverpod, Dio, SQLite di domain/core. Bukti pemeriksaan ada di [`evidence/architecture.txt`](evidence/architecture.txt).
- Tidak ada akses SQLite/Dio/SharedPreferences langsung pada halaman search.
- Bukti final ada di `evidence/analyze.txt`, `evidence/format.txt`, `evidence/tests.txt`, dan `evidence/codelab-exactness.txt`.
- Dua test sumber dipertahankan byte-for-byte untuk isi bloknya. Penanda `// dart format off/on` hanya mengapit blok itu supaya formatter tidak mengubah indentasinya.

## 7. Penjelasan untuk demo

Setiap ketikan memperbarui `searchQueryProvider`. `searchResultsProvider` mengamati query dan `notesProvider`, lalu memanggil `filterNotes` hanya pada state data. `NotesPage` merender hasilnya; loading dan error tetap berasal dari sumber. Query kosong atau hanya spasi menampilkan semua catatan. Query tidak cocok menampilkan pesan khusus tanpa menghapus data lokal. Tombol hapus mengembalikan seluruh daftar.

Pencarian saat ini merupakan pencocokan substring tanpa membedakan kapitalisasi, khusus judul; tidak mencakup fuzzy search, pencarian isi, normalisasi diakritik, atau dataset yang dipaginasi.
