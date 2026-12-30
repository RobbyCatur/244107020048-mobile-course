# 244107020048-mobile-course

| Key | Value |
|------|-----------------------|
| Nama | Robby Catur Wicaksono |
| NIM | 244107020048 |
| Kelas | TI - 3H |
| Mata Kuliah | Pemrograman Mobile |

Repository ini berisi rencana dan dokumentasi pembelajaran **Pemrograman Mobile** selama **16 minggu**. Fokus utama perkuliahan menggunakan **Flutter & Dart** dengan pendekatan praktik langsung, mulai dari persiapan lingkungan kerja hingga pengembangan aplikasi mobile akhir (final project).

## Daftar Minggu (Kurikulum)

| Minggu | Topik | Folder |
|--------|-------|--------|
| 1 | Mobile Development Ecosystem & Flutter Refresh | [`01-week-1-mobile-development-ecosystem-flutter-refresh`](./01-week-1-mobile-development-ecosystem-flutter-refresh) |
| 2 | Declarative UI & Responsive Design | [`02-week-2-declarative-ui-responsive-design`](./02-week-2-declarative-ui-responsive-design) |
| 3 | Navigation & State Management | [`03-week-3-navigation-state-management`](./03-week-3-navigation-state-management) |
| 4 | Networking & REST API | [`04-week-4-networking-rest-api`](./04-week-4-networking-rest-api) |
| 5 | Local Storage & Offline-First | [`05-week-5-local-storage-offline-first`](./05-week-5-local-storage-offline-first) |
| 6 | Authentication, Security & FCM | [`06-week-6-authentication-security-fcm`](./06-week-6-authentication-security-fcm) |
| 7 | Clean Architecture | [`07-week-7-clean-architecture`](./07-week-7-clean-architecture) |
| 8 | Mid Project Review | [`08-week-8-mid-project-review`](./08-week-8-mid-project-review) |
| 9 | AI-Assisted Development | [`09-week-9-ai-assisted-development`](./09-week-9-ai-assisted-development) |
| 10 | AI Feature Integration | [`10-week-10-ai-feature-integration`](./10-week-10-ai-feature-integration) |
| 11 | Performance Optimization | [`11-week-11-performance-optimization`](./11-week-11-performance-optimization) |
| 12 | Testing & Quality Assurance | [`12-week-12-testing-quality-assurance`](./12-week-12-testing-quality-assurance) |
| 13 | CI/CD Automation | [`13-week-13-ci-cd-automation`](./13-week-13-ci-cd-automation) |
| 14 | Deployment & Monitoring | [`14-week-14-deployment-monitoring`](./14-week-14-deployment-monitoring) |
| 15 | Secure Mobile Development | [`15-week-15-secure-mobile-development`](./15-week-15-secure-mobile-development) |
| 16 | Final Project Expo | [`16-week-16-final-project-expo`](./16-week-16-final-project-expo) |

## Struktur Repository

Laporan praktikum yang tersedia mencakup P1-P5 dan P7-P15. P8 mereview aplikasi P7; review sejawat dan PR remote belum dilaksanakan. P6 dan P16 belum dikerjakan dalam sesi lanjutan ini. Hasil P7-P15 tersedia pada branch `feature/p8-mid-project-review`.

| Pertemuan | Laporan | Isi utama |
|---|---|---|
| P7 | [Clean Architecture](07-week-7-clean-architecture/week7_clean_notes/README.md) | Refactor aplikasi catatan; penulisan laporan diperbarui |
| P8 | [Mid Project Review](08-week-8-mid-project-review/README.md) | Audit Git, review AI terverifikasi, perbaikan alur hapus dan fake, draf issue/PR |
| P9 | [AI-Assisted Development](09-week-9-ai-assisted-development/README.md) | Search judul, empty state, log AI dan bukti test |
| P10 | [Integrasi Fitur AI](10-week-10-ai-feature-integration/README.md) | Chat stream, secure storage, fallback, pengujian mock |
| P11 | [Optimasi Performa](11-week-11-performance-optimization/README.md) | Indeks pencarian, select provider, microbenchmark dan profiling emulator |
| P12 | [Testing dan QA](12-week-12-testing-quality-assurance/README.md) | Unit/widget test, coverage, integration test |
| P13 | [CI/CD](13-week-13-ci-cd-automation/README.md) | Workflow format, analyze, test, APK/AAB |
| P14 | [Deployment dan Monitoring](14-week-14-deployment-monitoring/README.md) | Kandidat beta lokal, adapter Firebase, kolektor lokal |
| P15 | [Secure Mobile Development](15-week-15-secure-mobile-development/README.md) | Threat model, hardening Android, privasi, risk register |

Uji Gemini P10 berhasil pada emulator `10inch` menggunakan `gemini-3.5-flash-lite`. Uji Firebase dan distribusi belum dilakukan karena konfigurasi layanan tersebut belum tersedia. Pengujian ulang P7/P8 pada HP berhasil setelah lokasi socket sementara Java disesuaikan untuk proses build. P9 berhasil dibangun dan dijalankan pada emulator `10inch`; P10 dan P11 juga berhasil dijalankan dalam mode profile dengan penyesuaian proses yang sama. Integration test P12 lulus pada emulator tersebut. P13–P15 lulus analisis, unit/widget test, integration test, build APK/AAB release, dan uji alur utama release pada emulator yang sama. P15 juga menjalankan uji secure storage native serta pemeriksaan FLAG_SECURE. Workflow Actions, konfigurasi Firebase, signing produksi, dan distribusi eksternal masih menunggu tindak lanjut.

```
.
├── 01-week-1-.../          # Praktikum & catatan tiap minggu
├── ...
├── 16-week-16-.../
├── notes/                  # Catatan tambahan pembelajaran
│   ├── learning-journal/   # Jurnal harian / mingguan
│   ├── reflections/        # Refleksi pembelajaran
│   └── resources/          # Materi & referensi pendukung
└── README.md               # Dokumen ini
```

## Prasyarat Lingkungan

- Git ([git-scm.com](https://git-scm.com))
- Visual Studio Code + ekstensi Flutter/Dart
- Flutter SDK ([flutter.dev](https://docs.flutter.dev/get-started/install))
- Android Studio + Android SDK & emulator

Verifikasi instalasi:

```bash
flutter --version
flutter doctor
flutter devices
```
