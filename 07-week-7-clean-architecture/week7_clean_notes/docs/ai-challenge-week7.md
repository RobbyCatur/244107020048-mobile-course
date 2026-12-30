# AI Challenge Week 7 — Clean Architecture

| Key | Value |
|---|---|
| Nama | Robby Catur Wicaksono |
| NIM | 244107020048 |
| Kelas | TI - 3H |
| Mata Kuliah | Pemrograman Mobile |
| Assistant | Qoder CLI |
| Project target | `week5_offline_notes` → `week7_clean_notes` |

## 1. Prompt yang dikirim

Prompt codelab diadaptasi ke project milik sendiri (Minggu 5, bukan `campus_notify`):

```text
Project Flutter saya: week5_offline_notes (catatan offline SQLite + artikel
cache-first Dio + preferensi SharedPreferences).
Kondisi kini: folder lib/{data,pages}, repository tercampur dengan implementasi,
model data dipakai langsung oleh widget, logika sync dan throttle berada di
lib/data/sync.dart yang juga mengimpor Dio, sqflite, dan Riverpod.

Tugas:
1. Usulkan struktur feature-first Clean Architecture
   (presentation/domain/data) untuk fitur notes + posts + settings.
2. Untuk tiap file lama, sebutkan tujuan barunya (pindah/pecah/hapus).
3. Tandai bagian yang over-engineering bila diterapkan ke CRUD sederhana,
   dan kapan use case benar-benar dibutuhkan vs repository langsung.
4. Tunjukkan wiring DI dengan Riverpod (tanpa package DI tambahan).
Jelaskan trade-off setiap keputusan.
```

## 2. Output awal AI (ringkas)

Usulan pertama AI, sebelum dievaluasi:

```text
lib/
├── core/
│   ├── errors/failures.dart
│   ├── providers/{database_provider.dart, dio_provider.dart, shared_preferences_provider.dart}
│   └── utils/date_formatter.dart
├── features/
│   ├── notes/{presentation,domain,data}/
│   ├── posts/{presentation,domain,data}/
│   └── settings/{presentation,domain,data}/
└── injection/injectable.dart          # package injectable + codegen
```

- Setiap fitur dibuatkan folder `domain/{entities,repositories,usecases}` dan
  **use case untuk setiap operasi**: `GetNotes`, `AddNote`, `DeleteNote`,
  `CountDirtyNotes`, `MarkAllSynced`, `GetCachedPosts`, `RefreshPosts`,
  `SyncNotes`, `GetDarkMode`, `SetDarkMode`, `GetLastOpened`, `MarkOpenedNow`.
- `NoteRepository` (interface) diletakkan di `domain/repositories/`, implementasi
  `NoteRepositoryImpl` di `data/repositories/`.
- `Note` entity di `domain/entities/note.dart`, `NoteModel` di
  `data/models/note_model.dart` dengan `toMap`/`fromMap`.
- `Failure` sealed class (`LocalFailure`, `NetworkFailure`, `ValidationFailure`)
  dan repository mengembalikan `Either<Failure, T>` dari package `fpdart`.
- DI memakai `injectable` + `build_runner` (`@injectableInit`).
- `database_provider.dart` dan `dio_provider.dart` di `lib/core/`.

## 3. Checklist verifikasi (hasil pemeriksaan, bukan asumsi)

| Butir checklist codelab | Hasil verifikasi | Tindakan |
|---|---|---|
| Interface di `domain`, implementasi di `data`? | ✅ Usulan AI benar untuk butir ini | Dipertahankan |
| `domain` bebas import Flutter/Dio/SQLite? | ❌ **Gagal.** AI menaruh `database_provider.dart` dan `dio_provider.dart` di `lib/core/`, dan `core/` ikut dipindai grep sterilitas domain. Selain itu `fpdart` boleh, tetapi provider-nya pasti melanggar | Provider infrastruktur dipindah ke `lib/app/database/` dan `lib/app/network/`; `lib/core/` dikosongkan dari dependensi paket |
| Use case untuk tiap CRUD satu baris? | ❌ **Over-engineering.** 12 use case untuk operasi yang isi tubuhnya `return _repository.x()` | Dipangkas jadi 5 use case yang benar-benar punya aturan bisnis; sisanya lewat repository langsung dari notifier |
| Entity bebas mapping? | ✅ `NoteModel` memegang `toMap`/`fromMap` | Dipertahankan, ditambah `toEntity()` agar notifier tidak pernah menerima tipe `data` |
| Wiring DI terpusat, widget tidak `new Repository()`? | ⚠️ AI memakai `injectable` + codegen | Ditolak; Riverpod `Provider` saja (codelab melarang package DI tambahan) |
| Kontrak sukses/gagal | ⚠️ `Either<Failure, T>` dari `fpdart` | Ditolak; Dart records bawaan (`({Note? note, Failure? failure})`) — nol dependensi, tetap terBaca, dan diajarkan di materi Minggu 7 |
| `main()` memanggil `SharedPreferences.getInstance()` | ❌ AI tidak menyentuh `markOpenedNow()` di `main()` | Dipindah ke `container.read(preferencesRepositoryProvider)` |

## 4. Tabel usulan vs keputusan final

| Isu | Usulan AI | Keputusan final | Alasan teknis |
|---|---|---|---|
| Jumlah use case | 12 (satu per operasi) | **5**: `GetNotes`, `AddNote`, `SyncNotes`, `RefreshPosts`, `GetCachedPosts` | Use case berharga bila ada aturan bisnis. `AddNote` memotong spasi dan menolak judul kosong; `SyncNotes` mengurutkan `countDirty → upload → markAllSynced`; `RefreshPosts` memegang throttle 30 detik dan membuka kuncinya saat gagal. `DeleteNote`/`SetDarkMode` hanya meneruskan panggilan → notifier memanggil repository langsung |
| Lokasi provider infrastruktur | `lib/core/providers/` | `lib/app/database/`, `lib/app/network/`, `lib/app/router.dart` | `core/` harus pure Dart supaya bisa digrep bersama `domain/`. Menaruh `openDatabase`/`Dio` di sana membuat grep sterilitas selalu merah |
| Tipe kegagalan | `fpdart` `Either<Failure, T>` | **Dart records** `({T value, Failure? failure})` | Records sudah bahasa inti; `Either` menambah dependensi + `fold()` yang justru membuat pembacaan state di notifier lebih panjang |
| DI | `injectable` + `build_runner` | **Riverpod `Provider`** di `presentation/providers/*_providers.dart` | Codelab mensyaratkan tanpa package DI tambahan; `ProviderContainer` membuat override di test semudah `notesProvider` di-fake |
| Entity `dirty` badge | Provider `countDirtyNotes` (SQL kedua) | Diturunkan dari list yang sudah dimuat: `unsyncedNoteCountProvider` | Satu query per build, bukan dua; tidak ada peluang badge dan daftar tidak sinkron |
| `Post`/`Note` dipakai widget | AI membiarkan model mengalir ke UI | Notifier hanya mengembalikan entity | Mencegah `toMap` bocor ke presentation |
| Halaman lintas fitur | `HomePage` di `features/notes/presentation/pages/` | `lib/shared/pages/home_page.dart` | Bila `HomePage` tinggal di folder notes, notes harus meng-import posts untuk tab kedua → dependensi antar-fitur |
| Format tanggal | `DateFormat` di widget | `lib/core/format.dart` → `formatDateTime(DateTime)` | Memenuhi grep #2 (logika format bukan di widget) dan fungsi murni itu bisa diuji tanpa Flutter |

## 5. Hasil tiga grep verifikasi (setelah Praktikum 3)

Dijalankan di `week7_clean_notes/` dengan perintah persis dari codelab:

```bash
# 1. Presentation steril dari data mentah
grep -rnE "Dio\(|openDatabase|getDatabasesPath|FlutterSecureStorage|SharedPreferences\.getInstance|jsonDecode" \
  lib/features/*/presentation
# → 0 hasil (exit 1)

# 2. Domain steril dari framework & package
grep -rnE "import 'package:flutter|import 'package:dio|import 'package:sqflite|import 'package:firebase" \
  lib/features/*/domain lib/core
# → 0 hasil (exit 1); pola `import 'package:flutter` juga menangkap flutter_riverpod

# 3. Static analysis + test
flutter analyze   # → No issues found!
flutter test      # → 27/27 lulus
```

Ditambah pemeriksaan sendiri untuk membuktikan `lib/core` ikut murni:

```bash
grep -rnE "import 'package:(sqflite|dio|shared_preferences)" lib/features/*/presentation lib/shared
# → 0 hasil (10 file presentation diperiksa)

grep -rnE "Dio\(|openDatabase|SharedPreferences\.getInstance" lib --include='*.dart' \
  | grep -vE "^lib/(app|features/[a-z]+/data)/"
# → 0 hasil (12 file domain+core diperiksa)
```

Pelanggaran kedua pada audit Praktikum 1 — **logika bisnis/format di `build()`** —
juga nol: `grep -rnE "DateTime\.parse|toIso8601String" lib/features/*/presentation lib/shared`
→ 0 hasil. `SettingsPage` tetap memanggil `formatDateTime(openedAt)`, dan itu
diterima karena `formatDateTime` adalah keputusan presentasi (cara menampilkan),
bukan aturan domain, serta diuji di `test/core/format_test.dart`.

## 6. Bagian usulan AI yang ditolak atau disederhanakan

1. **`injectable` + codegen** — ditolak. Menambah 1 dependency, 1 build step, dan
   file `.g.dart` hanya untuk mengganti 3 baris `Provider(...)`.
2. **Use case per operasi (12 file)** — dipangkas jadi 5. Untuk CRUD satu baris,
   use case hanya menambah satu lapis indirection yang harus dibaca orang lain
   tanpa menambah aturan apa pun.
3. **`lib/core/providers/`** — dipindah ke `lib/app/`. Ini pelanggaran paling
   mahal: ia membuat grep sterilitas domain gagal, sehingga "domain murni" tidak
   bisa dibuktikan lagi secara otomatis.
4. **`fpdart Either`** — diganti records. Same guarantee, nol dependensi.
5. **`DeleteNote`/`CountDirtyNotes`/`MarkAllSynced`/`GetDarkMode`/`SetDarkMode`/
   `GetLastOpened`/`MarkOpenedNow` use case** — dihapus; notifikasinya memanggil
   repository. Kontrak `Failure` tetap dijaga interface domain, jadi aturan
   dependensi tidak dilanggar.
