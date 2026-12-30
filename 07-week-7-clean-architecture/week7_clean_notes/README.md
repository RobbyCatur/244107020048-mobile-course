| Key | Value |
|------|-----------------------|
| Nama | Robby Catur Wicaksono |
| NIM | 244107020048 |
| Kelas | TI - 3H |
| Mata Kuliah | Pemrograman Mobile |

# Praktikum 1: Audit layer project lama

## 1. Petakan file ke layer

Audit dimulai dengan memetakan tanggung jawab setiap file pada proyek lama.
Pemeriksaan berfokus pada penempatan layer, logika di dalam `build()`, dan dependency injection (DI) di file halaman.

| File (week5) | Layer seharusnya | Kenyataannya | Masalah |
|---|---|---|---|
| `lib/pages/notes_page.dart` | presentation | presentation + logika format | saya format `note.updatedAt.toLocal()` di dalam `build()` dan widget memanggil `syncNotes()` |
| `lib/pages/settings_page.dart` | presentation | presentation + parsing + DI | `DateTime.parse(iso).toLocal()` berjalan di widget dan `Provider((ref) => PrefsRepository())` saya deklarasikan di file halaman |
| `lib/data/local/note.dart` | data (model) | model sekaligus entity | Satu kelas `Note` dipakai SQLite dan widget, jadi `toMap`/`fromMap` hidup di tipe yang dibaca UI |
| `lib/data/local/db.dart` | data | data | Sudah benar, tetapi `sync.dart` dan repository meng-import-nya langsung |
| `lib/data/prefs.dart` | data | data tanpa kontrak | Saya belum membuat interface, jadi UI bergantung pada kelas konkret |
| `lib/data/repositories/note_repository.dart` | data (impl) + domain (kontrak) | tercampur | Interface dan implementasi ada di satu kelas dan method-nya melempar exception mentah |
| `lib/data/sync.dart` | data | semua layer sekaligus | File ini mengimpor `dio`, `sqflite`, `flutter_riverpod`, lalu memuat entity `Post`, parser JSON, cache-first, throttle 30 detik, `syncNotes`, dan `forceOfflineProvider` |

`lib/data/sync.dart` mencampur model, akses data, kebijakan cache, sinkronisasi, dan provider. File ini menjadi fokus pemisahan tanggung jawab.
Import `flutter_riverpod` mengikat sebagian logika sync pada container provider. Pemisahan use case memungkinkan aturan tersebut diuji dengan repository palsu.
Pembacaan import juga menemukan hubungan antarhalaman: `lib/pages/notes_page.dart:6` mengimpor `settings_page.dart`, jadi dua fitur saling menyentuh widget.

Empat layar berikut saya ambil dari aplikasi Minggu 5 yang masih terpasang di HP, sebagai kondisi awal yang dipetakan tabel di atas.

<img src="../screenshots/praktikum1/01_before_notes_list.png" width="240"> <img src="../screenshots/praktikum1/03_before_sync_snackbar.png" width="240"> <img src="../screenshots/praktikum1/08_before_settings_light.png" width="240"> <img src="../screenshots/praktikum1/10_before_home_dark.png" width="240">

## 2. Tandai tiga pelanggaran klasik

Tiga pemeriksaan berikut mencatat kondisi proyek sebelum refactor.

```bash
# (a) Widget yang menyentuh jaringan / database langsung
grep -rnE "Dio|http\.|openDatabase|SharedPreferences|sqflite" lib/pages
→ 0 hasil
```

Grep (a) tidak menemukan akses langsung karena halaman Minggu 5 sudah menggunakan repository.

```bash
# (b) Logika bisnis di dalam build()
grep -rnE "DateFormat|jsonDecode|toIso8601String|DateTime\.parse|\.toLocal\(\)" lib/pages
lib/pages/notes_page.dart:149:    '${note.body}\n${note.updatedAt.toLocal()} '
lib/pages/settings_page.dart:52:    : DateTime.parse(iso).toLocal().toString()),
→ 2 hasil
```

Grep (b) menemukan dua baris pemformatan dan parsing tanggal di widget.

```bash
# (c) Instansiasi manual (DI bocor)
grep -rnE "Repository\(" lib/pages
lib/pages/settings_page.dart:5:    Provider((ref) => PrefsRepository());
→ 1 hasil
```

Grep (c) menangkap satu provider yang saya deklarasikan di file halaman, dan `lib/pages/notes_page.dart` mengimpor `../data/sync.dart` serta `../data/repositories/note_repository.dart`, jadi presentation menggantung pada implementasi lapisan data.
Temuan tersebut menjadi daftar pekerjaan refactor. Setelah perubahan, pola yang sama diperiksa kembali pada folder presentation.

## 3. Gambar struktur target

Struktur target memisahkan aturan bisnis, akses data, antarmuka, dan infrastruktur framework.

```text
lib/
├── core/                     # murni Dart, lintas fitur
│   ├── failures.dart         # sealed Failure + AppException
│   └── format.dart           # fungsi format murni (teruji)
├── app/                      # infrastruktur framework, sengaja di luar core
│   ├── database/app_database.dart
│   ├── network/http_client.dart
│   └── router.dart
├── features/
│   └── notes/
│       ├── domain/
│       │   ├── entities/note.dart
│       │   ├── repositories/note_repository.dart   # interface
│       │   └── usecases/{get_notes,add_note,sync_notes}.dart
│       ├── data/
│       │   ├── models/note_model.dart
│       │   └── repositories/note_repository_impl.dart
│       └── presentation/
│           ├── providers/notes_providers.dart      # satu-satunya titik wiring
│           ├── pages/notes_page.dart
│           └── widgets/{notes_list,add_note_dialog}.dart
└── routes.dart
```

Ada dua penyesuaian terhadap contoh modul.
Modul menaruh `core/providers.dart` untuk provider lintas fitur, sedangkan saya memindahkan infrastruktur ber-Flutter ke `lib/app/`, karena provider `openDatabase` dan `Dio` di `core/` membuat grep sterilitas `lib/core` selalu merah.
Modul menulis `routes.dart` sebagai `GoRouter` dan konstanta rute; project saya tidak memakai `GoRouter` dan modul melarang fitur baru, jadi `lib/routes.dart` saya isi konstanta `AppRoutes` dan `lib/app/router.dart` saya isi pemetaan rute ke builder.
`HomePage` saya tempatkan di `lib/shared/pages/` karena shell dua tab itu harus mengenal fitur posts juga; kalau ia tinggal di `features/notes`, fitur notes perlu meng-import fitur posts hanya untuk menampilkan tab kedua.

Folder Minggu 5 dipertahankan sebagai pembanding dan sumber pemulihan tanpa menulis ulang riwayat Git.

# Praktikum 2: Domain dan data per fitur

## 1. Entity murni (domain)

Entity domain hanya memuat data catatan dan tidak bergantung pada Flutter atau SQLite.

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
}
```

File `lib/features/notes/domain/entities/note.dart` itu tidak punya `toMap` dan tidak punya satu `import` pun.
Pemetaan SQLite menjadi tanggung jawab model pada layer data.

## 2. Failure dan kontrak repository (domain)

Kegagalan storage, jaringan, dan validasi direpresentasikan melalui hierarki `Failure` di `lib/core/failures.dart`.

```dart
sealed class Failure {
  const Failure(this.message);
  final String message;
  @override
  String toString() => message;
}

class LocalFailure extends Failure { const LocalFailure(super.message); }
class NetworkFailure extends Failure { const NetworkFailure(super.message); }
class ValidationFailure extends Failure { const ValidationFailure(super.message); }
```

`LocalFailure`, `NetworkFailure`, dan `ValidationFailure` membedakan sumber kegagalan.
`AppException` saya pakai sebagai jembatan karena `AsyncNotifier` butuh objek yang bisa di-throw, bukan `Failure` biasa.

```dart
class AppException implements Exception {
  const AppException(this.failure);
  final Failure failure;
  @override
  String toString() => failure.message;
}
```

Interface `NoteRepository` berada di domain. Nilai kembalian berupa Dart records memuat hasil operasi dan `Failure?`.
Dart records dipilih agar kontrak tetap eksplisit tanpa menambah dependency `fpdart`.

```dart
abstract class NoteRepository {
  Future<({List<Note> notes, Failure? failure})> fetchNotes();
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body,
  });
  Future<({Failure? failure})> deleteNote(int id);
  Future<({int count, Failure? failure})> countDirty();
  Future<({Failure? failure})> markAllSynced();
}
```

Tiga method terakhir saya tambahkan di atas contoh modul karena project saya sudah punya hapus catatan, badge dirty, dan tombol sync.
Ketiganya dipertahankan agar refactor tidak menghilangkan perilaku aplikasi.

## 3. Model dan implementasi (data)

Konversi antara baris SQLite dan entity domain ditempatkan pada model di layer data.

```dart
class NoteModel extends Note {
  const NoteModel({super.id, required super.title, super.body = '',
      required super.updatedAt, super.dirty = false});

  Map<String, Object?> toMap() => {
        'id': id, 'title': title, 'body': body,
        'updated_at': updatedAt.toIso8601String(),
        'dirty': dirty ? 1 : 0,
      };

  factory NoteModel.fromMap(Map<String, Object?> map) => NoteModel(
        id: (map['id'] as num?)?.toInt(),
        title: map['title'] as String? ?? '',
        body: map['body'] as String? ?? '',
        updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        dirty: ((map['dirty'] as num?)?.toInt() ?? 0) == 1,
      );
}
```

`NoteModel` mewarisi `Note` supaya saya tidak menulis ulang field, dan `toEntity()` di ujung file menjaga agar objek yang naik ke layer atas tidak pernah bertipe data.
`DateTime.tryParse` dengan fallback ke epoch saya pakai karena baris lama dari project Minggu 5 punya format kolom `updated_at` yang sama, dan satu baris rusak tidak boleh menggagalkan seluruh daftar.

Implementasi repository membungkus tiap panggilan sqflite dengan `try`/`catch` lalu mengubah exception paket menjadi `Failure`.

```dart
class NoteRepositoryImpl implements NoteRepository {
  NoteRepositoryImpl({Future<Database> Function()? openDb})
      : _openDb = openDb ?? openAppDatabase;

  final Future<Database> Function() _openDb;

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async {
    try {
      final db = await _openDb();
      final rows = await db.query('notes', orderBy: 'updated_at DESC');
      return (
        notes: rows.map((row) => NoteModel.fromMap(row).toEntity()).toList(),
        failure: null,
      );
    } catch (e) {
      return (notes: const <Note>[],
          failure: LocalFailure('Gagal membaca catatan: $e'));
    }
  }
  // addNote, deleteNote, countDirty, markAllSynced memakai pola yang sama
}
```

Parameter `openDb` memungkinkan provider dan test memasok pembuka database yang berbeda.

## 4. Use case: satu operasi bisnis

Use case saya buat untuk operasi yang mengambil keputusan, dan `AddNote` adalah tempat aturan bisnis paling jelas di fitur ini.

```dart
class AddNote {
  const AddNote(this._repository);
  final NoteRepository _repository;

  Future<({Note? note, Failure? failure})> call({
    required String title,
    String body = '',
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        (note: null, failure: const ValidationFailure('Judul tidak boleh kosong')),
      );
    }
    return _repository.addNote(title: trimmed, body: body);
  }
}
```

`GetNotes` meneruskan hasil repository tanpa menambah aturan, dan saya tetap memakainya agar notifier tidak memanggil repository langsung.
`SyncNotes` saya buat karena operasi ini menggabungkan tiga panggilan dan harus berhenti di langkah pertama yang gagal.

```dart
Future<({int synced, Failure? failure})> call() async {
  final dirty = await _repository.countDirty();
  if (dirty.failure != null) return (synced: 0, failure: dirty.failure);
  if (dirty.count == 0) return (synced: 0, failure: null);

  await Future<void>.delayed(uploadDelay);

  final marked = await _repository.markAllSynced();
  if (marked.failure != null) return (synced: 0, failure: marked.failure);
  return (synced: dirty.count, failure: null);
}
```

Pertimbangan pemisahan use case dibahas pada Refleksi nomor 2.
Dua layar berikut membuktikan use case saya bekerja di atas data lama: judul kosong ditolak tanpa satu query pun berjalan, dan catatan baru masuk dengan badge dirty.

<img src="../screenshots/praktikum2/01_validation_failure_snackbar.png" width="240"> <img src="../screenshots/praktikum2/02_after_note_saved_dirty.png" width="240">

# Praktikum 3: Presentation, DI, dan verifikasi

## 1. Dependency injection dengan Riverpod

`lib/features/notes/presentation/providers/notes_providers.dart` saya jadikan satu-satunya tempat wiring, tanpa package DI tambahan selain Riverpod.
Layer data saya sambungkan lewat interface domain, dan pembuka database saya suntikkan dari provider supaya gampang diganti saat test.

```dart
final noteRepositoryProvider = Provider<NoteRepository>(
  (ref) => NoteRepositoryImpl(openDb: openAppDatabase),
);

final getNotesProvider =
    Provider<GetNotes>((ref) => GetNotes(ref.watch(noteRepositoryProvider)));
final addNoteProvider =
    Provider<AddNote>((ref) => AddNote(ref.watch(noteRepositoryProvider)));
final syncNotesProvider =
    Provider<SyncNotes>((ref) => SyncNotes(ref.watch(noteRepositoryProvider)));
```

Notifier memegang tiga aksi halaman: memuat daftar, menambah catatan, dan men-sync.
Kegagalan use case saya kembalikan ke pemanggil sebagai `Failure`, bukan saya lempar, karena UI menampilkannya sebagai snackbar.

```dart
class NotesNotifier extends AsyncNotifier<List<Note>> {
  @override
  Future<List<Note>> build() async {
    final result = await ref.watch(getNotesProvider).call();
    if (result.failure != null) throw AppException(result.failure!);
    return result.notes;
  }

  Future<Failure?> add({required String title, String body = ''}) async {
    final result = await ref.read(addNoteProvider).call(title: title, body: body);
    if (result.failure != null) return result.failure;
    ref.invalidateSelf();
    return null;
  }

  Future<({int synced, Failure? failure})> sync() async {
    final result = await ref.read(syncNotesProvider).call();
    if (result.failure == null) ref.invalidateSelf();
    return result;
  }
}
```

Contoh modul memakai `FutureProvider` untuk daftar catatan, dan saya menggantinya dengan `AsyncNotifier` karena setiap habis menulis atau men-sync UI butuh daftar baru.
`ref.invalidateSelf()` di dalam notifier lebih jelas daripada provider kedua yang harus saya invalidate dari luar.

```dart
final notesProvider =
    AsyncNotifierProvider<NotesNotifier, List<Note>>(NotesNotifier.new);

final unsyncedNoteCountProvider = Provider<int>((ref) {
  final notes = ref.watch(notesProvider).value ?? const <Note>[];
  return notes.where((note) => note.dirty).length;
});
```

Daftar artikel tetap saya biarkan memakai `FutureProvider` seperti contoh modul, karena alurnya memang baca cache dulu lalu segarkan di background.
Badge jumlah catatan belum tersinkron saya turunkan dari daftar yang sudah dimuat, bukan dari `countDirty()` kedua; satu fakta yang dipegang dua query memberi peluang badge dan daftar tampil tidak cocok.

## 2. Halaman hanya membaca state

`lib/features/notes/presentation/pages/notes_page.dart` hasil refactor tidak memuat SQL, Dio, JSON, atau parsing tanggal.

```dart
class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notesProvider);
    return state.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorView(
        message: 'Gagal memuat catatan: $e',
        onRetry: () => ref.invalidate(notesProvider),
      ),
      data: (notes) => notes.isEmpty
          ? const Center(child: Text('Belum ada catatan.'))
          : NotesList(notes: notes),
    );
  }
}
```

`HomePage` membaca `unsyncedNoteCountProvider` untuk badge dan memanggil `ref.read(notesProvider.notifier).sync()` untuk tombol cloud, sehingga panggilan `syncNotes(repo)` dari widget seperti di Minggu 5 tidak ada lagi.
Pesan untuk UI melewati batas error aplikasi: `ErrorView` hanya menerima `String message`, dan snackbar di `lib/shared/pages/home_page.dart:23` serta `home_page.dart:31` mengirim `failure.message`.

## 3. Verifikasi dependency rule

Empat pemeriksaan berikut saya jalankan setelah wiring selesai, dan semua harus nol hasil atau hijau.

```bash
# (1) Presentation steril dari data mentah: harus nol hasil
grep -rnE "Dio\(|openDatabase|getDatabasesPath|FlutterSecureStorage|SharedPreferences\.getInstance|jsonDecode" \
  lib/features/*/presentation
→ 0 hasil

# (2) Domain dan core steril dari framework dan package: harus nol hasil
grep -rnE "import 'package:flutter|import 'package:dio|import 'package:sqflite|import 'package:firebase" \
  lib/features/*/domain lib/core
→ 0 hasil

# (3) Static analysis dan test
flutter analyze → No issues found! (40,4 s)
flutter test    → All tests passed! (27/27)
```

Path pemeriksaan mengikuti struktur aktual: `features/*/presentation` menggantikan `lib/pages`.
Pola `import 'package:flutter` pada grep (2) ikut menangkap `flutter_riverpod`, jadi satu perintah itu memeriksa seluruh package ber-Flutter di domain.

```bash
# (4) dua grep tambahan saya sendiri
grep -rnE "import 'package:(sqflite|dio|shared_preferences)" lib/features/*/presentation lib/shared
→ 0 hasil

grep -rnE "Dio\(|openDatabase|SharedPreferences\.getInstance" lib --include='*.dart' \
  | grep -vE "^lib/(app|features/[a-z]+/data)/"
→ 0 hasil
```

Pemeriksaan tambahan mencakup import storage dan akses framework di luar batas data/infrastruktur. Pola `DateTime.parse`, `toIso8601String`, serta `Repository(` kini tidak muncul lagi di presentation.

## Definisi selesai

Modul menutup Praktikum 3 dengan empat syarat: aplikasi berjalan sama seperti sebelum refactor, tiga grep nol hasil, `flutter analyze` bersih, dan test hijau.
Syarat pertama menuntut uji manual tiap fitur dan screenshot before/after, dan kedua bukti itu saya kumpulkan pada tabel berikut dari perangkat serta data yang sama.
Karena `applicationId` kedua APK identik, aplikasi hasil refactor membaca baris SQLite dan SharedPreferences milik aplikasi Minggu 5.

| Layar | Before (Week 5) | After (Week 7) |
|---|---|---|
| Daftar catatan | <img src="../screenshots/praktikum1/07_before_notes_tab.png" width="240"> | <img src="../screenshots/praktikum3/01_after_notes_list.png" width="240"> |
| Hasil tulis catatan | <img src="../screenshots/praktikum1/02_before_two_notes.png" width="240"> | <img src="../screenshots/praktikum3/02_after_add_dialog.png" width="240"> |
| Snackbar sync | <img src="../screenshots/praktikum1/03_before_sync_snackbar.png" width="240"> | <img src="../screenshots/praktikum3/03_after_sync_snackbar.png" width="240"> |
| Daftar setelah sync | <img src="../screenshots/praktikum1/04_before_after_sync.png" width="240"> | <img src="../screenshots/praktikum3/04_after_sync_done.png" width="240"> |
| Artikel cache-first | <img src="../screenshots/praktikum1/06_before_posts_cached.png" width="240"> | <img src="../screenshots/praktikum3/05_after_posts_cached.png" width="240"> |
| Artikel saat mode offline | <img src="../screenshots/praktikum1/06b_before_posts_offline.png" width="240"> | <img src="../screenshots/praktikum3/05b_after_posts_offline.png" width="240"> |
| Settings terang | <img src="../screenshots/praktikum1/08_before_settings_light.png" width="240"> | <img src="../screenshots/praktikum3/06_after_settings_light.png" width="240"> |
| Settings gelap | <img src="../screenshots/praktikum1/09_before_settings_dark.png" width="240"> | <img src="../screenshots/praktikum3/07_after_settings_dark.png" width="240"> |
| Home gelap | <img src="../screenshots/praktikum1/10_before_home_dark.png" width="240"> | <img src="../screenshots/praktikum3/08_after_home_dark.png" width="240"> |
| Home terang | <img src="../screenshots/praktikum1/11_before_home_light_final.png" width="240"> | <img src="../screenshots/praktikum3/09_after_home_light.png" width="240"> |

Uji manual tiap fitur saya jalankan di HP, bukan emulator, dan saya kerjakan lebih dari lima menit seperti yang modul sarankan.
Alur yang saya coba: tulis catatan, lihat badge, jalankan sync, hapus catatan, lalu nyalakan `forceOffline` di tab Artikel.
Teks yang muncul tetap sama seperti Minggu 5, yaitu "1 belum tersinkron" dan "1 catatan berhasil disinkronkan", dan dua catatan lama saya dapat kembali setelah catatan percobaan saya hapus.

<img src="../screenshots/praktikum3/10_after_three_notes.png" width="240"> <img src="../screenshots/praktikum3/11_after_deleted_back_to_two.png" width="240">

# Refactoring, testing, dan error umum

## 1. Refactoring Challenge

Pola pemisahan layer juga diterapkan pada fitur posts agar aturan dependensi konsisten.
`lib/data/sync.dart` yang memegang enam tanggung jawab saya pecah menjadi tujuh file.

| File baru | Isi |
|---|---|
| `posts/domain/entities/post.dart` | entity murni `Post(id, title, body, userId)` |
| `posts/domain/repositories/post_repository.dart` | interface `readCachedPosts()` dan `refreshFromRemote()` |
| `posts/domain/usecases/get_cached_posts.dart` | baca cache SQLite lewat abstraksi |
| `posts/domain/usecases/refresh_posts.dart` | throttle 30 detik, `resetThrottle()`, lepas kunci saat gagal |
| `posts/data/models/post_model.dart` | `toMap`/`fromMap` untuk cache dan `fromJson`/`toJson` untuk kolom `payload` |
| `posts/data/remote/post_remote_data_source.dart` | satu-satunya tempat `Dio` memanggil `/posts` |
| `posts/data/repositories/post_repository_impl.dart` | menggabungkan remote dan cache, lalu mengubah `DioException` menjadi `NetworkFailure` |

`RefreshPosts` saya beri clock sendiri supaya throttle 30 detik bisa saya uji dengan jam palsu tanpa menunggu.

```dart
RefreshPosts(this._repository,
    {this.minInterval = const Duration(seconds: 30), DateTime Function()? now})
    : _now = now ?? DateTime.now;

void resetThrottle() => _lastAttemptAt = null;
```

Badan use case-nya memeriksa mode offline, lalu batas waktu, lalu memanggil repository; kegagalan jaringan saya lepas kunci supaya user masih bisa mencoba lagi.

```dart
Future<({List<Post> posts, bool skipped, Failure? failure})> call(
    {bool offlineMode = false}) async {
  if (offlineMode) return (posts: const <Post>[], skipped: true, failure: null);
  final now = _now();
  if (_lastAttemptAt != null && now.difference(_lastAttemptAt!) < minInterval) {
    return (posts: const <Post>[], skipped: true, failure: null);
  }
  _lastAttemptAt = now;
  final result = await _repository.refreshFromRemote();
  if (result.failure != null) {
    _lastAttemptAt = null;
    return (posts: const <Post>[], skipped: false, failure: result.failure);
  }
  return (posts: result.posts, skipped: false, failure: null);
}
```

Fitur settings saya refactor dengan cara yang sama: `preferences_repository.dart` di domain, implementasinya di data, dan parsing ISO ke `DateTime?` pindah dari widget ke data layer.
Butir kedua challenge meminta formatting tanggal dan parsing rute menjadi fungsi murni di `lib/core/format.dart` agar teruji tanpa widget.

```dart
String formatDateTime(DateTime value) => value.toLocal().toString();
```

Sebelumnya `notes_list.dart` dan `settings_page.dart` memanggil `.toLocal()` di dalam `build()` masing-masing, dan sekarang keduanya meng-import fungsi ini.
Parsing rute saya penuhi lewat `lib/routes.dart` dan `lib/app/router.dart`: settings saya buka dengan `Navigator.pushNamed(context, AppRoutes.settings)` dan tidak lagi lewat import widget antar-fitur.
Butir terakhir memindahkan exception mentah menjadi `Failure` sebelum mencapai UI, dan saya tutup di dua tempat, yaitu `NoteRepositoryImpl` yang mengubah exception sqflite menjadi `LocalFailure` dan `PostRepositoryImpl` yang mengubah `DioException` menjadi `NetworkFailure`.

## 2. Testing: use case dengan repository palsu

Domain saya uji tanpa SQLite, tanpa Dio, dan tanpa Firebase.
`test/support/fake_note_repository.dart` saya tulis dengan daftar in-memory dan kegagalan yang bisa saya suntikkan, mengikuti pola `FakeNoteRepository` di modul.

```dart
test('GetNotes meneruskan daftar dari repository', () async {
  final repo = FakeNoteRepository(items: [
    Note(title: 'A', updatedAt: DateTime(2026, 9, 27)),
  ]);
  final result = await GetNotes(repo).call();
  expect(result.failure, isNull);
  expect(result.notes.length, 1);
});
```

Test keduanya memeriksa aturan validasi, dan assertion pada `addCalls` yang memastikan repository asli tidak tersentuh sama sekali.

```dart
test('judul kosong ditolak tanpa menyentuh repository', () async {
  final repo = FakeNoteRepository();
  final result = await AddNote(repo).call(title: '   ');
  expect(result.failure, isA<ValidationFailure>());
  expect(repo.addCalls, 0);
});
```

Pelaksanaan P7 mencatat 27 test yang lulus dengan cakupan berikut.

| File | Jumlah | Isi |
|---|---|---|
| `test/features/notes/domain/usecases/get_notes_test.dart` | 2 | daftar diteruskan, failure diteruskan tanpa melempar |
| `.../add_note_test.dart` | 3 | trim judul, tolak judul kosong tanpa menyentuh repository, failure |
| `.../sync_notes_test.dart` | 3 | ada dirty maka `markAllSynced` jalan, 0 dirty maka tidak dipanggil, failure |
| `test/features/posts/domain/usecases/refresh_posts_test.dart` | 7 | cache, failure cache, offline, throttle di bawah 30 detik, di atas 30 detik, `resetThrottle`, lepas kunci saat gagal (pakai `_FakeClock`) |
| `test/features/notes/data/models/note_model_test.dart` | 4 | `fromMap` tahan field hilang dan `updated_at` rusak, flag `dirty` bertahan, `toEntity` |
| `test/features/settings/data/repositories/preferences_repository_impl_test.dart` | 3 | dark mode, parsing ISO ke `DateTime`, kegagalan storage menjadi `Failure` |
| `test/features/notes/presentation/notes_providers_test.dart` | 4 | override `noteRepositoryProvider` dengan fake, pesan error `db locked (simulasi)`, judul kosong menjadi `ValidationFailure` |
| `test/core/format_test.dart` | 1 | `formatDateTime` memakai zona lokal |

## 3. Error umum dan solusinya

Lima baris pertama adalah risiko yang modul daftarkan, dan kolom terakhir saya isi dengan keadaan project saya setelah refactor.

| Gejala | Penyebab umum | Yang saya lakukan |
|---|---|---|
| Import cycle, file saling mengimpor | presentation diimpor domain/data, atau satu fitur mengimpor presentation fitur lain | `HomePage` hanya menyusun tab, settings saya buka lewat `AppRoutes.settings`, dan grep import antar-`features/*/presentation` menghasilkan nol |
| `The argument type 'NoteModel' can't be assigned to 'Note'` | repository impl mengembalikan model, kontrak meminta entity | `.toEntity()` selalu saya panggil di batas data ke domain, contoh pada baris `rows.map((row) => NoteModel.fromMap(row).toEntity())` |
| `ref.watch` dipakai di luar widget atau provider | wiring DI ditulis di fungsi biasa atau constructor | seluruh wiring saya kumpulkan di file `*_providers.dart`, dan `main()` hanya memakai `container.read()` sebelum `runApp()` |
| Test butuh database sungguhan | use case diuji dengan `NoteRepositoryImpl` asli | test domain dan provider saya jalankan dengan fake di `test/support/`, dan tidak ada satu pun test yang memanggil `openDatabase` |
| Refactor merusak fitur yang sudah jalan | tidak ada snapshot dan tidak ada uji manual per fitur | folder Minggu 5 saya biarkan utuh sebagai rollback, `applicationId` saya samakan supaya data lama ikut teruji, lalu tiap fitur saya uji manual di HP |

Pengerjaan juga menghadapi tiga kendala pada wiring dan pengujian.
Pertama, provider infrastruktur yang saya taruh di `lib/core/` membuat grep sterilitas domain ikut merah, jadi saya pindahkan semuanya ke `lib/app/`.
Kedua, `SyncNotes` menunggu satu detik pada simulasi upload sehingga test melambat; saya jadikan durasi itu parameter `uploadDelay` dan test mengirim `Duration.zero`.
Ketiga, Riverpod 3 menolak `StateProvider` pada `forceOfflineProvider` sampai saya menambah `import 'package:flutter_riverpod/legacy.dart'`, dan saya memilih import itu daripada menulis ulang provider lama.

Pengambilan screenshot menghadapi kendala pada perintah `adb` dan koordinat perangkat.
Screenshot pertama saya rusak karena saya ambil dengan `adb shell cat` dan barunya tertambah carriage return, jadi header PNG-nya tidak valid; saya ganti ke `adb exec-out screencap -p`.
Dua tap saya juga sempat jatuh di luar aplikasi karena saya memakai koordinat tampilan `scrcpy` (lebar 900) alih-alih koordinat layar HP (lebar 720), dan satu screenshot saya buang karena yang tertangkap adalah layar launcher, bukan aplikasi.

## 4. Checklist verifikasi mandiri

| Butir modul | Hasil |
|---|---|
| Tiga grep sterilitas (presentation dan domain) nol hasil | tercapai, lihat Praktikum 3 bagian 3, plus dua grep tambahan saya sendiri |
| Interface di domain, implementasi di data, mapping hanya di model | tercapai untuk tiga fitur; `toMap`, `fromMap`, `fromJson` hanya ada di folder `data/models/` |
| Widget tidak menginstansiasi repository, semua lewat provider | tercapai, satu-satunya `NoteRepositoryImpl(` di luar folder data ada pada file provider |
| Aplikasi berjalan identik sebelum dan sesudah refactor, terbukti screenshot | tercapai, sepuluh pasang before/after pada perangkat dan data yang sama |
| `flutter analyze` bersih dan semua test lulus | `No issues found!` dan 27/27 lulus |

# Diagram layer dan arah dependensi

Diagram berikut merangkum arah dependensi antarlayer.

```text
            ┌──────────────────────────────────────────────┐
            │  PRESENTATION  pages / widgets / providers   │  ConsumerWidget, AsyncNotifier
            └───────────────┬──────────────────────────────┘
                            │ watches  (hanya state & Failure)
                            ▼
   ┌────────────────────────────────────────────────────────────┐
   │  DOMAIN  entities · repositories(interface) · usecases     │  ← pusat, pure Dart
   └───────────────▲────────────────────────▲───────────────────┘
                   │ implements             │ dipanggil lewat abstraksi
                   │                        │
   ┌───────────────┴──────────────┐   ┌─────┴────────────────────────────┐
   │  DATA  models · repo impl    │   │  INFRASTRUKTUR (lib/app)         │
   │  sqflite · shared_preferences│   │  openAppDatabase() · httpClient()│
   │  Dio (remote data source)    │   │  Database · Dio · SharedPreferences
   └──────────────────────────────┘   └──────────────────────────────────┘
```

Arah panah selalu ke dalam, yaitu presentation ke domain dan data ke domain.
Domain tidak mengenal Flutter, sqflite, dio, maupun shared_preferences, dan klaim itu saya dasarkan pada grep (2) yang memindai `lib/features/*/domain` serta `lib/core` dengan hasil nol import framework.

# AI Challenge

Sesuai permintaan AI Challenge, saya kirim satu prompt ke AI coding assistant untuk mengusulkan reorganisasi folder, lalu saya bandingkan usulannya dengan keputusan saya sendiri.
Prompt, output awal AI, checklist verifikasi, dan tabel usulan versus keputusan final saya catat di [`docs/ai-challenge-week7.md`](docs/ai-challenge-week7.md).
Empat usulan AI saya buang: `injectable` beserta codegen, `fpdart Either`, dua belas use case yang saya pangkas menjadi lima, dan provider `Dio` serta `openDatabase` yang AI taruh di `lib/core/`.
Provider itu saya pindah ke `lib/app/` karena ia membuat grep sterilitas domain saya selalu merah.

# Tugas

| Ketentuan modul | Status | Bukti |
|---|---|---|
| Minimal 1 fitur penuh terpisah menjadi domain, data, presentation | Terpenuhi | `notes` lengkap, dan `posts` serta `settings` saya ikutkan mengikuti pola yang sama |
| Entity dan model terpisah | Terpenuhi | `Note` tanpa import, `NoteModel` memegang `toMap`/`fromMap`/`toEntity` |
| Interface repository di domain, implementasi di data | Terpenuhi | `note_repository.dart` (abstract) dan `note_repository_impl.dart` |
| Use case, Failure, kontrak repository | Terpenuhi | `sealed Failure` plus records `({T, Failure?})`; 5 use case |
| DI terpusat dengan Riverpod tanpa package DI tambahan | Terpenuhi | `*_providers.dart`; `main()` memakai `ProviderContainer` |
| Halaman hanya membaca state | Terpenuhi | `state.when(...)` tanpa SQL, Dio, JSON, dan format mentah |
| Dependency rule terbukti, hasil tiga grep disertakan di README | Terpenuhi | lihat Praktikum 3 bagian 3 |
| Behavior identik, screenshot before/after tiap fitur | Terpenuhi | `screenshots/praktikum1/` lawan `screenshots/praktikum3/` pada perangkat dan data yang sama |
| Minimal 2 test yang lulus | Terpenuhi | 27/27 lulus, `test/support/fake_*_repository.dart` |
| AI Challenge didokumentasikan di `docs/` | Terpenuhi | `docs/ai-challenge-week7.md` |
| Struktur `lib/`, `test/`, `docs/`, `README.md`, `screenshots/` di folder minggu | Terpenuhi | folder `week7_clean_notes/` dan `screenshots/` di level minggu |

# Refleksi

## 1. Mengapa interface repository harus tinggal di domain, bukan di data? Apa yang rusak bila dibalik?

Interface menyatakan kebutuhan bisnis saya, yaitu daftar catatan terbaru, sementara `db.query('notes', orderBy: ...)` menyatakan cara menyimpan.
Kalau interface saya taruh di `data`, domain harus meng-import data untuk menyebut tipe parameternya, dan panah dependensi berbalik: layer terdalam bergantung pada layer terluar.
Kerusakan itu saya temui langsung saat menulis test, karena use case tidak bisa saya uji tanpa sqflite atau Dio sementara tipe yang mau saya fake berada di paket yang menarik native plugin.
Kalau nanti saya mengganti SQLite dengan Drift atau Hive, seluruh use case ikut berubah walaupun aturannya tidak berubah.
Grep sterilitas domain juga tidak akan pernah nol, sehingga bukti utama refactor saya hilang.

## 2. Kapan use case benar-benar dibutuhkan, dan kapan repository langsung ke notifier sudah cukup?

Use case saya butuhkan ketika ada keputusan yang harus diambil sebelum atau di antara panggilan data.
Contoh saya ada empat: validasi judul di `AddNote`, orkestrasi hitung lalu upload lalu tandai di `SyncNotes`, kebijakan throttle 30 detik plus lepas kunci saat gagal di `RefreshPosts`, dan penggabungan cache dengan remote di `GetCachedPosts`.
Repository langsung ke notifier sudah cukup ketika isinya penerusan satu baris seperti `deleteNote(id)`, `setDarkMode(bool)`, dan `markOpenedNow()`.
Menambah use case di tempat seperti itu tidak menambah aturan, hanya menambah satu file dan satu lapis yang harus dibaca orang berikutnya.
Pembeda yang saya pakai: kalau sebuah use case bisa saya tulis sebagai `_repository.x(args)` tanpa `if` kedua atau `await` kedua, ia tidak perlu ada.

## 3. Apa biaya over-engineering bagi tim kecil, dan kapan biayanya sepadan?

Dua belas file use case berarti dua belas tempat mencari saat menelusuri bug dan dua belas provider tambahan di titik wiring.
Setiap field baru harus saya sinkronkan pada empat tempat sekaligus, yaitu entity, model, use case, dan notifier.
Untuk project kuliah satu orang seperti ini, biaya itu berupa jarak tambahan antara ide dan kode, dan bagian yang paling dulu saya korbankan biasanya test, karena harus membuat tiga lapis lebih dulu.
Biayanya sepadan ketika beberapa orang menyentuh fitur yang sama dan domain harus bisa diuji tanpa menyalakan Flutter, atau ketika aturan bisnis bercabang menjadi validasi, retry, kompensasi, dan flag.
Ia juga terbayar ketika sumber data bertambah dari SQLite ke REST lalu ke Firebase sehingga Open/Closed benar-benar terpakai.
Aturan yang saya pakai: mulai dari repository plus notifier, lalu naikkan sepotong logika menjadi use case pada saat ia punya `if` kedua atau dipakai dua tempat.

## 4. Bagian mana dari usulan AI yang Anda tolak atau sederhanakan, dan mengapa?

Empat bagian saya tolak.
Pertama, `injectable` dengan `build_runner`, karena Riverpod `Provider` sudah berfungsi sebagai container injeksi dan codegen menambah satu build step untuk mengganti tiga baris.
Kedua, `Either<Failure, T>` dari fpdart saya ganti Dart records yang sama eksplisitnya, nol dependensi, dan lebih pendek daripada `fold(onLeft:, onRight:)`.
Ketiga, use case untuk setiap operasi saya pangkas dari dua belas menjadi lima dengan kriteria pada refleksi nomor 2.
Keempat, AI menaruh `database_provider.dart` dan `dio_provider.dart` di `lib/core/`, dan saya tolak karena `lib/core/` saya jadi tidak lagi pure Dart.
Grep verifikasi yang memindai `domain` serta `core` akan selalu merah, dan hasil yang selalu merah berhenti dipercaya orang.
Keputusan atas usulan AI didasarkan pada aturan dependensi, kebutuhan proyek, dan hasil pemeriksaan.

# Cara menjalankan

```bash
cd 07-week-7-clean-architecture/week7_clean_notes
flutter pub get
flutter analyze          # → No issues found!
flutter test
flutter run              # emulator atau HP, cek daftar perangkat dengan adb devices
```

Build dan pasang ke perangkat fisik tanpa menghapus data lama, karena `applicationId` saya samakan dengan project Minggu 5.

```bash
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

Untuk membandingkan sebelum dan sesudah, saya pasang APK Minggu 5 dari `05-week-5-local-storage-offline-first/week5_offline_notes` lebih dulu dan membuat beberapa catatan.
Setelah itu saya timpa dengan APK Minggu 7, dan daftar yang sama muncul dari tabel `notes` yang sama.
Perhatikan bahwa kedua APK memakai `applicationId` yang sama, jadi menimpanya akan menghentikan aplikasi Minggu 5 di HP Anda.

# Referensi

- Slide Week 7: Clean Architecture
- [Flutter App architecture guide](https://docs.flutter.dev/app-architecture)
- [Robert C. Martin, The Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012-08-13/the-clean-architecture.html)
- [Riverpod Providers dan dependency injection](https://riverpod.dev/docs/concepts/providers)
- [Dart Records](https://dart.dev/language/records)
- [fpdart, alternatif Either](https://pub.dev/packages/fpdart)
- [sqflite](https://pub.dev/packages/sqflite), [dio](https://pub.dev/packages/dio), [shared_preferences](https://pub.dev/packages/shared_preferences)
- Codelab `#07 Clean Architecture`, Praktikum 1 sampai 3, Definisi selesai, AI Challenge, Refactoring testing dan error umum, Tugas refleksi referensi
