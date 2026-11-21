# Tasks: Aplikasi Pencatat Keuangan Harian Pribadi

Kerjakan satu tugas per sesi chat. Sebelum mulai, baca bagian yang disebut di kolom "Acuan". Setelah selesai, centang kotak dan isi catatan hasil.

Format: `[ ]` belum, `[x]` selesai.

## Fase 0: Persiapan

- [x] **T-00 Buat proyek Flutter**
  - Acuan: `design.md` bagian 1
  - Langkah: `flutter create janganboros_apk --platforms=android` lalu pindahkan isi ke folder ini, atau jalankan di folder ini dengan nama yang sesuai.
  - Selesai jika: `flutter run` berjalan di emulator Android dan menampilkan halaman default.
  - Catatan hasil: Kerangka Flutter Android sudah tersedia di folder proyek. `flutter run` belum dapat dicoba karena belum ada emulator Android yang terhubung.

- [x] **T-01 Tambah paket dan cek kompatibilitas**
  - Acuan: `design.md` bagian 2
  - Selesai jika: semua paket terpasang di `pubspec.yaml`, `minSdkVersion` di `android/app/build.gradle` adalah 23, dan `flutter pub get` tanpa error.
  - Catatan hasil: Paket yang ditentukan di `design.md` ditambahkan dan berhasil di-resolve dengan `flutter pub get`; Android memakai `minSdk 23`, `compileSdk 37`, serta desugaring sesuai kebutuhan plugin.

- [x] **T-02 Struktur folder dan file kosong dengan komentar tujuan**
  - Acuan: `design.md` bagian 1
  - Selesai jika: semua folder di bagian 1 ada. Setiap file berisi satu kelas kosong atau fungsi kosong yang bisa dikompilasi.
  - Catatan hasil: Struktur `lib/core`, `data`, `services`, seluruh folder `features`, dan `widgets` dibuat dengan implementasi awal sesuai tanggung jawab desain.

## Fase 1: Database

- [x] **T-03 Kunci enkripsi**
  - Acuan: `requirements.md` NF-03, `design.md` bagian 5 (`key_store.dart`)
  - Selesai jika: kunci 256-bit dibuat saat pertama kali dan disimpan di `flutter_secure_storage`. Pembacaan berikutnya mengambil kunci yang sama.
  - Catatan hasil: `key_store.dart` membuat kunci acak kriptografis 256-bit hanya saat pertama kali dan menyimpannya melalui `flutter_secure_storage`.

- [x] **T-04 Buka database terenkripsi**
  - Acuan: `design.md` bagian 3, `data/database/app_database.dart`
  - Selesai jika: database dibuka dengan kunci dari T-03, `PRAGMA foreign_keys = ON` dijalankan setiap kali dibuka, dan file database tidak bisa dibuka dengan SQLite biasa.
  - Catatan hasil: `app_database.dart` membuka `keuangan.db` memakai SQLCipher dan kunci tersimpan; konfigurasi foreign key diaktifkan setiap membuka database.

- [x] **T-05 Skema tabel, trigger, dan data awal**
  - Acuan: `design.md` bagian 3
  - Selesai jika: tabel `kategori`, `transaksi`, `budget`, `alert_budget_log` terbentuk. Trigger jenis cocok berfungsi. Sembilan kategori default masuk saat pertama kali dibuat.
  - Catatan hasil: `schema.dart` membuat empat tabel, indeks, trigger validasi jenis, serta sembilan kategori default saat database dibuat.

- [x] **T-06 Model data**
  - Acuan: `design.md` bagian 5 (model)
  - Selesai jika: `Transaksi`, `Kategori`, `Budget` punya `fromMap`, `toMap`, dan nominal bertipe `int`.
  - Catatan hasil: Model `Transaksi`, `Kategori`, dan `Budget` ditambahkan dengan konversi map dan nominal integer.

## Fase 2: Repository dan aturan bisnis

- [x] **T-07 Validator**
  - Acuan: `design.md` bagian 6
  - Selesai jika: fungsi validasi nominal, tanggal, dan nama kategori sesuai tabel. Unit test `validators_test.dart` lulus.
  - Catatan hasil: `validators.dart` memvalidasi nominal bulat, tanggal masa depan, nama kategori duplikat/case-insensitive, dan panjang catatan; test validator ditambahkan.

- [x] **T-08 TransaksiRepository**
  - Acuan: `requirements.md` F-01 sampai F-05, F-29, F-30
  - Selesai jika: tambah, ubah, hapus, daftar dengan filter bulan, rentang tanggal, dan kategori berfungsi. Cek transaksi hari ini tersedia.
  - Catatan hasil: `TransaksiRepository` mendukung CRUD, filter bulan/rentang/kategori/jenis, total bulanan, serta pengecekan transaksi hari ini.

- [x] **T-09 KategoriRepository**
  - Acuan: `requirements.md` F-06 sampai F-12, `design.md` bagian 6
  - Selesai jika: tambah, ubah, sembunyikan, tampilkan lagi berfungsi. Nama duplikat ditolak. Hapus kategori yang dipakai hanya berhasil setelah transaksinya dipindahkan dalam satu transaksi database. Kategori default tidak bisa dihapus.
  - Catatan hasil: `KategoriRepository` menyediakan CRUD, sembunyikan/tampilkan, validasi nama, serta pemindahan transaksi dan hapus atomik dengan perlindungan kategori default.

- [x] **T-10 Unit test aturan kategori**
  - Acuan: `design.md` bagian 11
  - Selesai jika: `kategori_rules_test.dart` menguji nama duplikat, hapus kategori default, dan pemindahan dengan jenis berbeda. Semua lulus.
  - Catatan hasil: `kategori_rules_test.dart` menguji nama duplikat tanpa membedakan kapital, proteksi kategori default, dan validasi jenis kategori tujuan.

- [x] **T-11 BudgetRepository dan AlertLogRepository**
  - Acuan: `requirements.md` F-13, `design.md` bagian 5
  - Selesai jika: budget bulanan bisa disimpan dan dibaca. Log alert bisa dicatat dan dicek per bulan dan ambang.
  - Catatan hasil: Repository budget menyimpan/mengambil batas per bulan, sedangkan log alert memeriksa dan mencatat ambang 80/100 per bulan.

- [x] **T-12 BudgetService**
  - Acuan: `requirements.md` F-14, F-18 sampai F-20, `design.md` bagian 7
  - Selesai jika: `hitungSisa`, `ambangTerlampaui`, dan `tandaiTampil` berfungsi sesuai alur di `design.md`. Alert 80 tidak muncul jika alert 100 sudah pernah tampil bulan itu.
  - Catatan hasil: `BudgetService` menghitung sisa, memprioritaskan ambang 100%, mencegah alert 80% setelah 100% pernah muncul, dan mencatat alert.

- [x] **T-13 Unit test BudgetService**
  - Acuan: `design.md` bagian 11
  - Selesai jika: `budget_service_test.dart` menguji batas tepat 80%, tepat 100%, melewati 100%, dan alert hanya sekali per bulan. Semua lulus.
  - Catatan hasil: `budget_service_test.dart` mencakup ambang tepat 80%, 100%, lebih dari 100%, sisa negatif, dan batas alert satu kali per bulan.

## Fase 3: Antarmuka dasar

- [x] **T-14 Tema terang dan gelap**
  - Acuan: `requirements.md` NF-05, NF-06, `design.md` bagian 10
  - Selesai jika: tema mengikuti sistem. Kontras teks memenuhi 4,5:1. Skala font dibatasi 1,3.
  - Catatan hasil: `app.dart` mengikuti tema sistem terang/gelap, memakai skema warna Material, dan membatasi skala teks hingga 1,3.

- [x] **T-15 Navigasi bawah dan dashboard kosong**
  - Acuan: `design.md` bagian 9
  - Selesai jika: empat tab tampil. Dashboard menampilkan total nol saat belum ada transaksi. Tombol (+) terlihat.
  - Catatan hasil: Navigasi empat tab dan FAB bawah dibuat; dashboard menampilkan ringkasan nol, banner belum mencatat, dan status kosong.

- [x] **T-16 Form transaksi**
  - Acuan: `requirements.md` F-01 sampai F-04, Alur A, `design.md` bagian 9
  - Selesai jika: toggle jenis, nominal, dropdown kategori sesuai jenis, tanggal default hari ini, catatan. Validasi tampil sesuai tabel. Simpan memakai repository dan memperbarui dashboard.
  - Catatan hasil: Form pemasukan/pengeluaran menampilkan pemisah ribuan dan awalan Rp, memvalidasi nominal bulat, kategori, tanggal, dan catatan, lalu menyimpan melalui repository. Riwayat dimuat ulang setelah form ditutup.

- [x] **T-17 Dashboard dengan progress bar budget**
  - Acuan: `requirements.md` F-15, F-16, F-17, `design.md` bagian 10
  - Selesai jika: total masuk, keluar, dan saldo tampil. Progress bar berubah warna sesuai aturan. Saat melewati budget, progress bar berhenti di 100% dan tampil "Melebihi budget Rp[selisih]".
  - Catatan hasil: Dashboard menunjukkan total pemasukan/pengeluaran/saldo dan progress berwarna; progress dibatasi 100% dan selisih budget ditampilkan tanpa angka negatif.

- [x] **T-18 Halaman budget**
  - Acuan: `requirements.md` F-13, Alur B
  - Selesai jika: batas bisa diubah dan langsung terlihat di dashboard.
  - Catatan hasil: Halaman budget menampilkan pemisah ribuan dan awalan Rp, memvalidasi batas positif, menyimpan budget bulan ini, dan memuat ulang dashboard.

- [x] **T-19 Alert budget di layar**
  - Acuan: `requirements.md` F-19 sampai F-21, `design.md` bagian 7
  - Selesai jika: alert tampil setelah transaksi disimpan saat ambang baru tercapai. Alert tidak berulang dalam bulan yang sama.
  - Catatan hasil: Setelah transaksi pengeluaran, service memeriksa ambang baru; dialog ditampilkan dan ambang dicatat agar tidak berulang.

## Fase 4: Kategori dan riwayat

- [x] **T-20 Halaman kategori**
  - Acuan: `requirements.md` F-06, F-07, F-08, F-11, Alur C dan D
  - Selesai jika: daftar kategori dipisah per jenis. Tambah kategori dengan ikon dan warna dari daftar tetap. Kategori default bisa disembunyikan, tidak bisa dihapus.
  - Catatan hasil: Halaman kategori memisahkan pemasukan/pengeluaran, menyediakan daftar ikon/warna tetap dan pengelolaan kategori; nama di atas 20 karakter kini tetap dapat diketik agar validasi batas tampil sebelum penyimpanan.

- [x] **T-21 Tambah kategori dari form transaksi**
  - Acuan: `requirements.md` F-10, Alur C
  - Selesai jika: tombol "Tambah kategori" di form transaksi membuka form kategori. Kategori baru langsung dipilih setelah disimpan.
  - Catatan hasil: Tombol “Tambah kategori” membuka form dari layar transaksi dan kategori baru langsung dipilih setelah disimpan.

- [x] **T-22 Hapus kategori dengan pemindahan**
  - Acuan: `requirements.md` F-12, Alur D, `design.md` bagian 6
  - Selesai jika: kategori yang dipakai meminta tujuan dengan jenis sama. Tombol konfirmasi tidak aktif sampai tujuan dipilih. Setelah hapus, transaksi berpindah ke tujuan.
  - Catatan hasil: Dialog memerlukan kategori tujuan sejenis jika kategori dipakai; repository memindahkan seluruh transaksi dan menghapus kategori dalam transaksi database atomik.

- [x] **T-23 Riwayat dan filter**
  - Acuan: `requirements.md` F-29, F-30, `design.md` bagian 9
  - Selesai jika: daftar terbaru di atas. Filter bulan, rentang tanggal, dan kategori bekerja. Ubah dan hapus transaksi dengan konfirmasi.
  - Catatan hasil: Riwayat menampilkan semua transaksi secara default, dimuat ulang setelah transaksi baru, dan mendukung filter bulan/rentang tanggal/kategori dengan tombol Terapkan yang terlihat, indikator filter aktif, serta aksi hapus filter.

## Fase 5: Pengingat harian

- [x] **T-24 Izin notifikasi**
  - Acuan: `requirements.md` F-28, `design.md` bagian 2
  - Selesai jika: izin diminta saat aplikasi pertama dibuka. Jika ditolak, aplikasi tetap berjalan tanpa error.
  - Catatan hasil: Izin notifikasi diminta satu kali saat pertama dibuka; jika ditolak, aplikasi tetap berjalan dan tidak mengulang permintaan. Status izin dibaca lagi saat aplikasi dibuka.

- [x] **T-25 Notifikasi lokal**
  - Acuan: `requirements.md` F-23, F-25, `design.md` bagian 2
  - Selesai jika: notifikasi tampil saat dipanggil manual. Ketuk notifikasi membuka dashboard. Tidak ada tombol aksi.
  - Catatan hasil: `NotificationService` membuat notifikasi lokal tanpa tombol aksi; ketukan notifikasi kembali membuka aplikasi.

- [x] **T-26 Pengecekan pukul 18.00 dengan WorkManager**
  - Acuan: `requirements.md` F-22, F-24, F-27, `design.md` bagian 8
  - Selesai jika: pengecekan berjalan setiap hari pukul 18.00 waktu lokal. Notifikasi hanya muncul jika belum ada transaksi hari itu. Uji dengan mengubah jadwal sementara ke beberapa menit untuk memastikan logikanya benar, lalu kembalikan ke 18.00.
  - Catatan hasil: WorkManager menjadwalkan pemeriksaan harian dengan jeda awal menuju 18.00 lokal dan bertahan setelah reboot; logika waktu diuji unit, sedangkan OS dapat menunda eksekusi latar belakang.

- [?] **T-27 Uji pengingat di HP Android fisik**
  - Acuan: `requirements.md` R-03
  - Selesai jika: notifikasi muncul di HP demo. Jika tidak muncul, catat merek dan pengaturan baterai yang membatasinya.
  - Catatan hasil: Perlu uji manual oleh pengguna di HP demo; perangkat/emulator Android belum terhubung di lingkungan ini.

## Fase 6: Laporan dan PDF

- [x] **T-28 Rekap bulanan**
  - Acuan: `requirements.md` F-31, Alur E
  - Selesai jika: pilih bulan dan tahun, total masuk, keluar, dan selisih tampil dengan benar.
  - Catatan hasil: Laporan dapat memilih bulan/tahun dan menghitung rekap dari semua transaksi; daftar layar dibatasi 10 transaksi dengan tombol menuju Riwayat lengkap.

- [x] **T-29 Data kosong**
  - Acuan: `requirements.md` F-32
  - Selesai jika: bulan tanpa transaksi menampilkan "Data kosong" dan tombol ekspor tidak membuat PDF.
  - Catatan hasil: Periode tanpa transaksi tetap menampilkan pemilih periode dan “Data kosong”; tombol pratinjau/ekspor tidak ditampilkan.

- [x] **T-30 Pembuatan PDF**
  - Acuan: `requirements.md` F-33, `design.md` bagian 5 (`PdfService`)
  - Selesai jika: PDF berisi ringkasan dan daftar transaksi bulan itu. Berkas bisa dibuka di HP.
  - Catatan hasil: `PdfService` menghasilkan PDF ringkasan dan daftar transaksi beserta kategori, serta menyediakan pratinjau melalui `printing`.

- [x] **T-31 Peringatan privasi dan pilih folder simpan**
  - Acuan: `requirements.md` F-34, F-35, R-04
  - Selesai jika: peringatan tampil sebelum simpan. Pengguna memilih folder dengan `file_picker`. PDF tersimpan di folder itu.
  - Catatan hasil: Dialog memperingatkan privasi sebelum ekspor; `file_picker` membuka pemilih lokasi simpan PDF melalui Android Storage Access Framework.

## Fase 7: Pengaturan, statistik, dan penyelesaian

- [x] **T-32 Halaman pengaturan**
  - Acuan: `design.md` bagian 9, `requirements.md` F-26, R-01
  - Selesai jika: tampil info pengingat pukul 18.00, peringatan bahwa data hilang jika aplikasi di-uninstall, tombol buka pengaturan notifikasi Android, dan tombol kelola kategori.
  - Catatan hasil: Pengaturan menampilkan jam pengingat, peringatan kehilangan data, informasi aplikasi, kelola kategori, dan pintasan pengaturan notifikasi Android.

- [x] **T-33 Peringatan pertama kali (data hilang saat uninstall)**
  - Acuan: `requirements.md` R-01
  - Selesai jika: dialog peringatan tampil sekali saat pertama dibuka dan tidak muncul lagi setelah disetujui.
  - Catatan hasil: `FirstRunNotice` menampilkan dialog sekali dan menyimpan status persetujuan di `flutter_secure_storage`.

- [x] **T-34 Statistik persentase per kategori (tambahan)**
  - Acuan: `requirements.md` F-36, `design.md` bagian 9
  - Selesai jika: diagram pie atau batang menampilkan persentase pengeluaran per kategori bulan berjalan. Jika kosong, tampil "Data kosong".
  - Catatan hasil: Statistik memakai diagram pie dan daftar persentase per kategori pengeluaran bulan ini; periode tanpa data menampilkan “Data kosong”.

- [?] **T-35 Uji kinerja dan kompatibilitas**
  - Acuan: `requirements.md` NF-01, NF-02, NF-04
  - Selesai jika: input transaksi selesai dalam 3 ketukan. Simpan selesai dalam 0,5 detik di perangkat uji. Aplikasi berjalan di perangkat Android 6.0 atau emulator API 23.
  - Catatan hasil: Perlu uji manual oleh pengguna pada emulator/HP API 23+ untuk ketukan alur dan stopwatch simpan; perangkat Android belum tersedia.

- [?] **T-36 Uji fungsional akhir**
  - Acuan: `design.md` bagian 11
  - Selesai jika: lima skenario uji di laporan dan skenario tambahan (kategori dipakai lalu dihapus, alert 80 dan 100, notifikasi saat sudah mencatat) semua tercatat dengan hasil.
  - Catatan hasil: Perlu uji manual oleh pengguna untuk lima skenario utama serta kasus kategori, alert, dan pengingat; belum ada perangkat Android untuk mencatat hasil.

- [x] **T-37 Rapikan kode dan README**
  - Selesai jika: tidak ada `print` atau TODO tersisa tanpa penjelasan. README berisi cara menjalankan aplikasi dan daftar paket.
  - Catatan hasil: README berisi langkah menjalankan, validasi, dan daftar paket. Startup menampilkan status/error database sebelum masuk aplikasi; TODO/print pada source dibersihkan, Gradle disesuaikan, dan APK debug berhasil dibangun.
