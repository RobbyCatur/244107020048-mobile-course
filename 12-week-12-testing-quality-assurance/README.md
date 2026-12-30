| Key | Value |
|------|-----------------------|
| Nama | Robby Catur Wicaksono |
| NIM | 244107020048 |
| Kelas | TI - 3H |
| Mata Kuliah | Pemrograman Mobile |

Praktikum ini melanjutkan aplikasi P11. Pengujian berfokus pada validasi judul, dependensi repository, pencarian, kegagalan hapus, dan alur tambah-cari-hapus. Tidak ada API sungguhan dalam unit atau widget test.

# Praktikum 1: Skenario dan unit test

| Skenario | Jenis | Hasil yang diperiksa |
|------|-----------------------|---|
| Judul berisi teks | Unit | Valid dan diteruskan ke repository |
| Judul kosong atau hanya spasi | Unit | Ditolak sebelum penulisan |
| Query tidak cocok | Widget | Empty state pencarian tampil |
| Repository gagal memuat daftar | Widget | Pesan error tampil, tidak disamakan dengan daftar kosong |
| Hapus catatan gagal | Widget | Snackbar tampil dan baris tetap ada |
| Tambah lalu cari dan hapus | Integrasi | Alur aplikasi dengan SQLite pada perangkat |

Fungsi `isValidTaskTitle` mengikuti [codelab P12](https://jti-polinema.github.io/flutter-codelab/12-minggu-12-testing-quality-assurance/index.html) dan dipakai oleh use case `AddNote`. Dua test sumber dipertahankan dengan penyesuaian nama package yang memang diizinkan halaman. Cuplikan sumber lain tersimpan pada `docs/codelab/source-blocks.json`.

## 1. Validasi judul

```dart
bool isValidTaskTitle(String value) {
  return value.trim().isNotEmpty;
}
```
