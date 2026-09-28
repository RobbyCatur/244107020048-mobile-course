# AI Challenge Week 5: Perbandingan Storage Lokal

Tanggal verifikasi: 2026-09-28 · Toolchain: Flutter (Dart SDK 3.11.4) · Project: `week5_offline_notes`

Dokumen ini menyimpan prompt yang dipakai, output awal AI, hasil verifikasi checklist (termasuk instalasi sungguhan di scratch project), dan keputusan final beserta alasannya.

## 1. Prompt yang digunakan

Prompt persis dari codelab, dikirim ke AI coding assistant (Qoder CLI):

```text
Aplikasi Flutter Offline Notes: CRUD catatan + preferensi tema.
Bandingkan SharedPreferences, Hive, sqflite (SQLite), dan Drift
untuk dua kebutuhan ini. Requirements:
- Kriteria: kompleksitas query, kebutuhan relasi, reaktivitas (stream),
  type-safety, ukuran boilerplate, dan kemudahan testing.
- Beri rekomendasi final: mana untuk preferensi, mana untuk catatan,
  beserta alasannya dalam 1 tabel.
- Tunjukkan skema tabel/kotak untuk 1000+ catatan.
Jelaskan trade-off setiap pilihan.
```

## 2. Output awal AI (ringkasan)

Tabel perbandingan yang diajukan AI:

| Kriteria | SharedPreferences | Hive | sqflite (SQLite) | Drift |
|---|---|---|---|---|
| Kompleksitas query | Tidak ada (key-value saja) | Lookup by key; filter manual di Dart | SQL penuh: WHERE, ORDER BY, JOIN, indeks | Query builder type-safe di atas SQL |
| Kebutuhan relasi | Tidak ada | Tidak ada (objek per key) | Foreign key, JOIN antar tabel | Sama dengan SQLite, dengan API relasi |
| Reaktivitas (stream) | Tidak ada | `box.watch()` per key | Tidak bawaan; perlu invalidasi manual | `select(...).watch()` stream per query |
| Type-safety | Manual (cast string/bool) | TypeAdapter per kelas | Map `String -> Object?`, cast manual | Data class generated dari skema |
| Boilerplate | Sedikit (getInstance + get/set) | Adapter manual atau codegen `hive_generator` | SQL tulis tangan, tanpa dependensi tambahan | `drift_dev` + `build_runner` + file `.g.dart` |
| Kemudahan testing | `setMockInitialValues` | Box in-memory (`Hive.init` folder temp) | Injeksi `openDb` (sqflite_common_ffi) | Injeksi executor `NativeDatabase.memory()` |

Rekomendasi awal AI: SharedPreferences untuk preferensi tema/waktu terakhir dibuka, sqflite untuk koleksi catatan; skema untuk 1000+ catatan:

```sql
CREATE TABLE notes(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  body TEXT NOT NULL DEFAULT '',
  updated_at TEXT NOT NULL,
  dirty INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX idx_notes_updated_at ON notes(updated_at);
CREATE INDEX idx_notes_dirty ON notes(dirty) WHERE dirty = 1;
```

Alasan AI: daftar catatan butuh urutan `updated_at DESC` dan filter `dirty = 1` dalam jumlah ribuan baris, dan itu pekerjaan indeks B-tree SQLite; SharedPreferences tidak punya indeks maupun query.

## 3. Hasil checklist verifikasi

Setiap butir checklist codelab diverifikasi, bukan dipercaya begitu saja.

### 3.1 Apakah AI menempatkan daftar catatan di SharedPreferences?

Tidak. Output AI memisahkan preferensi (SharedPreferences) dari koleksi (SQLite). Butiran penolakan di codelab tetap dijawab: menyimpan 1000 catatan sebagai satu string JSON berarti setiap tulis mendekode-ulang seluruh koleksi, tanpa indeks, dan satu file korup menghapus semuanya.

### 3.2 Apakah skema mendukung antrean sync (dirty flag / updated_at)?

Ya. Kolom `dirty INTEGER NOT NULL DEFAULT 0` + `updated_at TEXT` ada di skema, dan aturan konflik last-write-wins bisa dievaluasi dari `updated_at`. Catatan verifikasi: indeks parsial `WHERE dirty = 1` saya cek dukungannya di SQLite (partial index tersedia sejak SQLite 3.8.0), dan sqflite di Android membundel SQLite yang jauh lebih baru, jadi aman. Implementasi repo (`lib/data/local/db.dart`) sengaja tidak menambahkan indeks: datanya masih kecil dan `query(orderBy:)` sudah teruji cepat di emulator. Indeks `idx_notes_updated_at` menjadi langkah pertama yang saya ambil kalau koleksi tumbuh sampai ribuan catatan.

### 3.3 Apakah klaim "real-time" didukung stream sungguhan?

Klaim untuk Drift diverifikasi dengan kompilasi: di scratch project, `Stream<List<Note>> watchAllNotes() => select(notes).watch();` lolos `flutter analyze` tanpa issue (lihat `evidence/storage_probe_notes_db.dart`). Klaim Hive (`box.watch()`) berasal dari API paket, belum saya jalankan. Untuk sqflite, AI benar bahwa tidak ada stream bawaan: aplikasi ini menggantinya dengan `ref.invalidate(notesProvider)` setelah mutasi, yang memang dipakai di `notes_page.dart`.

### 3.4 Apakah estimasi boilerplate AI masuk akal setelah dicoba?

Di sinilah output AI perlu dikoreksi. Saya instalasi sungguhan di scratch project (`storage_probe`, hasil di `evidence/`):

| Uji | Hasil terukur |
|---|---|
| `pub add hive hive_flutter` | Lancar: hive 2.2.3, hive_flutter 1.1.0 |
| `pub add drift` (2.35.0) lalu `drift_dev` | Gagal resolve: `drift_dev >=2.34.6` butuh `analyzer` yang minta `meta ^1.18`, sedangkan Flutter SDK mengunci `meta 1.17.0`. Harus pin `drift/drift_dev ^2.34.0` |
| `pub add drift:^2.34.0 dev:drift_dev:^2.34.0 dev:build_runner` | Resolve 64 paket; build pertama ±47 detik; 22 baris kode tulis tangan (`evidence/storage_probe_notes_db.dart`) menghasilkan 550 baris `notes_db.g.dart`; `flutter analyze` bersih |
| `pub add hive_generator` (dengan build_runner terbaru) | Gagal resolve: `hive_generator` minta `build ^2.0.0`, `build_runner >=2.15.1` minta `build ^4.x` |
| Pin `build_runner:^2.4.0` + `hive_generator`, lalu `dart run build_runner build` | Resolve, tapi precompile build script gagal di Dart 3.11 (`frontend_server.dart.snapshot` tidak ada). Codegen Hive praktis tidak usable di toolchain ini; adapter harus ditulis manual |

Koreksi terhadap AI: estimasi "boilerplate Drift besar" benar adanya (64 paket, 550 baris generated, codegen wajib, plus friksi pin versi), tetapi AI tidak menyebut bahwa `hive_generator` bisa jadi pilihan yang lebih buruk dari perkiraan: paketnya tidak terurus dan gagal jalan di Dart 3.11. Untuk Hive, tulis `TypeAdapter` manual atau pakai Hive 3 (belum stabil).

### 3.5 Keputusan final

| Kebutuhan | Pilihan | Alasan |
|---|---|---|
| Preferensi (tema, terakhir dibuka) | SharedPreferences | Nilai primitif kecil, tanpa query; `setMockInitialValues` membuatnya mudah diuji (dipakai di `test/prefs_test.dart`) |
| Koleksi catatan | sqflite | Butuh urutan, filter dirty, dan indeks; tanpa codegen; `openDb` injektabel untuk repository palsu |
| Cache artikel API | sqflite (tabel `cached_posts`) | Satu database untuk semua data terstruktur; tidak perlu paket kedua |
| Drift | Ditunda | Reaktivitasnya nyata (terverifikasi), tetapi 64 paket + codegen + pin versi belum terbayar untuk aplikasi sekecil ini |
| Hive | Ditolak | Tidak ada keuntungan dibanding SQLite untuk catatan; toolchain codegen-nya sendiri terbukti gagal di Dart 3.11 |

Keputusan ini sama dengan rekomendasi awal AI, tetapi lewat verifikasi: angka boilerplate berasal dari instalasi nyata, klaim stream Drift lolos kompilasi, dan klaim Hive dikoreksi oleh kegagalan build yang terdokumentasi di atas.

## 4. File bukti

| File | Isi |
|---|---|
| `evidence/storage_probe_pubspec.yaml` | Dependensi scratch project saat uji Drift |
| `evidence/storage_probe_notes_db.dart` | Definisi tabel Drift + method `watch()` yang lolos analyze |
| `evidence/storage_probe_notes_db.g.dart` | 550 baris kode hasil codegen (bukti boilerplate) |

Catatan: `docs/**` dikecualikan dari `flutter analyze` lewat `analysis_options.yaml`, karena file `.dart` bukti ini mengimpor paket `drift` yang memang bukan dependensi project ini.

Replikasi: `flutter create storage_probe && cd storage_probe`, lalu jalankan tabel uji di bagian 3.4 satu per satu.
