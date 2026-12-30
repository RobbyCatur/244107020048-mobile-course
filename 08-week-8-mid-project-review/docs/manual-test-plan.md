# Pengujian manual pada HP

Pengujian lanjutan dilakukan melalui ADB pada 2409BRN2CY, Android 15, dengan APK debug yang baru dibangun dari source P7 termasuk perbaikan P8. Log pemasangan ada di `evidence/android-device-short-temp.txt`, hash APK di `evidence/installed-apk-sha256.txt`, dan hasil terstruktur di `evidence/device-test-results.json`.

| Langkah | Hasil aktual |
|---|---|
| Pasang pembaruan dan buka aplikasi | Berhasil; dua catatan awal tetap ada. |
| Simpan judul kosong | Ditolak dengan pesan validasi. |
| Tambah catatan `P7P8_Review_Perangkat` | Berhasil; data awal tetap terbaca. |
| Force-stop dan buka ulang | Catatan uji tetap tersimpan. |
| Sinkronisasi simulasi | Catatan uji berubah menjadi tersinkron. |
| Aktifkan mode gelap, force-stop, buka ulang | Pengaturan tetap aktif; dikembalikan ke terang setelah tes. |
| Buka artikel, aktifkan forceOffline | Artikel tetap terlihat pada mode offline simulasi; switch dikembalikan setelah tes. |
| Hapus catatan uji | Berhasil; keberadaan dua catatan awal diperiksa kembali. |
| Injeksi kegagalan hapus pada SQLite HP | Tidak dilakukan; diuji melalui widget test dengan fake. |
| Hapus seluruh catatan untuk empty state | Tidak dilakukan agar data awal tetap ada; empty state dibuktikan widget test. |
| Putuskan jaringan sungguhan dan uji refresh | Belum dilakukan; forceOffline merupakan simulasi. |
| Perbandingan seluruh perilaku dengan APK sebelum refactor | Belum dilakukan pada pengujian ulang ini; bukti historis P7 tetap terpisah. |

Screenshot perangkat tersimpan di [folder pengujian ulang P7-P8](../../07-week-7-clean-architecture/screenshots/pengujian-ulang-p7-p8/). Gambar widget yang sudah ada di P8 tetap diberi label render widget. Koneksi kabel sempat terputus setelah pemasangan, kemudian ADB berhasil tersambung ulang sebelum pengujian fitur.

Tidak ada database yang dihapus atau aplikasi yang di-uninstall. Hanya catatan uji yang ditambahkan selama pengujian ini yang dihapus.
