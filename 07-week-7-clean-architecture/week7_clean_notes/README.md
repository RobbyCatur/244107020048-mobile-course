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

