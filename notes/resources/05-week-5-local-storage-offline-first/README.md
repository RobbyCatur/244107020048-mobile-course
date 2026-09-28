# Referensi Minggu 5: Local Storage & Offline First

Daftar referensi dari codelab Week 5, dipakai selama praktikum `week5_offline_notes`.

- [Slide Week 5: Local Storage & Offline First](https://jti-polinema.github.io/flutter-codelab/00-slides/Week_05_Local_Storage_Offline_First.html)
- [Flutter cookbook: Store key-value data](https://docs.flutter.dev/cookbook/persistence/key-value)
- [shared_preferences package](https://pub.dev/packages/shared_preferences)
- [sqflite package](https://pub.dev/packages/sqflite)
- [Hive package (alternatif NoSQL)](https://pub.dev/packages/hive)
- [Drift package (alternatif reaktif)](https://pub.dev/packages/drift)
- [Riverpod: AsyncNotifier dan AsyncValue](https://riverpod.dev/docs/concepts/async_notifiers)
- [Learn Dart in Y Minutes](https://learnxinyminutes.com/dart/)

## Catatan pemakaian

| Referensi | Dipakai untuk |
|---|---|
| Flutter cookbook key-value | Pola `PrefsRepository` untuk tema gelap dan waktu terakhir dibuka (Praktikum 1) |
| shared_preferences | API `getBool`/`setBool`/`setString`; `setMockInitialValues` untuk `test/prefs_test.dart` |
| sqflite | Skema `notes` + `cached_posts`, `openDb` injektabel di `note_repository.dart` |
| Hive | Uji codegen di scratch project; `hive_generator` terbukti gagal resolve dan build di Dart 3.11, akhirnya ditolak |
| Drift | Uji boilerplate dan stream `select(notes).watch()`; hasilnya dipin `^2.34.0`, 64 paket, 550 baris codegen, keputusan ditunda |
| Riverpod AsyncNotifier | `DarkModeNotifier`, `notesProvider`/`dirtyCountProvider`, pola `hasError` di test (`.future` tidak lengkap saat error) |

Bukti lengkap ada di `05-week-5-local-storage-offline-first/week5_offline_notes/docs/ai-challenge-week5.md` dan `docs/evidence/`.
