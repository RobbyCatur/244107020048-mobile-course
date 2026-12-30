# Laporan pengukuran P11

## Lingkup pengukuran

Pengukuran dilakukan pada Dart VM desktop dengan 20.000 entity catatan sintetis dan 180 query per putaran pengukuran. Kedua pendekatan dipanaskan terlebih dahulu. Hasil pencarian dijumlahkan dan dibandingkan untuk memastikan optimasi tidak mengubah hasil. Perintah:

```bash
dart run tool/search_benchmark.dart
```

## Hasil

| Nilai | Hasil satu eksekusi tercatat |
|---|---|
| Pembuatan indeks | 11.950 mikrodetik |
| Filter awal, normalisasi seluruh judul setiap query | 779.944 mikrodetik |
| Filter dengan indeks judul | 443.941 mikrodetik |
| Total kecocokan kedua pendekatan | 2.401.140 |
| RSS proses pada akhir pengukuran | 88.031.232 byte |

Sumber angka: [`evidence/search-benchmark.json`](evidence/search-benchmark.json). Angka RSS merupakan satu pembacaan akhir, sehingga tidak dapat dipakai untuk menyatakan penurunan memori. Waktu eksekusi dapat berubah menurut mesin dan beban sistem. Pengukuran ini tidak mewakili frame time atau pengalaman perangkat.

## Perubahan yang diterapkan

1. `SearchNotes` membangun snapshot catatan dan judul yang sudah dinormalisasi. Provider indeks dibangun ulang saat `notesProvider` berubah, sehingga tambah/hapus tetap memperbarui hasil.
2. Provider badge memakai `select` untuk nilai jumlah dirty. Badge tetap dihitung dari daftar penuh.
3. `NoteTile` dipisahkan dan diberi key berdasarkan ID. List tetap menggunakan builder; controller search tetap dibuang ketika widget selesai digunakan.

Test kesetaraan membandingkan hasil indeks dengan fungsi filter awal untuk query kosong, spasi, kapitalisasi berbeda, substring, dan hasil kosong.

## Profiling Android sebelum dan sesudah

Baseline memakai APK profile P10 dan versi sesudah memakai APK profile P11. Keduanya berjalan bergantian pada emulator `10inch` (Pixel Tablet, Android 15/API 35, 1080 × 1920, density 240). Database yang sama memuat 2.002 catatan sintetis. Skenario terdiri atas delapan swipe, pencarian `Belanja`, `Tugas`, dan `zzz-tak-ada`, lalu lima kali membuka pengaturan dan kembali ke daftar. Setiap navigasi diverifikasi melalui hierarki UI.

Pengambilan memakai Dart VM Service: event `Flutter.Frame`, timeline Dart/Embedder/GC, allocation profile setelah GC, serta heap snapshot sebelum dan sesudah skenario. Waktu frame berasal dari field `build` dan `raster` pada event yang berada dalam rentang timeline. Satu frame dihitung lambat jika UI atau raster melewati 16,67 ms, sesuai anggaran 60 Hz. Rekaman startup tidak masuk tabel.

| Pengukuran satu putaran | P10 sebelum | P11 sesudah |
|---|---:|---:|
| Frame terekam | 306 | 297 |
| Rata-rata UI (ms) | 3.119 | 3.496 |
| Rata-rata raster (ms) | 12.877 | 12.601 |
| Frame UI > 16,67 ms | 2 | 3 |
| Frame raster > 16,67 ms | 49 | 44 |
| Frame lambat UI atau raster | 50 | 46 |
| Proporsi frame lambat | 16.34% | 15.49% |

Pada putaran ini rata-rata UI meningkat, sementara rata-rata raster dan proporsi frame lambat turun sedikit. Hasil ini belum mendukung kesimpulan bahwa optimasi meningkatkan kelancaran UI secara konsisten. Microbenchmark mendukung pengurangan waktu fungsi pencarian; pengaruhnya pada frame aplikasi masih perlu pengukuran berulang pada perangkat fisik. Jumlah frame berbeda walaupun urutan aksi sama karena penjadwalan emulator.

![Timeline sebelum](../screenshots/before-timeline.png)

![Timeline sesudah](../screenshots/after-timeline.png)

Grafik di atas dirender dari event VM yang direkam, bukan screenshot antarmuka DevTools. Bagian bawah menampilkan rentang event bersarang pada frame UI terlama. Pada frame terpilih, rentang paint paling panjang; ini menunjukkan lokasi waktu terpakai pada frame tersebut, tetapi belum membuktikan penyebab lonjakan raster di seluruh skenario.

Data asli tersedia dalam [ringkasan JSON](evidence/profile/summary.json), [timeline sebelum](evidence/profile/before-timeline.json), [timeline sesudah](evidence/profile/after-timeline.json), [event frame sebelum](evidence/profile/before-frames.json), dan [event frame sesudah](evidence/profile/after-frames.json). Pemeriksaan lima navigasi tercatat pada [skenario sebelum](evidence/profile/before-scenario.json) dan [skenario sesudah](evidence/profile/after-scenario.json).

## Pemeriksaan memori

| Pengukuran setelah GC | P10 sebelum skenario | P10 akhir skenario | P11 sebelum skenario | P11 akhir skenario |
|---|---:|---:|---:|---:|
| Heap terpakai (byte) | 11113472 | 11137104 | 11129680 | 11150608 |
| TextEditingController aktif | 1 | 1 | 1 | 1 |
| ScrollController aktif | 2 | 2 | 2 | 2 |
| FocusNode aktif | 12 | 12 | 12 | 12 |

Jumlah ketiga jenis objek tetap pada akhir lima navigasi. Heap terpakai masih bertambah 23.632 byte pada P10 dan 20.928 byte pada P11. Satu skenario terbatas ini tidak membuktikan aplikasi bebas memory leak dan tidak menunjukkan pengurangan heap total setelah optimasi.

Heap snapshot tersimpan sebagai [P10 awal](evidence/profile/before-before.heapsnapshot), [P10 akhir](evidence/profile/before-after.heapsnapshot), [P11 awal](evidence/profile/after-before.heapsnapshot), dan [P11 akhir](evidence/profile/after-after.heapsnapshot). Allocation profile pada folder yang sama menyimpan jumlah objek yang digunakan dalam tabel.

## Reproduksi dan verifikasi

Jalankan masing-masing aplikasi dengan `flutter run --profile` pada emulator yang sama. Setelah VM URI tersedia, jalankan script dari root repository untuk label `before` pada P10 dan `after` pada P11:

```bash
python 11-week-11-performance-optimization/tool/record_emulator_profile.py --vm-uri VM_WEBSOCKET_URI --label before --output 11-week-11-performance-optimization/docs/evidence/profile
python 11-week-11-performance-optimization/tool/record_emulator_profile.py --vm-uri VM_WEBSOCKET_URI --label after --output 11-week-11-performance-optimization/docs/evidence/profile
python 11-week-11-performance-optimization/tool/summarize_emulator_profile.py
```

Script membutuhkan Python dengan `websocket-client` dan `matplotlib`, Android SDK adb, serta fixture dan orientasi layar yang sama. Build pada Windows ini memakai lokasi socket sementara Java `D:/new` melalui helper P8. Log build P11 tersimpan pada [android-profile-10inch.txt](evidence/android-profile-10inch.txt). Analisis bersih dan 59 unit/widget test lulus pada pemeriksaan terakhir.
