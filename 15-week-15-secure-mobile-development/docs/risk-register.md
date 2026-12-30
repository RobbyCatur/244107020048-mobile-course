# Risk register P15

Keputusan di bawah merupakan penilaian teknis untuk aplikasi latihan lokal dengan data contoh. Keputusan ini belum merupakan persetujuan pemilik layanan untuk distribusi atau penyimpanan data sensitif.

| Risiko sisa | Kemungkinan / dampak | Keputusan teknis | Tindakan berikutnya |
|---|---|---|---|
| Catatan tersimpan pada SQLite tanpa enkripsi aplikasi | Sedang / tinggi untuk data sensitif | Diterima sementara hanya untuk data contoh lokal | Tentukan klasifikasi data dan kebutuhan storage sebelum penggunaan nyata |
| Key Gemini dipakai langsung oleh klien | Sedang / tinggi | Jangan distribusikan key bersama; konfigurasi lokal saja | Backend perantara, pembatasan key, kuota server |
| Pemeriksaan pola tidak mengenali seluruh PII | Sedang / sedang | Pertahankan peringatan dan persetujuan; jangan klaim sanitasi lengkap | Tinjau alur data dan kebutuhan pemrosesan sebelum layanan aktif |
| Batas chat hanya per sesi dan dapat diulang | Tinggi / sedang | Diterima untuk demonstrasi lokal | Terapkan rate limit dan kuota pada backend |
| Pinning belum aktif | Sedang / sedang | Pakai validasi TLS sistem; hindari pinning domain pihak ketiga | Sediakan backend, CA, backup pin, dan rencana rotasi milik sendiri |
| Signing produksi belum tersedia | Tinggi / tinggi sebelum distribusi | Kandidat lokal memakai debug key; tahan distribusi | Siapkan keystore produksi dan proses signing terbatas |
| Telemetry cloud belum diuji | Tinggi / sedang | Mode lokal default | Hubungkan akun uji, verifikasi event dan error pada dashboard |
| Paket memiliki versi lebih baru | Belum dinilai / bergantung paket | Tidak menyimpulkan kerentanan dari umur versi | Tinjau changelog, sumber paket, dan advisori sebelum upgrade |

## Rencana satu sprint

Build dan uji emulator menjadi dasar verifikasi awal. Dalam satu sprint berikutnya: tentukan klasifikasi serta perlindungan catatan (hari 1), siapkan rancangan backend AI dan batas kuota (hari 2-3), konfigurasi Firebase serta signing pada akun uji (hari 4), lalu uji retensi, backup, jaringan negatif, log, dan regresi pada kandidat bertanda tangan (hari 5). Bukti yang diharapkan adalah hasil test, konfigurasi yang ditinjau, hash kandidat, serta event/error uji pada dashboard.

Untuk skenario aplikasi catatan kampus, tiga aset paling penting adalah isi catatan akademik, key layanan, dan signing key. Dua kontrol wajib sebelum distribusi adalah perlindungan data sesuai klasifikasinya dan pemisahan secret layanan dari aplikasi klien. Risiko yang diterima sementara pada latihan adalah data contoh pada SQLite biasa dan pembatasan request per sesi. Keduanya harus ditinjau ulang saat aplikasi dipakai pengguna lain.

Penambahan backend dan perlindungan storage menambah pekerjaan konfigurasi serta pengujian. Penundaan distribusi dipilih agar jadwal tidak dibayar dengan penggunaan key bersama atau klaim keamanan yang belum diuji.
