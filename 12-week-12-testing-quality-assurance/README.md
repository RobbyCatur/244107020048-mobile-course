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

# Praktikum 2: Fake repository

`FakeNoteRepository` menggantikan SQLite pada pengujian domain dan UI. Test baru menemukan kelemahan pada fake lama: penambahan pertama dapat mengabaikan data awal, sedangkan penghapusan terakhir dapat membuat data awal muncul kembali. Fake sekarang memakai satu daftar internal dan mengembalikan salinannya.

Test regresi menambahkan catatan di atas daftar awal, menghapus catatan baru, lalu menghapus catatan terakhir. Hasil akhirnya harus benar-benar kosong. Perubahan ini memperbaiki alat uji; tidak diklaim sebagai perbaikan database aplikasi.

# Praktikum 3: Widget dan integration test

Widget test memeriksa hasil yang terlihat pengguna: hasil query, input kosong, pesan error, tombol clear, dan kegagalan hapus. `integration_test/app_test.dart` menjalankan entry point aplikasi, menambah catatan uji, mencarinya, lalu menghapusnya. Data uji diberi judul unik agar tidak menyentuh catatan pengguna lain.

Integration test berhasil dijalankan pada emulator `10inch` (Pixel Tablet, Android 15, API 35). Test menambah catatan berjudul unik, memeriksa satu baris tersimpan di SQLite, mencari judul tersebut, lalu menghapusnya dan memastikan baris database sudah tidak ada. Hasilnya 1 integration test lulus. Bukti lengkap tersimpan di [`docs/evidence/integration-10inch.txt`](docs/evidence/integration-10inch.txt).

# Tugas: Hasil pemeriksaan

Analisis tercatat bersih, 63 unit/widget test lulus, dan 1 integration test lulus pada emulator. Coverage dihasilkan melalui `flutter test --coverage`; hasilnya 308 dari 381 baris (80,84%), tercatat pada [`docs/evidence/coverage-emulator-retry.txt`](docs/evidence/coverage-emulator-retry.txt). Coverage menunjukkan kode yang dijalankan, bukan bukti bahwa seluruh perilaku sudah benar.

- [`docs/evidence/analyze-emulator-retry.txt`](docs/evidence/analyze-emulator-retry.txt)
- [`docs/evidence/tests-emulator-retry.txt`](docs/evidence/tests-emulator-retry.txt)
- [`docs/test-scenarios.md`](docs/test-scenarios.md)

<img src="screenshots/01-query-kosong-widget.png" width="240"> <img src="screenshots/03-query-tidak-cocok-widget.png" width="240">

Bukti tampilan berasal dari render widget dengan fixture sintetis, bukan eksekusi integration test di perangkat.

## Cara menjalankan

```bash
cd 12-week-12-testing-quality-assurance
flutter pub get
flutter analyze
flutter test --coverage
flutter test integration_test/app_test.dart -d emulator-5554
```

Pilih ID perangkat yang benar melalui `flutter devices`. Stack mengikuti P11 dengan tambahan `integration_test` dari Flutter SDK.

# Refleksi

Kasus spasi pada query dan kegagalan hapus mudah terlewat jika pengujian hanya memeriksa layar sukses. Fake membantu mengendalikan error, tetapi fake sendiri harus mempertahankan perilaku data yang dijanjikan kontrak.

Widget test memeriksa interaksi tanpa biaya build Android. Integration test diperlukan untuk memastikan plugin SQLite, preferensi, navigasi, dan aplikasi yang dipasang bekerja bersama. Lulus widget test tidak menggantikan pemeriksaan tersebut.

# Referensi

- [Codelab pertemuan](https://jti-polinema.github.io/flutter-codelab/12-minggu-12-testing-quality-assurance/index.html)
- [Flutter: Pengujian aplikasi](https://docs.flutter.dev/testing/overview)
