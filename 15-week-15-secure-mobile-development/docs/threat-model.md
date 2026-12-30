# Threat model P15

## Ruang lingkup

Aplikasi mencatat data lokal di SQLite, menyimpan preferensi non-sensitif, membaca artikel publik dari JSONPlaceholder, dan menyediakan chat Gemini serta monitoring Firebase yang opsional. Tidak ada backend privat, identitas pengguna server, atau JWT pada aplikasi ini.

| Aset | Ancaman | Kontrol awal | Risiko awal |
|---|---|---|---|
| Judul dan isi catatan | Pembacaan melalui perangkat, backup, atau tampilan | Sandbox aplikasi | Tinggi bila dipakai untuk data sensitif |
| API key AI | Bocor dari source, URL, tampilan, atau perangkat | Secure storage, input tersembunyi, header HTTPS | Tinggi untuk distribusi publik |
| Pertanyaan chat | Pengiriman data pribadi tanpa sengaja | Persetujuan dan peringatan | Sedang |
| Log error | Isi exception memuat input/identitas | Tidak ada log payload khusus | Sedang |
| Cache artikel | Modifikasi atau data basi | HTTPS dan repository lokal | Rendah untuk data publik latihan |
| Signing key dan artefak | Distribusi tidak sah atau kehilangan identitas rilis | Belum ada keystore produksi | Tinggi sebelum distribusi |
| Dependency | Perubahan rantai pasok atau API tidak kompatibel | Lockfile dan test | Sedang |

Pelaku yang dipertimbangkan adalah pihak dengan akses fisik ke perangkat, aplikasi lain yang mencoba membaca tampilan/backup, pengguna yang tidak sengaja memasukkan data pribadi, dan komponen dependency yang bermasalah. Tidak ada percobaan terhadap layanan pihak ketiga.

## Kontrol setelah hardening

Manifest menolak backup dan cleartext, XML memakai CA sistem, activity memakai `FLAG_SECURE`, error aplikasi direduksi, dan input chat melewati pemeriksaan pola sebelum repository. File secret lokal serta signing ditambahkan ke ignore. Key tetap disimpan melalui plugin secure storage.

Kontrol tersebut mengurangi permukaan yang ditinjau, tetapi tidak menghilangkan akses dari perangkat yang sudah dikuasai atau melindungi seluruh isi catatan saat aplikasi berjalan. Risiko tersebut tetap dicatat di risk register.
