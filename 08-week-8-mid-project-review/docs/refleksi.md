# Refleksi review

## LGTM dan approve yang bertanggung jawab

Persetujuan tanpa membaca perubahan atau menjalankan tes dapat melewatkan kegagalan yang tidak tampak pada alur berhasil. Pada P7, tombol hapus sudah memanggil notifier, tetapi hasil failure tidak sampai ke pengguna. Review yang bertanggung jawab memeriksa kontrak operasi, alur error, dan bukti tes sebelum memberi approve. Pengerjaan ini belum memperoleh approve sejawat.

## Kapan request changes diperlukan?

Jika perubahan membuat data hilang, menutupi kegagalan, atau tesnya memberi hasil yang menyesatkan, reviewer dapat meminta perbaikan sebelum merge. Pemilihan nama metode atau lokasi wiring yang masih memenuhi aturan proyek lebih sesuai sebagai saran jika tidak ada dampak yang terbukti. Keputusan perlu disertai observasi, dampak, dan usulan yang dapat dijalankan.

## Saran AI yang tidak diterapkan

Usulan memindahkan semua wiring repository dari presentation tidak diterapkan pada P8. Pada P7, provider memang menjadi titik penyusunan dependensi, sedangkan domain memakai interface dan tidak mengimpor implementasi data. Pemindahan lokasi wiring boleh dilakukan dalam refactor tersendiri, tetapi bukti yang ada tidak menunjukkan bahwa langkah tersebut diperlukan untuk memperbaiki alur hapus.

## Perubahan konkret setelah review

Setelah review AI awal, callback hapus diperbaiki agar menampilkan kegagalan. Repository tiruan juga diperbaiki sehingga hasil tes dapat membedakan hapus berhasil dan gagal. Lima kegagalan regresi sebelum perbaikan menjadi lulus sesudahnya. Ini tindak lanjut review AI lokal; belum ada perubahan yang boleh diklaim sebagai hasil review sejawat. Bagian tersebut akan diisi setelah reviewer manusia benar-benar memberi komentar.
