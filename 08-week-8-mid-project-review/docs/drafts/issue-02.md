# Tampilkan kegagalan penghapusan catatan

Status: draf lokal. Belum dibuat di GitHub.

## Masalah

Notifier sudah mengembalikan `Failure?` saat hapus gagal, tetapi callback tombol hapus tidak membacanya. Pengguna tidak mendapat alasan mengapa catatan masih ada.

## Reproduksi sebelum perbaikan

1. Override `noteRepositoryProvider` dengan fake berisi catatan dan `deleteFailure`.
2. Render `NotesPage`, tekan ikon hapus.
3. Catatan tetap ada tanpa pesan kegagalan.

Widget test sebelum perubahan gagal menemukan teks error; lihat `../evidence/red-tests.txt`.

## Kriteria penerimaan

- Hasil hapus ditunggu dan pesan error tampil melalui SnackBar.
- Catatan tetap ada pada kegagalan; hapus berhasil memperbarui daftar.
- Akses context setelah await memeriksa `mounted`.
- Widget test gagal/berhasil dan suite P7 lulus.

Perlu perbaikan fake dari issue lokal 01 agar tes hapus berhasil menguji perubahan state secara benar.
