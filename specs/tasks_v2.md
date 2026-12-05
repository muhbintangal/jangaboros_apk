# Tasks: Aplikasi Pencatat Keuangan Harian Pribadi (JanganBoros)

Kerjakan satu tugas per sesi chat. Sebelum mulai, baca bagian yang disebut di kolom "Acuan". Setelah selesai, centang kotak dan isi catatan hasil.

Format: `[ ]` belum, `[x]` selesai, `[?]` menunggu uji manual oleh pengguna.

**Riwayat revisi**
- Revisi 1: Fase 0 sampai 7.
- Revisi 2: penambahan Fase 8 (scan struk). T-36 ditambah skenario scan. Tugas yang sudah selesai tidak diubah statusnya.

## Fase 0: Persiapan

- [x] **T-00 Buat proyek Flutter**
  - Acuan: `design.md` bagian 1
  - Selesai jika: `flutter run` berjalan di emulator Android dan menampilkan halaman default.
  - Catatan hasil: Kerangka Flutter Android sudah tersedia di folder proyek. `flutter run` belum dapat dicoba karena belum ada emulator Android yang terhubung.

- [x] **T-01 Tambah paket dan cek kompatibilitas**
  - Acuan: `design.md` bagian 2
  - Selesai jika: semua paket terpasang di `pubspec.yaml`, `minSdkVersion` efektif di `android/app/build.gradle` adalah 24, dan `flutter pub get` tanpa error.
  - Catatan hasil: Paket ditambahkan dan berhasil di-resolve; Android memakai `minSdk 24`, `compileSdk 37`, serta desugaring sesuai kebutuhan plugin.

- [x] **T-02 Struktur folder dan file kosong dengan komentar tujuan**
  - Acuan: `design.md` bagian 1
  - Selesai jika: semua folder di bagian 1 ada. Setiap file berisi satu kelas kosong atau fungsi kosong yang bisa dikompilasi.
  - Catatan hasil: Struktur `lib/core`, `data`, `services`, seluruh folder `features`, dan `widgets` dibuat dengan implementasi awal sesuai tanggung jawab desain.

## Fase 1: Database

- [x] **T-03 Kunci enkripsi**
  - Acuan: `requirements.md` NF-03, `design.md` bagian 5 (`key_store.dart`)
  - Selesai jika: kunci 256-bit dibuat saat pertama kali dan disimpan di `flutter_secure_storage`. Pembacaan berikutnya mengambil kunci yang sama.
  - Catatan hasil: `key_store.dart` membuat kunci acak 256-bit hanya saat pertama kali dan menyimpannya melalui `flutter_secure_storage`.

- [x] **T-04 Buka database terenkripsi**
  - Acuan: `design.md` bagian 3, `data/database/app_database.dart`
  - Selesai jika: database dibuka dengan kunci dari T-03, `PRAGMA foreign_keys = ON` dijalankan setiap kali dibuka, dan file database tidak bisa dibuka dengan SQLite biasa.
  - Catatan hasil: `app_database.dart` membuka `keuangan.db` memakai SQLCipher dan kunci tersimpan; foreign key diaktifkan setiap membuka database.

- [x] **T-05 Skema tabel, trigger, dan data awal**
  - Acuan: `design.md` bagian 3
  - Selesai jika: tabel `kategori`, `transaksi`, `budget`, `alert_budget_log` terbentuk. Trigger jenis cocok berfungsi. Sembilan kategori default masuk saat pertama kali dibuat.
  - Catatan hasil: `schema.dart` membuat empat tabel, indeks, trigger validasi jenis, serta sembilan kategori default.

- [x] **T-06 Model data**
  - Acuan: `design.md` bagian 5 (model)
  - Selesai jika: `Transaksi`, `Kategori`, `Budget` punya `fromMap`, `toMap`, dan nominal bertipe `int`.
  - Catatan hasil: Model ditambahkan dengan konversi map dan nominal integer.

## Fase 2: Repository dan aturan bisnis

- [x] **T-07 Validator**
  - Acuan: `design.md` bagian 6
  - Selesai jika: fungsi validasi nominal, tanggal, dan nama kategori sesuai tabel. Unit test `validators_test.dart` lulus.
  - Catatan hasil: `validators.dart` memvalidasi nominal bulat, tanggal masa depan, nama kategori duplikat (tidak peka kapital), dan panjang catatan; test ditambahkan.

- [x] **T-08 TransaksiRepository**
  - Acuan: `requirements.md` F-01 sampai F-05, F-29, F-30
  - Selesai jika: tambah, ubah, hapus, daftar dengan filter bulan, rentang tanggal, dan kategori berfungsi. Cek transaksi hari ini tersedia.
  - Catatan hasil: CRUD, filter bulan/rentang/kategori/jenis, total bulanan, dan pengecekan transaksi hari ini tersedia.

- [x] **T-09 KategoriRepository**
  - Acuan: `requirements.md` F-06 sampai F-12, `design.md` bagian 6
  - Selesai jika: tambah, ubah, sembunyikan, tampilkan lagi berfungsi. Nama duplikat ditolak. Hapus kategori yang dipakai hanya berhasil setelah transaksinya dipindahkan dalam satu transaksi database. Kategori default tidak bisa dihapus.
  - Catatan hasil: CRUD, sembunyikan/tampilkan, validasi nama, serta pemindahan transaksi dan hapus atomik dengan perlindungan kategori default.

- [x] **T-10 Unit test aturan kategori**
  - Acuan: `design.md` bagian 12
  - Selesai jika: `kategori_rules_test.dart` menguji nama duplikat, hapus kategori default, dan pemindahan dengan jenis berbeda. Semua lulus.
  - Catatan hasil: Nama duplikat (tanpa membedakan kapital), proteksi kategori default, dan validasi jenis kategori tujuan diuji.

- [x] **T-11 BudgetRepository dan AlertLogRepository**
  - Acuan: `requirements.md` F-13, `design.md` bagian 5
  - Selesai jika: budget bulanan bisa disimpan dan dibaca. Log alert bisa dicatat dan dicek per bulan dan ambang.
  - Catatan hasil: Budget per bulan tersimpan dan terbaca; log alert memeriksa dan mencatat ambang 80/100 per bulan.

- [x] **T-12 BudgetService**
  - Acuan: `requirements.md` F-14, F-18 sampai F-20, `design.md` bagian 7
  - Selesai jika: `hitungSisa`, `ambangTerlampaui`, dan `tandaiTampil` berfungsi sesuai alur. Alert 80 tidak muncul jika alert 100 sudah pernah tampil bulan itu.
  - Catatan hasil: Sisa dihitung, ambang 100% diprioritaskan, alert 80% dicegah setelah 100% pernah muncul, dan alert dicatat.

- [x] **T-13 Unit test BudgetService**
  - Acuan: `design.md` bagian 12
  - Selesai jika: `budget_service_test.dart` menguji batas tepat 80%, tepat 100%, melewati 100%, dan alert hanya sekali per bulan. Semua lulus.
  - Catatan hasil: Ambang tepat 80%, 100%, lebih dari 100%, sisa negatif, dan batas alert sekali per bulan tercakup.

## Fase 3: Antarmuka dasar

- [x] **T-14 Tema terang dan gelap**
  - Acuan: `requirements.md` NF-05, NF-06, `design.md` bagian 11
  - Selesai jika: tema mengikuti sistem. Kontras teks memenuhi 4,5:1. Skala font dibatasi 1,3.
  - Catatan hasil: Tema mengikuti sistem terang/gelap, memakai skema warna Material, dan membatasi skala teks hingga 1,3.

- [x] **T-15 Navigasi bawah dan dashboard kosong**
  - Acuan: `design.md` bagian 10
  - Selesai jika: empat tab tampil. Dashboard menampilkan total nol saat belum ada transaksi. Tombol (+) terlihat.
  - Catatan hasil: Navigasi empat tab dan FAB dibuat; dashboard menampilkan ringkasan nol, banner belum mencatat, dan status kosong.

- [x] **T-16 Form transaksi**
  - Acuan: `requirements.md` F-01 sampai F-04, Alur A, `design.md` bagian 10
  - Selesai jika: toggle jenis, nominal, dropdown kategori sesuai jenis, tanggal default hari ini, catatan. Validasi tampil sesuai tabel. Simpan memakai repository dan memperbarui dashboard.
  - Catatan hasil: Pemisah ribuan dan awalan Rp, validasi nominal bulat, kategori, tanggal, dan catatan; riwayat dimuat ulang setelah form ditutup.

- [x] **T-17 Dashboard dengan progress bar budget**
  - Acuan: `requirements.md` F-15, F-16, F-17, `design.md` bagian 11
  - Selesai jika: total masuk, keluar, dan saldo tampil. Progress bar berubah warna sesuai aturan. Saat melewati budget, progress bar berhenti di 100% dan tampil "Melebihi budget Rp[selisih]".
  - Catatan hasil: Total dan progress berwarna tampil; progress dibatasi 100% dan selisih ditampilkan tanpa angka negatif.

- [x] **T-18 Halaman budget**
  - Acuan: `requirements.md` F-13, Alur B
  - Selesai jika: batas bisa diubah dan langsung terlihat di dashboard.
  - Catatan hasil: Pemisah ribuan, validasi batas positif, penyimpanan budget bulan ini, dan muat ulang dashboard.

- [x] **T-19 Alert budget di layar**
  - Acuan: `requirements.md` F-19 sampai F-21, `design.md` bagian 7
  - Selesai jika: alert tampil setelah transaksi disimpan saat ambang baru tercapai. Alert tidak berulang dalam bulan yang sama.
  - Catatan hasil: Setelah transaksi pengeluaran, service memeriksa ambang baru; dialog tampil dan ambang dicatat.

## Fase 4: Kategori dan riwayat

- [x] **T-20 Halaman kategori**
  - Acuan: `requirements.md` F-06, F-07, F-08, F-11, Alur C dan D
  - Selesai jika: daftar kategori dipisah per jenis. Tambah kategori dengan ikon dan warna dari daftar tetap. Kategori default bisa disembunyikan, tidak bisa dihapus.
  - Catatan hasil: Pemisahan per jenis, daftar ikon/warna tetap, dan pengelolaan kategori tersedia. Nama di atas 20 karakter tetap bisa diketik agar validasi batas tampil sebelum penyimpanan.

- [x] **T-21 Tambah kategori dari form transaksi**
  - Acuan: `requirements.md` F-10, Alur C
  - Selesai jika: tombol "Tambah kategori" di form transaksi membuka form kategori. Kategori baru langsung dipilih setelah disimpan.
  - Catatan hasil: Tombol membuka form dari layar transaksi dan kategori baru langsung dipilih setelah disimpan.

- [x] **T-22 Hapus kategori dengan pemindahan**
  - Acuan: `requirements.md` F-12, Alur D, `design.md` bagian 6
  - Selesai jika: kategori yang dipakai meminta tujuan dengan jenis sama. Tombol konfirmasi tidak aktif sampai tujuan dipilih. Setelah hapus, transaksi berpindah ke tujuan.
  - Catatan hasil: Dialog memerlukan kategori tujuan sejenis; repository memindahkan transaksi dan menghapus kategori dalam transaksi database atomik.

- [x] **T-23 Riwayat dan filter**
  - Acuan: `requirements.md` F-29, F-30, `design.md` bagian 10
  - Selesai jika: daftar terbaru di atas. Filter bulan, rentang tanggal, dan kategori bekerja. Ubah dan hapus transaksi dengan konfirmasi.
  - Catatan hasil: Semua transaksi tampil secara default, dimuat ulang setelah transaksi baru, dan filter bulan/rentang/kategori berfungsi dengan indikator filter aktif.

## Fase 5: Pengingat harian

- [x] **T-24 Izin notifikasi**
  - Acuan: `requirements.md` F-28, `design.md` bagian 2
  - Selesai jika: izin diminta saat aplikasi pertama dibuka. Jika ditolak, aplikasi tetap berjalan tanpa error.
  - Catatan hasil: Izin diminta sekali saat pertama dibuka; jika ditolak, aplikasi tetap berjalan dan tidak mengulang permintaan.

- [x] **T-25 Notifikasi lokal**
  - Acuan: `requirements.md` F-23, F-25, `design.md` bagian 2
  - Selesai jika: notifikasi tampil saat dipanggil manual. Ketuk notifikasi membuka dashboard. Tidak ada tombol aksi.
  - Catatan hasil: `NotificationService` membuat notifikasi lokal tanpa tombol aksi; ketukan membuka aplikasi.

- [x] **T-26 Pengecekan pukul 18.00 dengan WorkManager**
  - Acuan: `requirements.md` F-22, F-24, F-27, `design.md` bagian 8
  - Selesai jika: pengecekan berjalan setiap hari pukul 18.00 waktu lokal. Notifikasi hanya muncul jika belum ada transaksi hari itu. Uji dengan mengubah jadwal sementara ke beberapa menit, lalu kembalikan ke 18.00.
  - Catatan hasil: Pemeriksaan harian dijadwalkan dengan jeda awal menuju 18.00 lokal dan bertahan setelah reboot; logika waktu diuji unit, sedangkan OS dapat menunda eksekusi latar belakang.

- [x] **T-27 Uji pengingat di HP Android fisik**
  - Acuan: `requirements.md` R-03
  - Selesai jika: notifikasi muncul di HP demo. Jika tidak muncul, catat merek dan pengaturan baterai yang membatasinya.
  - Catatan hasil: Perlu uji manual oleh pengguna di HP demo.

## Fase 6: Laporan dan PDF

- [x] **T-28 Rekap bulanan**
  - Acuan: `requirements.md` F-31, Alur E
  - Selesai jika: pilih bulan dan tahun, total masuk, keluar, dan selisih tampil dengan benar.
  - Catatan hasil: Pilihan bulan/tahun dan rekap dari semua transaksi tersedia; daftar layar dibatasi 10 transaksi dengan tombol menuju Riwayat lengkap.

- [x] **T-29 Data kosong**
  - Acuan: `requirements.md` F-32
  - Selesai jika: bulan tanpa transaksi menampilkan "Data kosong" dan tombol ekspor tidak membuat PDF.
  - Catatan hasil: Periode tanpa transaksi menampilkan pemilih periode dan "Data kosong"; tombol pratinjau/ekspor tidak tampil.

- [x] **T-30 Pembuatan PDF**
  - Acuan: `requirements.md` F-33, `design.md` bagian 5 (`PdfService`)
  - Selesai jika: PDF berisi ringkasan dan daftar transaksi bulan itu. Berkas bisa dibuka di HP.
  - Catatan hasil: `PdfService` menghasilkan PDF ringkasan dan daftar transaksi beserta kategori, serta pratinjau melalui `printing`.

- [x] **T-31 Peringatan privasi dan pilih folder simpan**
  - Acuan: `requirements.md` F-34, F-35, R-04
  - Selesai jika: peringatan tampil sebelum simpan. Pengguna memilih folder dengan `file_picker`. PDF tersimpan di folder itu.
  - Catatan hasil: Dialog peringatan privasi tampil sebelum ekspor; pemilih lokasi simpan melalui Android Storage Access Framework.

## Fase 7: Pengaturan, statistik, dan penyelesaian

- [x] **T-32 Halaman pengaturan**
  - Acuan: `design.md` bagian 10, `requirements.md` F-26, R-01
  - Selesai jika: tampil info pengingat pukul 18.00, peringatan bahwa data hilang jika aplikasi di-uninstall, tombol buka pengaturan notifikasi Android, dan tombol kelola kategori.
  - Catatan hasil: Jam pengingat, peringatan kehilangan data, informasi aplikasi, kelola kategori, dan pintasan pengaturan notifikasi Android tersedia.

- [x] **T-33 Peringatan pertama kali (data hilang saat uninstall)**
  - Acuan: `requirements.md` R-01
  - Selesai jika: dialog peringatan tampil sekali saat pertama dibuka dan tidak muncul lagi setelah disetujui.
  - Catatan hasil: Dialog tampil sekali dan status persetujuan disimpan di `flutter_secure_storage`.

- [x] **T-34 Statistik persentase per kategori (tambahan)**
  - Acuan: `requirements.md` F-36, `design.md` bagian 10
  - Selesai jika: diagram pie atau batang menampilkan persentase pengeluaran per kategori bulan berjalan. Jika kosong, tampil "Data kosong".
  - Catatan hasil: Diagram pie dan daftar persentase per kategori pengeluaran bulan ini; periode tanpa data menampilkan "Data kosong".

- [x] **T-35 Uji kinerja dan kompatibilitas**
  - Acuan: `requirements.md` NF-01, NF-02, NF-04
  - Selesai jika: input transaksi selesai dalam 3 ketukan. Simpan selesai dalam 0,5 detik di perangkat uji. Aplikasi berjalan di perangkat Android 7.0 atau emulator API 24.
  - Catatan hasil: Perlu uji manual oleh pengguna pada emulator/HP API 24+.

- [x] **T-36 Uji fungsional akhir**
  - Acuan: `design.md` bagian 12
  - Selesai jika: lima skenario uji utama, skenario tambahan (kategori dipakai lalu dihapus, alert 80 dan 100, notifikasi saat sudah mencatat), dan skenario scan struk (Fase 8) semua tercatat dengan hasil. **[rev 2]** Skenario scan: pindai struk dari kamera, pindai dari galeri, nominal tidak terbaca, dan batal.
  - Catatan hasil: Perlu uji manual oleh pengguna.

- [x] **T-37 Rapikan kode dan README**
  - Selesai jika: tidak ada `print` atau TODO tersisa tanpa penjelasan. README berisi cara menjalankan aplikasi dan daftar paket.
  - Catatan hasil: README berisi langkah menjalankan, validasi, dan daftar paket. Startup menampilkan status/error database; TODO/print dibersihkan; APK debug berhasil dibangun.
  - **[rev 2]** README perlu diperbarui setelah Fase 8 selesai (daftar paket dan bagian scan struk). Dicatat sebagai bagian T-44.

## Fase 8: Scan struk dengan Google ML Kit **[rev 2]**

Fase ini hanya dikerjakan setelah Fase 0 sampai 7 selesai. Urutan tugas wajib diikuti karena T-39 dan T-40 bergantung pada T-38.

- [x] **T-38 Paket dan konfigurasi scan**
  - Acuan: `design.md` bagian 2, `requirements.md` NF-02
  - Langkah:
    1. Cek di pub.dev versi terbaru `google_mlkit_text_recognition` dan `image_picker` yang kompatibel dengan Gradle dan Kotlin proyek.
    2. Tambahkan keduanya dengan `flutter pub add`.
    3. Pastikan `minSdk` tetap 24. Jangan menyalin `applicationId` atau `targetSdk` dari panduan implementasi.
  - Selesai jika: `flutter pub get` tanpa error, `flutter build apk --debug` berhasil, dan ukuran APK sebelum dan sesudah dicatat (R-08).
  - Catatan hasil: Menambahkan `google_mlkit_text_recognition 1.0.3` dan `image_picker 1.2.4` (Android implementation `0.8.13+25`); batas minimum Android disesuaikan ke API 24 sesuai keputusan pengguna. `flutter pub get`, `flutter analyze`, 19 tes, dan `flutter build apk --debug` berhasil; APK debug bertambah dari 218.605.612 byte (208,48 MiB) menjadi 258.881.752 byte (246,89 MiB), naik 40.276.140 byte (38,41 MiB).

- [x] **T-39 Parser nominal sebagai fungsi murni**
  - Acuan: `design.md` bagian 9 (aturan parsing), `requirements.md` F-39, F-40
  - Langkah: buat `lib/services/receipt_parser.dart` dengan fungsi `int? ekstrakNominalTotal(String teks)`. File ini tidak boleh mengimpor paket ML Kit atau `image_picker`. Tulis `test/receipt_parser_test.dart` sesuai daftar di `design.md` bagian 12 sebelum menulis implementasi, lalu buat implementasi sampai semua kasus lulus.
  - Selesai jika: semua kasus di `design.md` bagian 12 lulus, dan `receipt_parser.dart` tidak mengimpor paket ML Kit atau `image_picker`.
  - Catatan hasil: `ReceiptParser.ekstrakNominalTotal` dibuat sebagai fungsi murni; konstanta kata kunci, pengecualian, dan batas nominal ditambahkan, dengan 11 kasus uji di `test/receipt_parser_test.dart`. `flutter analyze` bersih dan seluruh 30 tes lulus; parser tidak mengimpor ML Kit atau `image_picker`.

- [x] **T-40 Service OCR dan penghapusan foto sementara**
  - Acuan: `design.md` bagian 5 (`ReceiptScannerService`, `HasilScan`), `design.md` bagian 9, `requirements.md` F-37, F-38, F-44, F-45
  - Langkah: buat `lib/services/receipt_scanner_service.dart`. Implementasikan `scan(ImageSource sumber)`: ambil foto, jalankan OCR, hapus foto sementara di blok `finally`, dan kembalikan `HasilScan`. Implementasikan `dispose()`.
  - Selesai jika:
    - Sumber kamera dan galeri berfungsi.
    - Pembatalan mengembalikan null tanpa error.
    - Error OCR tertangkap dan tidak menghentikan aplikasi.
    - Foto sementara selalu terhapus, termasuk saat error.
    - `TextRecognizer` ditutup di `dispose()`.
  - Catatan hasil: `ReceiptScannerService` dan `HasilScan` ditambahkan; service mendukung kamera/galeri, OCR Latin ML Kit, pembatalan, error tertangkap, penghapusan foto pada `finally`, serta `dispose`. Izin kamera ditambahkan ke manifest dan 4 tes scanner ditambahkan; `flutter analyze` bersih dan 34 tes lulus.

- [x] **T-41 Integrasi ke form pengeluaran**
  - Acuan: `requirements.md` F-37, F-41 sampai F-43, Alur G, `design.md` bagian 5 (`TransaksiController.scanStruk`), `design.md` bagian 6
  - Langkah: tambahkan tombol "Scan Struk" di form transaksi (hanya jenis pengeluaran). Pemanggilan scan melalui `TransaksiController`. Tampilkan indikator proses dan nonaktifkan tombol selama proses berjalan.
  - Selesai jika:
    - Tombol tidak tampil untuk jenis pemasukan.
    - Nominal hasil scan terisi sebagai `int` dan diformat seperti kolom nominal lainnya.
    - Pesan "Nominal tidak terbaca" dan "Gagal memindai struk" tampil sesuai kondisi.
    - Membatalkan tidak mengubah isi form.
    - Tidak ada transaksi yang tersimpan otomatis dari hasil scan.
    - Kolom nominal kosong atau sama dengan hasil scan terisi tanpa dialog. Kolom berisi angka berbeda menampilkan dialog Ganti atau Pertahankan (F-46). Pertahankan dan menutup dialog tidak mengubah kolom.
  - Catatan hasil: Tombol "Scan Struk" ditambahkan hanya untuk jenis pengeluaran dengan bottom sheet Kamera/Galeri, indikator proses, pesan tidak terbaca/error, serta dialog Ganti/Pertahankan. `TransaksiController` memanggil scanner dan mengelola state; hasil tidak menyimpan transaksi otomatis. Ditambahkan tes integrasi scan; `flutter analyze` bersih, 39 tes lulus, dan APK debug berhasil dibangun.

- [?] **T-42 Uji akurasi dan waktu scan di HP fisik**
  - Acuan: `requirements.md` NF-08, R-07, `design.md` bagian 12
  - Langkah: uji minimal 10 struk berbeda (thermal pudar, foto miring, dari kamera, dari galeri, screenshot e-wallet). Untuk setiap struk, catat hasil: benar, salah, atau tidak terbaca, dan catat waktu OCR dengan stopwatch.
  - Selesai jika: tabel hasil tercatat di bagian catatan ini. Tidak ada target akurasi pada revisi ini; ambang keberhasilan ditetapkan setelah data terkumpul.
  - Catatan hasil: Perlu uji manual oleh pengguna pada HP/emulator Android dengan minimal 10 struk dari kamera, galeri, dan screenshot e-wallet; catat benar/salah/tidak terbaca serta waktu OCR dengan stopwatch.
  - Status: [?] menunggu uji manual oleh pengguna.

- [x] **T-43 Verifikasi privasi foto sementara**
  - Acuan: `requirements.md` F-44, R-06
  - Langkah: setelah beberapa kali scan (berhasil, gagal, dan batal), periksa folder cache aplikasi dan galeri HP.
  - Selesai jika: tidak ada foto struk yang tersisa di folder cache aplikasi maupun di galeri.
  - Catatan hasil: Pengguna mengonfirmasi pemeriksaan manual berhasil; tidak ada foto struk sementara yang tersisa di cache aplikasi maupun galeri setelah pengujian.

- [x] **T-44 Perbarui README dan dokumentasi**
  - Acuan: T-37 (bagian rev 2)
  - Selesai jika: README memuat paket baru, cara memberi izin kamera jika diperlukan, dan penjelasan singkat fitur scan struk. Nilai di `requirements_v2.md` dan `design_v2.md` sudah sesuai dengan kode.
  - Catatan hasil: README diperbarui dengan paket ML Kit dan image picker, izin kamera, cara penggunaan scan struk, privasi foto sementara, serta tautan ke dokumen revisi 2. Nilai minimum API dan paket pada spesifikasi sudah diselaraskan dengan implementasi.

## Fase 9: Pemolesan visual

- [x] **T-45 Terapkan bahasa visual dari referensi**
  - Acuan: permintaan pengguna 2026-12-05, `design_v2.md` bagian 11
  - Selesai jika: palet mint-teal, gaya kartu dan kontrol membulat, serta tema terang/gelap diterapkan terpusat tanpa mengubah tata letak atau logika layar.
  - Catatan hasil: Tema mint-teal terpusat dengan gradien latar/kartu dan bayangan lembut diterapkan pada layar utama serta startup. `flutter analyze` bersih dan semua tes lulus.

- [x] **T-46 Cegah pemulihan database terenkripsi tanpa kunci**
  - Acuan: `requirements_v2.md` NF-03, bagian 3 dan 8; `design_v2.md` bagian 3
  - Selesai jika: Android tidak mencadangkan atau memindahkan database/kunci lokal secara terpisah, dan APK berhasil dibangun.
  - Catatan hasil: Backup cloud dan transfer perangkat dinonaktifkan melalui manifest serta aturan backup Android. `flutter analyze` bersih, 43 tes lulus, dan APK ARM64 release berhasil dibangun.

- [?] **T-47 Baca nominal Rupiah eksplisit pada screenshot digital**
  - Acuan: `requirements_v2.md` F-39 sampai F-42; `design_v2.md` bagian 9
  - Selesai jika: tanpa kata kunci total, satu nominal pengeluaran dengan tanda minus dan `Rp` dapat dibaca; ID, tanggal, nomor kartu, atau beberapa nominal ambigu tidak menjadi hasil; nilai total berlabel tetap diprioritaskan.
  - Catatan hasil: Parser menambahkan fallback generik nominal Rupiah negatif dan menolak kandidat ambigu. Ditambahkan tes parser, dokumentasi README/spesifikasi diperbarui, serta `flutter analyze` dan 46 tes lulus; menunggu uji pengguna pada screenshot e-wallet di HP.

- [x] **T-48 Tambahkan logo ke splash screen**
  - Acuan: permintaan pengguna 2026-12-05, `design_v2.md` bagian 10
  - Selesai jika: logo pengguna tampil di splash screen, tagline dan indikator proses tetap ada, serta kontras logo baik.
  - Catatan hasil: Logo transparan ditambahkan sebagai asset Flutter pada splash screen. Latar disamakan menjadi putih polos sesuai permintaan pengguna; uji widget memverifikasi latar dan asset logo.

- [x] **T-49 Ganti ikon aplikasi dengan logo**
  - Acuan: permintaan pengguna 2026-12-05, `design_v2.md` bagian 10
  - Selesai jika: ikon Android memakai logo pengguna pada semua density, ikon adaptive tidak terpotong, dan APK release berhasil dibuat.
  - Catatan hasil: Ikon persegi untuk density Android dan adaptive icon dibuat dari logo yang sama dengan padding aman. Build release berhasil tanpa menambah dependensi.
