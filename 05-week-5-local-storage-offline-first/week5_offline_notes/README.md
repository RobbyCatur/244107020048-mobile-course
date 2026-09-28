| Key | Value |
|------|-----------------------|
| Nama | Robby Catur Wicaksono |
| NIM | 244107020048 |
| Kelas | TI - 3H |
| Mata Kuliah | Pemrograman Mobile |

# Praktikum 1: SharedPreferences

## 1. Repository preferensi

`lib/data/prefs.dart`. Seluruh akses key-value terpusat di sini, bukan tersebar di widget:

```dart
import 'package:shared_preferences/shared_preferences.dart';

class PrefsRepository {
  static const _darkModeKey = 'dark_mode';
  static const _lastOpenedKey = 'last_opened_at';

  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }

  Future<void> markOpenedNow() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastOpenedKey, DateTime.now().toIso8601String());
  }

  Future<String?> getLastOpened() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastOpenedKey);
  }
}
```

## 2. Provider dan halaman pengaturan

`lib/pages/settings_page.dart`. `AsyncNotifier` membaca preferensi lewat repository, dan UI hanya menyentuh provider (`SharedPreferences.getInstance()` tidak pernah dipanggil di dalam `build()`):

```dart
final prefsRepositoryProvider = Provider((ref) => PrefsRepository());
final darkModeProvider =
    AsyncNotifierProvider<DarkModeNotifier, bool>(DarkModeNotifier.new);

class DarkModeNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() =>
      ref.watch(prefsRepositoryProvider).getDarkMode();

  Future<void> toggle() async {
    final next = !(state.value ?? false);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(prefsRepositoryProvider).setDarkMode(next);
      return next;
    });
  }
}
```

## Hasil di emulator 5 inch

Halaman pengaturan (mode terang), switch mode gelap, dan waktu terakhir dibuka yang dibaca dari SharedPreferences:

<img src="../screenshots/praktikum1/settings_light.png" width="280"> <img src="../screenshots/praktikum1/settings_lastopened.png" width="280">

Setelah toggle dinyalakan, tema berubah seketika di seluruh aplikasi (provider men-notify ulang `MaterialApp.themeMode` di `main.dart`):

<img src="../screenshots/praktikum1/settings_dark.png" width="280"> <img src="../screenshots/praktikum1/notes_dark.png" width="280">

# Praktikum 2: SQLite dan repository catatan

## 1. Model catatan

`lib/data/local/note.dart`. Field `dirty` menandai catatan yang belum tersinkron; `fromMap` defensif terhadap field hilang:

```dart
class Note {
  const Note({
    this.id,
    required this.title,
    this.body = '',
    required this.updatedAt,
    this.dirty = false,
  });

  final int? id;
  final String title;
  final String body;
  final DateTime updatedAt;
  final bool dirty;

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'updated_at': updatedAt.toIso8601String(),
        'dirty': dirty ? 1 : 0,
      };

  factory Note.fromMap(Map<String, Object?> map) {
    return Note(
      id: (map['id'] as num?)?.toInt(),
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      dirty: ((map['dirty'] as num?)?.toInt() ?? 0) == 1,
    );
  }
}
```

## 2. Pembuka database

`lib/data/local/db.dart`. Satu fungsi pembuka dipakai seluruh repository; berisi tabel `notes` dan `cached_posts` (dipakai lagi di Praktikum 3):

```dart
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

Future<Database> openNotesDb() async {
  final dir = await getDatabasesPath();
  return openDatabase(
    p.join(dir, 'offline_notes.db'),
    version: 1,
    onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE notes(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          body TEXT NOT NULL DEFAULT '',
          updated_at TEXT NOT NULL,
          dirty INTEGER NOT NULL DEFAULT 0
        )
      ''');
      await db.execute('''
        CREATE TABLE cached_posts(
          id INTEGER PRIMARY KEY,
          payload TEXT NOT NULL,
          cached_at TEXT NOT NULL
        )
      ''');
    },
  );
}
```

## 3. Repository sebagai satu-satunya pintu data

`lib/data/repositories/note_repository.dart`. Constructor menerima `openDb` agar test bisa menyuntikkan database palsu tanpa SQLite sungguhan:

```dart
class NoteRepository {
  NoteRepository({Future<Database> Function()? openDb})
      : _openDb = openDb ?? openNotesDb;

  final Future<Database> Function() _openDb;

  Future<List<Note>> fetchNotes() async {
    final db = await _openDb();
    final rows = await db.query('notes', orderBy: 'updated_at DESC');
    return rows.map(Note.fromMap).toList();
  }

  Future<Note> addNote({required String title, String body = ''}) async {
    final db = await _openDb();
    final note = Note(
      title: title,
      body: body,
      updatedAt: DateTime.now(),
      dirty: true,
    );
    final id = await db.insert('notes', note.toMap());
    return Note(
      id: id,
      title: note.title,
      body: note.body,
      updatedAt: note.updatedAt,
      dirty: true,
    );
  }

  Future<void> deleteNote(int id) async {
    final db = await _openDb();
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countDirty() async {
    final db = await _openDb();
    final rows = await db.rawQuery(
        'SELECT COUNT(*) AS c FROM notes WHERE dirty = 1');
    return ((rows.first['c'] as num?)?.toInt() ?? 0);
  }

  Future<void> markAllSynced() async {
    final db = await _openDb();
    await db.update('notes', {'dirty': 0}, where: 'dirty = 1');
  }
}
```

Provider yang menyambungkannya ke UI:

```dart
final noteRepositoryProvider = Provider((ref) => NoteRepository());
final notesProvider = FutureProvider<List<Note>>(
    (ref) => ref.watch(noteRepositoryProvider).fetchNotes());
final dirtyCountProvider = FutureProvider<int>(
    (ref) => ref.watch(noteRepositoryProvider).countDirty());
```

## 4. Halaman catatan offline

`lib/pages/notes_page.dart` menampilkan state loading/error/empty/success, badge jumlah catatan `dirty` di AppBar, dialog tambah catatan, hapus per baris, dan tombol sync.

Empty state sebelum ada catatan:

<img src="../screenshots/praktikum2/empty_state.png" width="280">

Dialog tambah catatan (title + body):

<img src="../screenshots/praktikum2/add_note_dialog.png" width="280"> <img src="../screenshots/praktikum2/add_note_filled.png" width="280">

Dua catatan tersimpan, badge "2 belum tersinkron" akurat, daftar terurut `updated_at` terbaru:

<img src="../screenshots/praktikum2/notes_list_dirty.png" width="280">

Setelah `syncNotes` (simulasi server 1 detik → `markAllSynced`), badge hilang, semua baris "tersinkron", snackbar mengonfirmasi:

<img src="../screenshots/praktikum2/notes_list_synced.png" width="280">

# Praktikum 3: Cache-first dan antrean sync

## 1. Cache-first read untuk data API

`lib/data/sync.dart`. Endpoint Minggu 4 (`GET /posts` JSONPlaceholder) di-cache ke tabel `cached_posts`; cache dikembalikan seketika, jaringan disegarkan di background:

```dart
Future<List<Post>> loadPostsCacheFirst(Ref ref) async {
  final cached = await readCachedPosts(); // dari tabel cached_posts
  // 1. Segera kembalikan cache agar UI tidak blank saat offline.
  // 2. Di background: fetch Dio -> simpan ke cached_posts -> invalidate provider.
  refreshPostsInBackground(ref);
  return cached;
}
```

`refreshPostsInBackground` melewatkan fetch ketika `forceOffline` aktif, memakai throttle 30 detik agar invalidate pasca-fetch tidak memicu loop request, dan menelan error jaringan secara diam-diam (cache tetap tampil).

Kunjungan pertama (cache kosong, pesan empty state + pull-to-refresh):

<img src="../screenshots/praktikum3/cache_empty.png" width="280">

Setelah fetch background mengisi `cached_posts`, 20 artikel tampil dari SQLite, bukan dari memori request:

<img src="../screenshots/praktikum3/articles_cached.png" width="280">

## 2. Sinkronisasi catatan kotor (dirty)

```dart
Future<int> syncNotes(NoteRepository repo) async {
  final dirtyCount = await repo.countDirty();
  if (dirtyCount == 0) return 0;
  // Simulasi upload: pada project nyata, kirim tiap catatan dirty
  // ke REST API di sini, lalu tandai bersih bila server menjawab 2xx.
  await Future.delayed(const Duration(seconds: 1));
  await repo.markAllSynced();
  return dirtyCount;
}
```

## 3. Simulasi offline yang deterministik

Selain toggle `forceOffline` di provider, mode pesawat sungguhan diuji di emulator 5 inch.

Mode pesawat aktif. Aplikasi tetap bisa menulis; catatan baru "Catatan offline" tersimpan dengan badge "1 belum tersinkron":

<img src="../screenshots/praktikum3/offline_dirty_badge.png" width="280">

Aplikasi ditutup total dan dibuka kembali selagi offline. Seluruh catatan tetap tampil dan badge tetap akurat (bukti persistensi SQLite):

<img src="../screenshots/praktikum3/offline_after_restart.png" width="280">

Koneksi dinyalakan, `syncNotes` dijalankan dari tombol cloud: badge kembali ke 0, "Catatan offline" kini "tersinkron":

<img src="../screenshots/praktikum3/online_after_sync.png" width="280">

# AI Challenge: Perbandingan Storage Lokal

Prompt codelab dikirim ke AI coding assistant (Qoder CLI) untuk membandingkan SharedPreferences, Hive, sqflite, dan Drift atas enam kriteria: kompleksitas query, relasi, reaktivitas (stream), type-safety, boilerplate, dan kemudahan testing. Output awal AI, tabel perbandingan lengkap, dan seluruh hasil verifikasi didokumentasikan di `docs/ai-challenge-week5.md`; bukti instalasinya di `docs/evidence/`.

## Hasil checklist verifikasi

Rekomendasi AI tidak diterima begitu saja; setiap klaim dicek, termasuk menginstal paketnya sungguhan di scratch project:

| Butir checklist | Temuan |
|---|---|
| AI menaruh daftar catatan di SharedPreferences? | Tidak. Koleksi di SQLite, hanya preferensi di SharedPreferences |
| Skema mendukung antrean sync? | Ya, kolom `dirty` + `updated_at`; last-write-wins dievaluasi dari `updated_at` |
| Klaim stream terbukti? | Drift: `select(notes).watch()` lolos `flutter analyze` (bukti di `docs/evidence/`). sqflite tidak punya stream bawaan, diganti `ref.invalidate(notesProvider)` |
| Estimasi boilerplate AI? | Perlu dikoreksi. Drift nyata berat: resolve gagal pada versi terbaru (konflik `meta 1.17.0` milik Flutter), harus pin `^2.34.0`, 64 paket, 22 baris kode tulis tangan menjadi 550 baris `.g.dart` (±47 detik). Hive justru lebih buruk dari perkiraan AI: `hive_generator` gagal resolve dengan build_runner terbaru dan build script-nya tidak jalan di Dart 3.11 |

## Keputusan final

| Kebutuhan | Pilihan | Alasan |
|---|---|---|
| Preferensi (tema, terakhir dibuka) | SharedPreferences | Nilai primitif kecil tanpa query; `setMockInitialValues` memudahkan testing |
| Koleksi catatan | sqflite | Butuh urutan `updated_at DESC`, filter `dirty`, tanpa codegen; `openDb` injektabel untuk repository palsu |
| Cache artikel API | sqflite (tabel `cached_posts`) | Satu database untuk semua data terstruktur |
| Drift | Ditunda | Reaktivitasnya nyata, tetapi 64 paket + codegen + pin versi belum terbayar untuk aplikasi sekecil ini |
| Hive | Ditolak | Tidak ada keunggulan dibanding SQLite untuk catatan; toolchain codegen-nya terbukti gagal di Dart 3.11 |

# Tugas

Checklist mini project dan bukti pemenuhannya:

| Ketentuan tugas | Status | Bukti |
|---|---|---|
| Preferensi: toggle tema gelap/terang + waktu terakhir dibuka via SharedPreferences | ✅ | `lib/data/prefs.dart` + `lib/pages/settings_page.dart`; screenshot `screenshots/praktikum1/` |
| CRUD catatan persisten via SQLite melalui repository lokal + Riverpod, daftar terurut `updated_at` terbaru | ✅ | `lib/data/local/db.dart`, `lib/data/repositories/note_repository.dart`; catatan bertahan setelah aplikasi ditutup total (`persist_after_restart.png`) |
| Offline-first: cache-first bacaan, dirty flag + `syncNotes`, aturan konflik eksplisit | ✅ | `lib/data/sync.dart`; aturan konflik: **last-write-wins berdasarkan `updated_at`** (baris dengan `updated_at` lebih baru menang saat sync dua arah; simulasi minggu ini belum mengirim tulis ke server, aturannya disiapkan dan didokumentasikan di `docs/ai-challenge-week5.md` §3.2) |
| Buktikan mode pesawat: screenshot daftar offline + badge dirty sebelum/sesudah sync | ✅ | `offline_dirty_badge.png`, `offline_after_restart.png`, `online_after_sync.png` |
| Minimal 2 test lulus (1 unit test model + 1 test provider dengan repository palsu) | ✅ | `test/note_test.dart` (6 test, termasuk `FakeNoteRepository`) + `test/prefs_test.dart` (2 test) → 8/8 lulus |
| AI Challenge terdokumentasi di `docs/` | ✅ | `docs/ai-challenge-week5.md` (prompt, output awal AI, checklist verifikasi dengan angka terukur, keputusan final) + `docs/evidence/` (pubspec, tabel Drift 22 baris, `.g.dart` 550 baris) |
| UI tidak memanggil SQLite/SharedPreferences langsung | ✅ | Semua akses lewat `PrefsRepository` / `NoteRepository` + provider; test men override `noteRepositoryProvider` dengan fake, UI tetap jalan |

Verifikasi: `flutter analyze` → `No issues found!` (`docs/**` dikecualikan karena file bukti `.dart` mengimpor `drift` yang bukan dependensi project ini); `flutter test` → 8/8 lulus.