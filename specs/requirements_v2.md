# Requirements: Aplikasi Pencatat Keuangan Harian Pribadi (JanganBoros)

**Riwayat revisi**
- Revisi 1: versi awal (catat transaksi, kategori, budget, alert, pengingat, riwayat, laporan PDF, statistik).
- Revisi 2: penambahan scan struk belanja dengan Google ML Kit Text Recognition. Bagian yang berubah atau baru diberi tanda **[rev 2]**.
- Revisi 3: fallback generik untuk satu nominal pengeluaran Rupiah bertanda minus pada screenshot digital tanpa label total.

## 1. Tujuan
Aplikasi Android untuk mencatat pemasukan dan pengeluaran harian, mengatur budget bulanan, mengekspor laporan keuangan ke PDF, dan mengisi nominal pengeluaran dari foto struk. Data hanya disimpan di HP pengguna.

## 2. Pengguna
Satu pengguna per aplikasi. Tidak ada akun, login, atau sinkronisasi.

## 3. Lingkup
Termasuk:
- Catat pemasukan dan pengeluaran
- Kategori default dan kategori buatan pengguna
- Budget bulanan dengan alert 80% dan 100%
- Pengingat catat pukul 18.00 (notifikasi HP)
- Riwayat dengan filter
- Laporan bulanan dan ekspor PDF
- Statistik persentase pengeluaran per kategori (fitur tambahan)
- **[rev 2]** Scan struk belanja untuk mengisi nominal total pengeluaran secara otomatis, dengan pengenalan teks di perangkat

Tidak termasuk:
- Integrasi bank atau e-wallet
- Investasi, saham, kripto, atau pinjaman antar-pengguna
- Akun bersama atau family sharing
- Sinkronisasi cloud atau antar-perangkat
- Backup dan ekspor data (lihat risiko di bagian 9)
- PIN atau biometrik
- iOS dan web
- **[rev 2]** Membaca daftar item satu per satu dari struk (scan hanya mengambil nominal total)
- **[rev 2]** Menyimpan foto struk di aplikasi maupun di galeri
- **[rev 2]** Pengenalan format struk khusus per toko atau per aplikasi e-wallet

## 4. Kebutuhan fungsional

### Transaksi
- **F-01** Pengguna dapat mencatat transaksi dengan jenis Pemasukan atau Pengeluaran, nominal, kategori, tanggal, dan catatan opsional.
- **F-02** Nominal harus bilangan bulat lebih dari 0 dalam Rupiah, tanpa desimal.
- **F-03** Tanggal default adalah hari ini dan tidak boleh di masa depan.
- **F-04** Catatan maksimal 200 karakter dan boleh kosong.
- **F-05** Pengguna dapat mengedit dan menghapus transaksi. Hapus selalu meminta konfirmasi.

### Kategori
- **F-06** Kategori default tersedia saat pertama kali aplikasi dibuka:
  - Pengeluaran: Makanan, Transportasi, Belanja, Tagihan, Hiburan, Lainnya
  - Pemasukan: Gaji, Kiriman, Lainnya
- **F-07** Kategori default tidak dapat dihapus, tetapi dapat disembunyikan dan ditampilkan kembali.
- **F-08** Pengguna dapat membuat kategori sendiri dengan memilih jenis (Pemasukan atau Pengeluaran), nama, ikon, dan warna. Ikon dan warna dipilih dari daftar tetap (lihat `design.md`).
- **F-09** Nama kategori wajib diisi, maksimal 20 karakter, dan tidak boleh sama dengan kategori lain dalam jenis yang sama (tidak peka huruf besar-kecil).
- **F-10** Pengguna dapat membuat kategori langsung dari form transaksi tanpa kembali ke menu kategori.
- **F-11** Kategori buatan pengguna dapat diubah namanya, ikon, dan warnanya.
- **F-12** Kategori yang masih dipakai transaksi tidak langsung dihapus. Pengguna harus memilih kategori tujuan dengan jenis yang sama, lalu semua transaksi dipindahkan sebelum kategori dihapus.

### Budget
- **F-13** Pengguna dapat menetapkan satu batas pengeluaran per bulan dalam Rupiah, lebih dari 0.
- **F-14** Sisa budget = batas budget dikurangi total pengeluaran bulan berjalan. Pemasukan tidak mengurangi budget.
- **F-15** Dashboard menampilkan progress bar penggunaan budget bulan ini.
- **F-16** Jika pengeluaran melewati budget, progress bar berhenti di 100%, berwarna merah, dan muncul teks "Melebihi budget Rp[selisih]". Angka negatif tidak ditampilkan.
- **F-17** Tidak ada perhitungan jatah harian.

### Alert
- **F-18** Setelah transaksi pengeluaran disimpan, sistem memeriksa total pengeluaran bulan berjalan.
- **F-19** Alert 80% muncul jika total pengeluaran mencapai atau melewati 80% budget. Alert 100% muncul jika mencapai atau melewati 100% budget.
- **F-20** Setiap ambang hanya ditampilkan sekali per bulan. Jika alert 100% sudah tampil, alert 80% tidak perlu ditampilkan lagi di bulan yang sama.
- **F-21** Alert hanya muncul di dalam aplikasi, sebagai dialog atau snackbar setelah transaksi disimpan.

### Pengingat harian
- **F-22** Setiap hari pukul 18.00 waktu lokal, sistem memeriksa apakah ada transaksi dengan tanggal hari ini.
- **F-23** Jika belum ada transaksi, sistem menampilkan notifikasi "Hari ini kamu belum mencatat. Segera catat!"
- **F-24** Jika sudah ada transaksi, tidak ada notifikasi.
- **F-25** Notifikasi tidak memiliki tombol aksi. Ketuk notifikasi untuk membuka aplikasi di dashboard.
- **F-26** Notifikasi tidak dapat dimatikan dari dalam aplikasi. Pengguna hanya dapat mematikannya dari pengaturan notifikasi Android.
- **F-27** Pengingat tetap dijadwalkan ulang setelah HP dinyalakan ulang.
- **F-28** Izin notifikasi diminta saat aplikasi pertama dijalankan. Jika ditolak, aplikasi tetap berjalan normal tanpa pengingat dan tidak menampilkan error.

### Riwayat
- **F-29** Riwayat menampilkan semua transaksi dengan urutan terbaru di atas.
- **F-30** Riwayat dapat difilter berdasarkan bulan, rentang tanggal, atau kategori.

### Laporan dan PDF
- **F-31** Pengguna memilih bulan dan tahun. Laporan menampilkan total pemasukan, total pengeluaran, dan selisih.
- **F-32** Jika tidak ada transaksi di bulan tersebut, sistem menampilkan pesan "Data kosong" dan tidak membuat PDF.
- **F-33** PDF berisi ringkasan bulanan dan daftar transaksi bulan tersebut.
- **F-34** Sebelum PDF disimpan, aplikasi menampilkan peringatan bahwa berkas berisi data keuangan pribadi.
- **F-35** Pengguna memilih folder tujuan penyimpanan PDF.

### Statistik (tambahan)
- **F-36** Diagram pie atau batang menampilkan persentase pengeluaran per kategori bulan berjalan.

### Scan struk **[rev 2]**
- **F-37** Di form transaksi dengan jenis Pengeluaran, pengguna dapat memindai struk dengan memilih sumber Kamera atau Galeri. Tombol scan tidak tampil untuk jenis Pemasukan.
- **F-38** Pengenalan teks berjalan di perangkat dan tidak memerlukan internet. Foto tidak dikirim ke server mana pun.
- **F-39** Nominal total diambil dari baris yang memuat kata kunci total: TOTAL, TOTAL BAYAR, GRAND TOTAL, TOTAL BELANJA, JUMLAH, atau TAGIHAN. Baris yang memuat SUBTOTAL, SUB TOTAL, TOTAL ITEM, TOTAL QTY, atau TOTAL HEMAT diabaikan. Kata TUNAI tidak dipakai karena nilainya dapat mencakup uang kembalian. Jika tidak ada kandidat dari kata kunci tersebut, scan boleh memakai satu nominal pengeluaran yang ditulis eksplisit dengan tanda minus tepat sebelum mata uang Rupiah, misalnya `-Rp9.000`. Angka tanpa penanda mata uang dan angka lain seperti ID transaksi, tanggal, atau nomor kartu tidak dipakai sebagai fallback. Jika ada lebih dari satu nominal pengeluaran eksplisit, hasil dianggap ambigu dan tidak dibaca.
- **F-40** Jika ada lebih dari satu nominal kandidat dari baris kata kunci total, nominal terbesar yang dipilih. Fallback nominal Rupiah bertanda minus hanya dipakai jika menghasilkan tepat satu nilai kandidat yang valid.
- **F-41** Hasil scan hanya mengisi kolom nominal. Transaksi belum tersimpan sampai pengguna menekan Simpan. Pengguna dapat mengubah nominal hasil scan.
- **F-42** Jika nominal tidak ditemukan atau gagal dibaca, form tetap terbuka dan menampilkan pesan "Nominal tidak terbaca. Silakan isi manual." Jika proses gagal karena error, pesan yang tampil adalah "Gagal memindai struk. Silakan isi manual."
- **F-43** Pengguna dapat membatalkan scan. Isi form tidak berubah jika scan dibatalkan.
- **F-44** Foto sementara dihapus setelah proses pengenalan selesai, baik berhasil maupun gagal. Foto tidak disimpan ke galeri.
- **F-45** Pemindaian hanya berjalan saat pengguna menekan tombol scan. Tidak ada pemindaian otomatis di latar belakang.
- **F-46** Jika kolom nominal sudah berisi angka yang berbeda dari hasil scan, sistem menampilkan dialog konfirmasi dengan pilihan Ganti atau Pertahankan. Kolom diubah hanya jika pengguna memilih Ganti. Jika kolom kosong atau nilainya sama dengan hasil scan, kolom langsung terisi tanpa dialog. Menutup dialog sama dengan memilih Pertahankan.

## 5. Kebutuhan nonfungsional
- **NF-01** Input transaksi manual dapat diselesaikan dalam maksimal 3 ketukan dari dashboard. **[rev 2]** Jalur scan struk dikecualikan dari batas ini.
- **NF-02** Berjalan di Android 7.0 (API 24) ke atas. Versi paket harus dicek kompatibilitasnya sebelum dipasang.
- **NF-03** Database dienkripsi. Kunci disimpan di Android Keystore melalui `flutter_secure_storage`.
- **NF-04** Membuka aplikasi dan menyimpan transaksi selesai dalam kurang dari 0,5 detik pada perangkat uji. Diukur dengan stopwatch di perangkat uji yang dipilih.
- **NF-05** Mendukung mode terang dan gelap, dengan kontras teks minimal 4,5:1 untuk teks normal.
- **NF-06** Ukuran teks mengikuti pengaturan font sistem Android, sampai batas skala 1,3.
- **NF-07** Semua teks UI dalam bahasa Indonesia.
- **NF-08** **[rev 2]** Proses pengenalan teks satu foto struk ditargetkan selesai dalam 2 detik pada perangkat uji. Diukur dengan stopwatch dan dicatat di `tasks_v2.md`. Target ini belum final dan dapat direvisi setelah uji di perangkat.

## 6. Aturan data
- Nominal disimpan sebagai `INTEGER` dalam Rupiah.
- Tanggal disimpan sebagai `TEXT` format `YYYY-MM-DD`.
- Setiap transaksi wajib memiliki kategori dengan jenis yang sama.
- **[rev 2]** Nominal hasil scan dikonversi ke `INTEGER` sebelum masuk form. Foto struk tidak disimpan di database maupun di penyimpanan permanen.

## 7. Alur utama

**Alur A: Catat transaksi**
1. Pengguna menekan tombol (+) di dashboard.
2. Pilih jenis, isi nominal (atau pindai struk, lihat Alur G), pilih kategori, lalu simpan. Tanggal dan catatan opsional.
3. Sistem menyimpan dan memeriksa ambang budget.
4. Jika ada ambang baru terlampaui, tampil alert.
5. Dashboard diperbarui.

**Alur B: Atur budget**
1. Pengguna membuka menu Budget.
2. Mengisi batas bulanan, lalu menyimpan.
3. Dashboard menampilkan progress bar yang baru.

**Alur C: Buat kategori**
1. Dari form transaksi atau menu Kategori, pengguna menekan "Tambah kategori".
2. Pilih jenis, isi nama, pilih ikon dan warna, lalu simpan.
3. Kategori muncul di daftar sesuai jenisnya.

**Alur D: Hapus kategori buatan pengguna**
1. Pengguna memilih kategori dan menekan Hapus.
2. Jika kategori dipakai transaksi, pengguna memilih kategori tujuan dengan jenis yang sama.
3. Sistem memindahkan transaksi, lalu menghapus kategori.

**Alur E: Ekspor laporan**
1. Pengguna membuka menu Laporan dan memilih bulan.
2. Jika tidak ada transaksi, tampil "Data kosong".
3. Pengguna menekan Ekspor PDF, membaca peringatan privasi, lalu memilih folder.
4. PDF dibuat dan disimpan.

**Alur F: Pengingat harian**
Diatur di bagian 4 (F-22 sampai F-28).

**Alur G: Scan struk (pengeluaran)** **[rev 2]**
1. Di form pengeluaran, pengguna menekan "Scan Struk".
2. Pengguna memilih Kamera atau Galeri, lalu mengambil atau memilih foto. Pengguna dapat membatalkan di tahap ini.
3. Sistem membaca teks pada foto dan mencari nominal total.
4. Jika ditemukan, kolom nominal terisi. Jika tidak, tampil pesan dan pengguna mengisi nominal secara manual.
5. Pengguna memeriksa dan mengoreksi nominal bila perlu, lalu menekan Simpan.

## 8. Keputusan final
- Platform: Android saja.
- Kategori default dapat ditambah pengguna sendiri.
- Alert budget di dalam aplikasi, pada ambang 80% dan 100%.
- Pengingat harian berupa notifikasi HP pukul 18.00, tidak dapat diatur dan tidak dapat dimatikan dari aplikasi.
- Tidak ada PIN, biometrik, backup, atau ekspor data ke file mentah.
- **[rev 2]** Scan struk memakai Google ML Kit Text Recognition yang berjalan di perangkat dan gratis.
- **[rev 2]** Hasil scan wajib dikonfirmasi pengguna sebelum disimpan. Tidak ada transaksi yang tersimpan otomatis dari hasil scan.
- **[rev 2]** Foto struk tidak diunggah dan tidak disimpan.

## 9. Risiko yang diterima
- **R-01** Jika aplikasi di-uninstall atau HP hilang, seluruh data ikut hilang. Pengguna diberi peringatan ini saat pertama kali membuka aplikasi.
- **R-02** Perlindungan akses hanya mengandalkan kunci layar HP.
- **R-03** Notifikasi bisa tidak muncul di sebagian merek HP yang membatasi aplikasi di latar belakang. Diuji di perangkat demo.
- **R-04** PDF yang tersimpan di folder umum dapat dibaca aplikasi lain. Pengguna diperingatkan sebelum menyimpan.
- **R-05** Pengingat tetap muncul setiap hari selama belum ada transaksi, termasuk hari tanpa belanja. Pengguna dapat mematikannya dari pengaturan Android.
- **R-06** **[rev 2]** Foto struk memuat data pribadi dan kebiasaan belanja. Foto sementara dihapus setelah diproses (F-44). Risiko sisa: foto yang diambil dari kamera dapat tersimpan di folder cache sistem sebelum dihapus, dan pada beberapa HP file sementara dapat tertinggal jika aplikasi berhenti paksa.
- **R-07** **[rev 2]** Akurasi pengenalan teks tidak 100%. Struk thermal yang pudar, foto miring, atau format struk yang tidak lazim dapat menghasilkan nominal yang salah atau tidak terbaca. Mitigasi: hasil wajib dikonfirmasi (F-41) dan jalur isi manual tetap tersedia (F-42).
- **R-08** **[rev 2]** Model pengenalan teks ikut terbundel di APK sehingga ukuran APK bertambah. Besarnya diukur saat build.
