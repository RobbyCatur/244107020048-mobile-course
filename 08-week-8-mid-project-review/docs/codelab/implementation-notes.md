# Kesesuaian dengan codelab

Sumber: [P8 Mid Project Review & Code Review](https://jti-polinema.github.io/flutter-codelab/08-minggu-8-mid-project-review-code-review/index.html). Teks instruksi disimpan di `instructions.txt`; isi blok `pre` disimpan dalam urutan halaman pada `source-blocks.json`.

P8 tidak menyediakan satu aplikasi baru untuk disalin. Contoh validasi judul dan template PR menggambarkan pola kerja. Validasi judul kosong sudah ada pada `AddNote` P7, sehingga perubahan review dipilih berdasarkan masalah aktual pada proyek tersebut.

## Penyesuaian yang diterapkan

- Instruksi awal membuat branch memakai `feat/notes-validation`, sedangkan tabel branching menyebut `feature/*`. Branch lokal memakai `feature/p8-mid-project-review` agar sesuai tujuan review yang dikerjakan.
- `develop` dibuat lokal dari HEAD awal karena belum ada. Tidak dilakukan pull/push karena instruksi pemilik repo melarang push; tidak ada branch remote develop yang tersedia pada daftar awal.
- Workflow contoh menganggap aplikasi ada di root. `.github/workflows/ci.yml` menambahkan `working-directory` ke aplikasi P7, `flutter pub get`, pemeriksaan formatter, serta permission baca. Langkah analyze dan test tetap ada. Workflow contoh asli tersimpan dalam `source-blocks.json`; workflow aktif tidak diklaim identik dengan contoh.
- `dart format --set-exit-if-changed .` sempat dicoba. Traversal direktori cache build lama gagal dengan `PathNotFoundException`; lihat `../evidence/format-applied.txt`. Pemeriksaan diarahkan ke `lib test` dan memakai `--output=none` supaya hanya memeriksa saat CI. Seluruh source Dart aplikasi dan tes berada pada dua direktori tersebut.
- `flutter pub get` menyegarkan konfigurasi package setelah SDK berubah. Enam dependency pendukung SDK/test pada lockfile ikut disesuaikan; batas dependency aplikasi pada pubspec tidak diubah. Flutter juga menambahkan pengecualian build/platform pada analysis options.
- Formatter SDK saat ini merapikan sejumlah file P7; daftar awal ada di `../evidence/format-source-applied.txt`. Perubahan format perlu dipisahkan dari dua patch perilaku pada saat commit/PR dibuat.
- Setelah formatter membungkus baris return panjang pada `RefreshPosts`, analyzer meminta kurung kurawal pada `if (offlineMode)`. Kurung kurawal ditambahkan tanpa mengubah perilaku; log sebelum koreksi tersimpan di `../evidence/analyze-after-format-lint.txt`. Analyze akhir bersih.
- Instruksi meminta satu PR besar dipecah. Tidak ada PR remote besar yang bisa dipecah dalam sesi ini. Sebagai persiapan, dua unit perbaikan dipisahkan menjadi patch dan draf PR masing-masing. Ini belum dihitung sebagai pemecahan PR nyata.
- Contoh prompt menyebut GoRouter, tetapi aplikasi P7 memakai Navigator named routes. Review mengikuti source aktual.

## Batas penyelesaian

Dokumentasi dan tes lokal tidak menggantikan review sejawat, approve, merge, atau pembandingan menyeluruh perilaku aplikasi. Pengujian alur utama pada HP kini tersedia, dengan rincian dan batas terpisah di checklist serta laporan perangkat. Tidak ada issue/PR palsu, screenshot perangkat buatan, atau persetujuan reviewer yang direkayasa.

## Percobaan Android lanjutan

HP terhubung dan build awal masih gagal pada loopback Java. Probe `Selector.open()` membedakan hasil lokasi sementara bawaan (gagal) dan `-Djdk.net.unixdomain.tmpdir=D:/new` (berhasil). Opsi tersebut diterapkan pada environment proses Flutter, kemudian APK debug berhasil dibangun dan dipasang. Script `../../tool/run-android.ps1` mengulang langkah ini tanpa mengubah environment global. Path relatif script tersebut dihitung dari direktori dokumen ini.

Flutter migrator menambahkan `android.builtInKotlin=false` dan `android.newDsl=false` pada gradle.properties aplikasi P7 agar proyek lama tetap dapat dipakai pada SDK sekarang. Kompilasi juga menampilkan kegagalan cache incremental Kotlin dengan source package di C: dan proyek di D:, tetapi proses akhirnya menghasilkan APK. Peringatan versi Gradle/AGP/Kotlin dicatat; versi build tool belum diubah.
