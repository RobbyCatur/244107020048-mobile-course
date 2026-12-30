# Skenario pengujian P12

## Arrange, Act, Assert

Test validasi menyiapkan string, memanggil `isValidTaskTitle`, lalu memeriksa nilai boolean. Test use case menyiapkan fake, memanggil operasi, dan memeriksa data serta jumlah panggilan. Test widget merender halaman, memasukkan teks atau menekan tombol, lalu memeriksa tampilan setelah `pumpAndSettle`.

## Peta kasus

| Area | Kasus sukses | Kasus tepi atau kegagalan |
|---|---|---|
| Validasi judul | Teks biasa dan trim judul | String kosong, seluruhnya spasi |
| Repository notes | Data diteruskan ke provider | `LocalFailure` menjadi error state |
| Pencarian | Kapitalisasi berbeda dan substring | Query kosong, spasi tepi, hasil kosong |
| Indeks | Hasil sama dengan filter awal | Sumber immutable dan daftar kosong |
| Hapus | Fake menghapus ID yang dipilih | Repository gagal; UI tetap menampilkan catatan |
| Chat | Stream digabung dan cache dipakai | Konfigurasi kosong, HTTP gagal, payload rusak |
| Integrasi | Tambah, cari, lalu hapus | Judul unik, hasil pencarian, dan perubahan SQLite diperiksa pada emulator 10inch; lulus |

## Regresi fake

Fake sebelumnya memakai `_stored.isEmpty ? items : _stored`. Keadaan `_stored` kosong memiliki dua arti yang berbeda: belum pernah ditulis dan seluruh data sudah dihapus. Akibatnya hasil pengujian tidak mengikuti keadaan akhir yang sebenarnya. Satu daftar internal yang diinisialisasi dari `items` menghapus ambiguitas tersebut.

## Batas verifikasi

Tidak ada uji jaringan Gemini nyata, distribusi beta, atau dashboard Firebase dalam suite ini. Hasil pengujian integrasi pada emulator tersimpan di `evidence/integration-10inch.txt`.
