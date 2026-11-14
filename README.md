# JanganBoros

Tugas akhir mata kuliah Pemrograman Berbasis Platform, Informatika Universitas Negeri Padang, 2026.

Aplikasi Android offline untuk mencatat pemasukan dan pengeluaran, mengatur budget bulanan, melihat riwayat dan statistik, serta membuat laporan PDF. Database dienkripsi dan data tetap berada di perangkat.

## Persyaratan
- Flutter stable dan Dart yang sesuai dengan `pubspec.yaml`.
- Android SDK, emulator Android atau HP Android dengan API 23 ke atas.
- Izin Android untuk menampilkan notifikasi (fitur pengingat).

## Menyiapkan dan menjalankan

Jalankan perintah berikut dari folder proyek:

```shell
flutter pub get
flutter devices
flutter run -d ID_PERANGKAT_ANDROID
```

Jika hanya ada satu perangkat Android, `flutter run` dapat digunakan tanpa `-d`. Untuk menjalankan pemeriksaan:

```shell
flutter analyze
flutter test
```

## Paket utama
- `cupertino_icons`: ikon yang tersedia dari template Flutter.
- `flutter_localizations`: lokalisasi kontrol Flutter ke bahasa Indonesia.
- `sqflite_sqlcipher` dan `flutter_secure_storage`: database terenkripsi dan penyimpanan kunci.
- `provider`: state management.
- `flutter_local_notifications`, `workmanager`, dan `permission_handler`: pengingat lokal harian.
- `pdf`, `printing`, dan `file_picker`: pembuatan/pratinjau PDF dan pemilihan lokasi simpan.
- `fl_chart`: grafik statistik pengeluaran.
- `intl`: format Rupiah dan tanggal.

Versi paket terpasang tercatat di `pubspec.yaml` dan `pubspec.lock`. Minimum Android adalah API 23.

## Spesifikasi
- `specs/requirements.md`: kebutuhan aplikasi.
- `specs/design.md`: desain arsitektur dan database.
- `specs/tasks.md`: status implementasi dan pengujian.
