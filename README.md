# JanganBoros

Tugas akhir mata kuliah Pemrograman Berbasis Platform, Informatika Universitas Negeri Padang, 2026.

Aplikasi Android offline untuk mencatat pemasukan dan pengeluaran, mengatur budget bulanan, melihat riwayat dan statistik, serta membuat laporan PDF. Database dienkripsi dan data tetap berada di perangkat.

## Persyaratan
- Flutter stable dan Dart yang sesuai dengan `pubspec.yaml`.
- Android SDK, emulator Android atau HP Android dengan API 24 ke atas.
- Izin Android untuk menampilkan notifikasi (fitur pengingat) dan kamera saat memindai struk.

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
- `google_mlkit_text_recognition`: pengenalan teks struk secara lokal di perangkat.
- `image_picker`: mengambil foto struk dari kamera atau memilih gambar dari galeri.

### Pemindaian struk
Fitur ini tersedia pada form jenis **Pengeluaran** melalui tombol **Scan Struk**. Pilih **Kamera** untuk memotret struk atau **Galeri** untuk memilih foto. Android dapat meminta izin kamera; jika izin ditolak, pengguna tetap dapat memakai galeri atau mengisi nominal secara manual.

OCR dijalankan oleh Google ML Kit secara lokal di perangkat. Foto hanya digunakan sementara, diproses untuk mencari nominal total, lalu dihapus. Foto tidak dikirim ke server, tidak disimpan ke database, dan tidak disimpan ke galeri. Hasil scan hanya mengisi kolom nominal setelah pengguna meninjau hasil; transaksi tetap tersimpan hanya saat tombol Simpan ditekan.

Pada screenshot digital tanpa label total, aplikasi juga mencoba membaca satu nominal pengeluaran yang ditulis eksplisit dengan tanda minus dan `Rp` (contoh: `-Rp9.000`). Jika ada beberapa nominal seperti itu atau nominalnya ambigu, aplikasi meminta pengguna mengisi manual. Aturan ini generik dan tidak mengenali format khusus penyedia e-wallet.

Versi paket terpasang tercatat di `pubspec.yaml` dan `pubspec.lock`. Minimum Android adalah API 24.

## Spesifikasi
- `specs/requirements_v2.md`: kebutuhan aplikasi revisi 2.
- `specs/design_v2.md`: desain arsitektur dan database revisi 2.
- `specs/tasks_v2.md`: status implementasi dan pengujian revisi 2.
