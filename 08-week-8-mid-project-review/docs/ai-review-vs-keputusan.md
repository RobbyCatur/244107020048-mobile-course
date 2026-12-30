# Usulan AI dan keputusan implementasi

Keputusan berikut diambil asisten untuk menyiapkan perubahan lokal. Tabel ini belum merupakan approve dari pemilik repo atau reviewer sejawat.

| ID | Verifikasi | Keputusan lokal | Bukti dan alasan |
|---|---|---|---|
| R1 | Callback `notes_list.dart` mengabaikan hasil `delete()`. Widget test sebelum perbaikan tidak menemukan pesan gagal. | Diterapkan | `_deleteNote()` menunggu hasil, memeriksa `mounted`, lalu menampilkan pesan kegagalan. Tes widget gagal sebelum perubahan dan lulus sesudahnya. |
| R2 | Fake lama punya dua sumber daftar dan delete tanpa mutasi. Tes retensi data, hapus, dan salinan hasil gagal. | Diterapkan | `_stored` disalin dari data awal; hasil baca salinan; ID monoton; delete serta mark synced memutasi hanya saat berhasil. Kegagalan delete mempertahankan data. |
| R3 | Memang ada import implementasi repository pada provider presentation. Namun domain/core tidak mengimpor framework/data, widget tidak mengakses database, dan file provider berperan sebagai wiring DI yang didokumentasikan P7. | Ditolak untuk perubahan P8 | Pemindahan wiring ke `app/` boleh menjadi refactor terpisah, tetapi bukan perbaikan bug yang terbukti. Klaim bahwa lokasinya otomatis melanggar dependency rule tidak cukup. Domain tetap memakai interface `NoteRepository`; injeksi lewat override bekerja pada tes. |
| R4 | Tes awal belum memeriksa pesan gagal hapus atau retensi catatan awal setelah tambah. | Diterapkan | Enam tes repository tiruan di `test/support/fake_note_repository_test.dart`, dua widget test di `test/features/notes/presentation/notes_review_test.dart`. |
| R5 | Callback menjadi lebih panjang setelah handling error. | Diterapkan sebagai bagian R1 | Metode bernama `_deleteNote` mengumpulkan alur hapus tanpa mengubah kontrak notifier. Ini keputusan keterbacaan, bukan temuan bug tambahan. |

## Bukti sebelum dan sesudah

- File sebelum perubahan: `evidence/notes_list-before.dart.txt` dan `evidence/fake_note_repository-before.dart.txt`.
- `evidence/red-tests.txt`: enam tes regresi dijalankan sebelum perbaikan, **lima gagal dan satu lulus**. Nama tes pada log berasal dari lokasi file gabungan sebelum dipisah menjadi unit review repository dan UI.
- `evidence/tests.txt`: seluruh 35 tes sesudah perbaikan lulus. Capture gambar merupakan tes opsional yang dijalankan terpisah melalui `evidence/widget-capture.txt`.
- `evidence/architecture.json`: scan presentation, domain, dan core tanpa kecocokan pada lima kelompok pola. Penolakan R3 juga didasarkan pada pembacaan source, bukan scan saja.

Percobaan tes pertama gagal saat memuat SDK karena konfigurasi package lama. Sesudah `flutter pub get`, tes dapat berjalan dan menghasilkan kegagalan regresi di atas. Log masalah SDK disimpan sebagai `evidence/initial-stale-sdk-tests.txt` agar tidak salah dianggap sebagai bukti bug aplikasi.

Saran AI tidak dipakai untuk menambahkan validasi judul kosong sebagai fitur baru: use case `AddNote` P7 sudah memiliki `trim()` dan penolakan judul kosong. Mengikuti contoh PR codelab secara harfiah pada bagian itu akan mengklaim perbaikan yang sebenarnya sudah ada.
