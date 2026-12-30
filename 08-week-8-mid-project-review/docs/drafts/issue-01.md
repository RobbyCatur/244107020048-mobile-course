# Perbaiki state repository tiruan catatan

Status: draf lokal. Belum dibuat di GitHub.

## Masalah

`FakeNoteRepository` P7 memisahkan `items` awal dan `_stored`. Setelah penambahan pertama, catatan awal hilang dari hasil baca. `deleteNote()` mengembalikan hasil tanpa menghapus data. Hasil pengujian notifier/widget karena itu tidak mewakili kontrak penyimpanan.

## Reproduksi sebelum perbaikan

1. Buat fake dengan satu catatan awal ber-ID 1.
2. Tambahkan catatan baru, kemudian baca daftar. Catatan awal tidak ikut hasil.
3. Buat fake baru dengan satu catatan awal, hapus ID tersebut, lalu baca daftar. Catatan masih muncul.

Bukti gagal tersedia di `../evidence/red-tests.txt`.

## Kriteria penerimaan

- Tambah mempertahankan catatan awal dan menghasilkan ID berbeda, termasuk setelah penghapusan.
- Hapus terakhir menghasilkan daftar kosong; kegagalan hapus mempertahankan data.
- Modifikasi list hasil baca tidak mengubah penyimpanan internal.
- Count dirty dan mark synced mengikuti state yang disimpan.
- Unit test repository tiruan dan suite P7 lulus.

Implementasi lokal tersedia. Reviewer manusia belum memverifikasi atau menyetujui perubahan.
