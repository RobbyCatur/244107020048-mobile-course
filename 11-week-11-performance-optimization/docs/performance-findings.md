# Temuan performa P11

Proyek dilanjutkan dari P10. Temuan kode diperiksa melalui test perilaku dan microbenchmark Dart, kemudian kedua versi dijalankan dalam mode profile pada emulator `10inch`. Hasil pengukuran frame dan memori dicatat dalam [laporan performa](performance-report.md).

| Temuan | Dampak yang dapat dijelaskan dari kode | Tindakan |
|---|---|---|
| Setiap query memanggil `toLowerCase()` untuk semua judul | Normalisasi judul berulang pada daftar yang sama | Buat indeks judul saat daftar berubah, gunakan kembali untuk perubahan query |
| Provider badge mengamati state daftar penuh | Perubahan daftar berpotensi meneruskan evaluasi walau jumlah dirty sama | Pilih nilai count melalui `select` |
| Widget list sekaligus menyusun detail baris | Batas tanggung jawab dan penanganan aksi baris bercampur | Ekstrak `NoteTile`, beri key stabil, pertahankan lazy list |

`ListView.separated` pada proyek lama sudah lazy. Tidak ada `Image.network` pada fitur catatan, sehingga penggantian gambar dengan cache tidak dilakukan. Tidak ada bukti memory leak dari profiler; laporan ini tidak mencantumkan klaim tersebut.

`NoteTile` mempertahankan penanganan kegagalan hapus melalui snackbar yang sudah diperbaiki pada P8. Ekstraksi widget tidak mengubah kontrak operasi hapus.
