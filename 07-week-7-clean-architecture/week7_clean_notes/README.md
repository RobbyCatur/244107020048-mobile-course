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

