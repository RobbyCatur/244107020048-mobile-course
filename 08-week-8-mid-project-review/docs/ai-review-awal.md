# Review awal AI

Reviewer: Codex. Objek review: aplikasi P7 di `07-week-7-clean-architecture/week7_clean_notes`. Ini review AI lokal atas working tree, belum merupakan review sejawat atau review PR GitHub. Salinan file sebelum perubahan berada di `evidence/*-before.dart.txt`.

## Prompt

```text
Review PR Flutter ini sebagai senior Flutter dev.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, GoRouter, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 5 temuan teratas + level (blocker/saran)
+ alasan + usulan potongan kode perbaikan.
```

Penyesuaian konteks: belum ada PR; review memakai sumber P7 lokal. Aplikasi memakai Navigator named routes, bukan GoRouter. Jangan menganggap library pada prompt sebagai bukti implementasi.

## Output awal

1. **R1, blocker untuk perubahan terkait penghapusan: error hapus hilang di UI.** `NotesNotifier.delete()` mengembalikan `Failure?`, tetapi callback di `NotesList` mengabaikan nilainya. Jika SQLite gagal, pengguna tetap melihat catatan tanpa pesan. Usul: tunggu hasil delete dan tampilkan `SnackBar` jika gagal, dengan pemeriksaan `context.mounted` setelah `await`.

   ```dart
   final failure = await ref.read(notesProvider.notifier).delete(id);
   if (failure != null && context.mounted) {
     ScaffoldMessenger.of(context).showSnackBar(
       SnackBar(content: Text(failure.message)),
     );
   }
   ```

2. **R2, blocker untuk kepercayaan hasil tes: fake tidak mengikuti kontrak penyimpanan.** `fetchNotes()` memilih antara `items` dan `_stored`, sehingga tambah pertama menyembunyikan data awal; `deleteNote()` tidak mengubah data. Tes dapat memberi gambaran yang salah. Usul: salin data awal ke satu list penyimpanan, gunakan ID yang tidak bertabrakan, hapus hanya bila tidak gagal, dan kembalikan salinan list.

   ```dart
   _stored.removeWhere((note) => note.id == id);
   return (failure: null);
   ```

3. **R3, saran arsitektur: pindahkan wiring repository dari presentation ke composition root.** `notes_providers.dart` mengimpor implementasi data untuk membuat repository. Pemisahan ke `app/` dapat memperjelas DI. Jangan memindahkan implementasi database ke domain. Perlu verifikasi apakah aturan proyek memang melarang lokasi wiring yang sekarang sebelum menilainya sebagai pelanggaran.

   ```dart
   // Opsi pada composition root, bukan perubahan yang wajib diterapkan:
   ProviderScope(overrides: [noteRepositoryProvider.overrideWithValue(repo)]);
   ```

4. **R4, saran pengujian: tambahkan regresi untuk alur hapus dan retensi data fake.** Tes provider yang sudah ada memeriksa tambah/validasi, tetapi belum menjamin data lama tetap ada atau pesan error hapus muncul. Usul: tes tambah mempertahankan catatan awal, hapus terakhir menghasilkan daftar kosong, kegagalan hapus mempertahankan catatan, serta widget menampilkan pesan kegagalan.

   ```dart
   expect((await repo.fetchNotes()).notes, isEmpty);
   expect(find.text('Gagal menghapus (simulasi)'), findsOneWidget);
   ```

5. **R5, saran keterbacaan: beri nama alur hapus yang menangani kegagalan.** Setelah penanganan error ditambahkan, callback lebih mudah dibaca jika dipindahkan ke metode `_deleteNote`. Ini saran pendukung R1, bukan bug terpisah.

   ```dart
   onPressed: note.id == null ? null : () => _deleteNote(context, ref, note.id!),
   ```

Keputusan penerapan dan bukti dicatat terpisah di `ai-review-vs-keputusan.md`. Status blocker di sini merupakan penilaian AI awal; tidak mewakili keputusan reviewer manusia.
