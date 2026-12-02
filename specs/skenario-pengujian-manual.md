# Skenario Pengujian Manual JanganBoros

Dokumen ini berisi skenario uji fungsional untuk aplikasi Android JanganBoros. Jalankan pada APK terbaru di HP atau emulator Android. Skenario belum dianggap lulus sebelum dicoba langsung dan hasilnya dicatat.

## Persiapan

- Gunakan perangkat uji atau data contoh, bukan data keuangan pribadi.
- Pastikan tanggal dan zona waktu perangkat benar. Skenario budget dan pengingat menggunakan waktu lokal.
- Untuk pengujian awal yang memerlukan aplikasi kosong, gunakan instalasi baru atau hapus data aplikasi uji. Menghapus data menghapus seluruh transaksi dan kategori buatan; data tidak dapat dipulihkan.
- Siapkan nominal contoh:
  - Pemasukan: Rp5.000.000, kategori Gaji.
  - Pengeluaran: Rp300.000, kategori Makanan.
  - Pengeluaran: Rp100.000, kategori Transportasi.
- Setiap pengujian memiliki kolom hasil. Isi `Lulus`, `Gagal`, atau `Belum diuji` dan tambahkan catatan/bukti jika perlu.

## Skenario

### U-01 — Pembukaan pertama, peringatan data, dan izin notifikasi

**Acuan:** F-28, R-01

1. Pasang dan buka aplikasi untuk pertama kali.
2. Baca peringatan bahwa data akan hilang jika aplikasi dihapus, lalu setujui.
3. Jawab permintaan izin notifikasi dengan Izinkan.
4. Tutup dan buka kembali aplikasi.

**Hasil yang diharapkan:** Aplikasi menampilkan peringatan data hanya pada pembukaan pertama; permintaan izin muncul sesuai perilaku Android; dashboard terbuka tanpa error. Peringatan dan permintaan izin tidak muncul berulang tanpa alasan.

**Hasil:** __________  **Catatan:** ______________________________________

### U-02 — Menolak izin notifikasi

**Acuan:** F-28

1. Pada instalasi uji yang belum pernah dimintai izin, pilih Jangan izinkan.
2. Gunakan dashboard, transaksi, riwayat, dan laporan.
3. Tutup dan buka aplikasi kembali.

**Hasil yang diharapkan:** Aplikasi tetap dapat dipakai, tidak menampilkan error pengingat, dan tidak mengulang permintaan izin yang sudah ditolak. Pengingat tidak dikirim.

**Hasil:** __________  **Catatan:** ______________________________________

### U-03 — Navigasi dan keadaan awal

**Acuan:** T-15, NF-01

1. Buka setiap tab: Dashboard, Riwayat, Laporan, dan Pengaturan.
2. Periksa tampilan ketika belum ada transaksi.
3. Periksa posisi tombol `+` pada Dashboard dan Riwayat.

**Hasil yang diharapkan:** Keempat tab dapat dibuka; data kosong ditampilkan dengan jelas; tombol tambah mudah dijangkau dari bagian bawah layar.

**Hasil:** __________  **Catatan:** ______________________________________

### U-04 — Kategori bawaan

**Acuan:** F-06, F-07

1. Buka Pengaturan → Kelola kategori.
2. Periksa daftar kategori pemasukan dan pengeluaran.
3. Coba sembunyikan kategori bawaan, lalu tampilkan kembali.
4. Pastikan kategori bawaan tidak menyediakan aksi hapus.

**Hasil yang diharapkan:** Tersedia 6 kategori pengeluaran dan 3 kategori pemasukan sesuai spesifikasi. Kategori bawaan dapat disembunyikan dan ditampilkan lagi, tetapi tidak dapat dihapus.

**Hasil:** __________  **Catatan:** ______________________________________

### U-05 — Membuat transaksi pemasukan dan pengeluaran

**Acuan:** F-01, F-03, F-04

1. Dari Dashboard, tekan `+`.
2. Simpan pemasukan Rp5.000.000 dengan kategori Gaji, tanggal hari ini, dan catatan opsional.
3. Tambahkan pengeluaran Rp300.000 dengan kategori Makanan.
4. Periksa Dashboard dan Riwayat.

**Hasil yang diharapkan:** Kedua transaksi tersimpan dengan jenis, nominal, kategori, tanggal, dan catatan yang benar. Tanggal awal adalah hari ini; transaksi baru muncul pada riwayat.

**Hasil:** __________  **Catatan:** ______________________________________

### U-06 — Validasi form transaksi

**Acuan:** F-02, F-03, F-04

1. Coba simpan nominal kosong dan nominal nol.
2. Coba masukkan huruf atau nilai desimal.
3. Periksa pemilih tanggal dan coba memilih tanggal setelah hari ini.
4. Masukkan catatan lebih dari 200 karakter.

**Hasil yang diharapkan:** Nominal kosong/nol ditolak; form hanya menerima nominal Rupiah bilangan bulat positif; tanggal masa depan tidak dapat dipilih atau ditolak; catatan dibatasi maksimal 200 karakter. Tidak ada transaksi tidak valid yang tersimpan.

**Hasil:** __________  **Catatan:** ______________________________________

### U-07 — Mengubah dan menghapus transaksi

**Acuan:** F-05

1. Buka transaksi yang sudah dibuat, ubah nominal atau catatannya, lalu simpan.
2. Pastikan perubahan terlihat di Dashboard/Riwayat dan rekap.
3. Pilih hapus, batalkan konfirmasi, lalu pastikan transaksi masih ada.
4. Ulangi dan setujui penghapusan.

**Hasil yang diharapkan:** Perubahan tersimpan; pembatalan tidak menghapus data; transaksi hanya hilang setelah penghapusan dikonfirmasi; ringkasan diperbarui.

**Hasil:** __________  **Catatan:** ______________________________________

### U-08 — Perhitungan dashboard dan saldo

**Acuan:** F-14, F-15

1. Pada bulan yang sama, buat pemasukan Rp5.000.000 dan pengeluaran Rp300.000 serta Rp100.000.
2. Periksa ringkasan Dashboard.

**Hasil yang diharapkan:** Total pemasukan Rp5.000.000, total pengeluaran Rp400.000, dan saldo Rp4.600.000. Pemasukan tidak dihitung sebagai pemakaian budget.

**Hasil:** __________  **Catatan:** ______________________________________

### U-09 — Mengatur budget dan progress bar

**Acuan:** F-13, F-15, F-16, F-17

1. Atur budget bulan ini menjadi Rp1.000.000.
2. Buat pengeluaran hingga pemakaian di bawah 80%, kemudian tepat 80%, lalu melampaui budget.
3. Periksa Dashboard setelah setiap transaksi.
4. Coba simpan budget kosong atau nol.

**Hasil yang diharapkan:** Budget valid tersimpan dan terlihat di Dashboard. Progress berubah hijau di bawah 80%, kuning pada 80–99%, dan merah mulai 100%; progress tidak melebihi 100%. Saat budget terlampaui, tampil selisih positif “Melebihi budget Rp…”. Nilai kosong/nol ditolak.

**Hasil:** __________  **Catatan:** ______________________________________

### U-10 — Alert budget 80% dan tidak berulang

**Acuan:** F-18, F-19, F-20, F-21

1. Pada instalasi/data uji yang belum memiliki log alert bulan ini, atur budget Rp1.000.000.
2. Simpan pengeluaran hingga total bulan ini mencapai tepat Rp800.000.
3. Simpan transaksi pengeluaran tambahan dalam bulan yang sama.

**Hasil yang diharapkan:** Dialog alert 80% muncul setelah transaksi yang mencapai ambang. Alert yang sama tidak muncul lagi pada bulan tersebut.

**Hasil:** __________  **Catatan:** ______________________________________

### U-11 — Alert budget 100% dan prioritas ambang

**Acuan:** F-19, F-20

1. Gunakan data uji baru atau bulan uji yang belum memiliki log alert 100%.
2. Atur budget Rp1.000.000 dan buat pengeluaran hingga total mencapai atau melewati Rp1.000.000.
3. Tambahkan pengeluaran lagi pada bulan yang sama.

**Hasil yang diharapkan:** Alert 100% muncul setelah transaksi mencapai ambang; alert 80% tidak menggantikan alert 100%; alert 100% tidak muncul berulang pada bulan yang sama.

**Hasil:** __________  **Catatan:** ______________________________________

### U-12 — Membuat kategori sendiri dan validasi nama

**Acuan:** F-08, F-09

1. Tambahkan kategori pengeluaran dengan nama unik, ikon, dan warna pilihan.
2. Coba buat nama yang sama dengan perbedaan kapitalisasi.
3. Coba nama kosong dan nama lebih dari 20 karakter.
4. Periksa daftar kategori dan form transaksi.

**Hasil yang diharapkan:** Kategori valid tersimpan dengan jenis, ikon, dan warna yang dipilih serta tersedia pada transaksi sejenis. Nama duplikat tidak peka kapitalisasi, nama kosong, dan nama terlalu panjang ditolak.

**Hasil:** __________  **Catatan:** ______________________________________

### U-13 — Membuat kategori dari form transaksi

**Acuan:** F-10

1. Buka form transaksi pengeluaran dan tekan Tambah kategori.
2. Buat kategori baru dan simpan.

**Hasil yang diharapkan:** Form kategori terbuka tanpa keluar dari alur transaksi; setelah disimpan, kategori baru langsung terpilih pada transaksi.

**Hasil:** __________  **Catatan:** ______________________________________

### U-14 — Mengubah kategori

**Acuan:** F-11

1. Ubah nama, ikon, dan warna kategori buatan pengguna.
2. Periksa daftar kategori dan transaksi yang memakai kategori tersebut.

**Hasil yang diharapkan:** Perubahan tersimpan dan kategori tetap memiliki jenis yang sama; transaksi terkait tetap tercatat.

**Hasil:** __________  **Catatan:** ______________________________________

### U-15 — Menghapus kategori yang belum/dan sudah dipakai

**Acuan:** F-12

1. Hapus kategori buatan pengguna yang belum dipakai.
2. Buat kategori lain dan gunakan pada transaksi.
3. Coba hapus kategori itu tanpa memilih tujuan.
4. Pilih tujuan dengan jenis yang sama dan konfirmasi.
5. Periksa transaksi dan daftar kategori.

**Hasil yang diharapkan:** Kategori yang belum dipakai dapat dihapus. Kategori yang sudah dipakai meminta kategori tujuan sejenis dan tidak dapat dikonfirmasi sebelum tujuan dipilih. Setelah konfirmasi, transaksi berpindah dan kategori sumber terhapus.

**Hasil:** __________  **Catatan:** ______________________________________

### U-16 — Urutan dan filter riwayat

**Acuan:** F-29, F-30

1. Buat beberapa transaksi pada tanggal dan kategori berbeda.
2. Periksa urutannya di Riwayat.
3. Terapkan filter bulan, rentang tanggal, dan kategori secara bergantian.
4. Hapus filter.

**Hasil yang diharapkan:** Transaksi terbaru tampil di atas. Tiap filter menampilkan hanya transaksi yang sesuai; hapus filter mengembalikan daftar lengkap.

**Hasil:** __________  **Catatan:** ______________________________________

### U-17 — Rekap laporan bulanan

**Acuan:** F-31

1. Pada bulan uji, gunakan pemasukan Rp5.000.000 dan pengeluaran Rp300.000 serta Rp100.000.
2. Buka Laporan dan pilih bulan/tahun tersebut.

**Hasil yang diharapkan:** Laporan menampilkan pemasukan Rp5.000.000, pengeluaran Rp400.000, dan selisih Rp4.600.000; daftar transaksi hanya berisi transaksi periode tersebut.

**Hasil:** __________  **Catatan:** ______________________________________

### U-18 — Periode laporan kosong

**Acuan:** F-32

1. Pilih bulan yang tidak memiliki transaksi.

**Hasil yang diharapkan:** Ditampilkan “Data kosong”; PDF tidak dibuat dan aksi ekspor/pratinjau tidak tersedia atau tidak menghasilkan berkas.

**Hasil:** __________  **Catatan:** ______________________________________

### U-19 — Pratinjau dan ekspor PDF

**Acuan:** F-33, F-34, F-35, R-04

1. Pilih bulan yang memiliki transaksi.
2. Buka pratinjau PDF dan periksa ringkasan serta daftar transaksi.
3. Tekan Ekspor PDF dan periksa peringatan privasi sebelum memilih lokasi.
4. Pilih folder, simpan, lalu buka berkas PDF.
5. Ulangi ekspor dan batalkan pemilihan folder.

**Hasil yang diharapkan:** Pratinjau dan PDF berisi periode, ringkasan, dan transaksi yang benar. Peringatan privasi tampil sebelum penyimpanan. Berkas tersimpan di lokasi yang dipilih dan dapat dibuka; pembatalan pemilih tidak membuat berkas.

**Hasil:** __________  **Catatan:** ______________________________________

### U-20 — Statistik pengeluaran per kategori

**Acuan:** F-36

1. Buat pengeluaran Rp300.000 di Makanan dan Rp100.000 di Transportasi pada bulan ini.
2. Buka Statistik dari Dashboard.
3. Pilih atau periksa periode berjalan; bandingkan chart dan daftar.
4. Ulangi pada bulan tanpa pengeluaran.

**Hasil yang diharapkan:** Makanan menunjukkan 75% dan Transportasi 25% dari pengeluaran contoh; angka chart dan daftar sesuai, pemasukan tidak ikut dihitung. Periode tanpa data menampilkan “Data kosong”.

**Hasil:** __________  **Catatan:** ______________________________________

### U-21 — Pengingat harian saat belum mencatat

**Acuan:** F-22, F-23

1. Pastikan izin notifikasi diberikan dan belum ada transaksi bertanggal hari ini.
2. Pastikan WorkManager terjadwal; tunggu pemeriksaan sekitar pukul 18.00 waktu lokal.
3. Periksa notifikasi Android.

**Hasil yang diharapkan:** Jika tidak ada transaksi hari ini, notifikasi “Hari ini kamu belum mencatat. Segera catat!” muncul. Waktu eksekusi WorkManager dapat ditunda oleh Android, penghemat baterai, atau kebijakan perangkat.

**Hasil:** __________  **Catatan:** ______________________________________

### U-22 — Pengingat tidak muncul jika sudah mencatat

**Acuan:** F-24

1. Berikan izin notifikasi dan buat setidaknya satu transaksi bertanggal hari ini.
2. Pastikan tidak ada notifikasi pengingat harian pada waktu pemeriksaan.

**Hasil yang diharapkan:** Pengingat tidak muncul karena transaksi hari ini sudah ada.

**Hasil:** __________  **Catatan:** ______________________________________

### U-23 — Ketukan notifikasi dan tidak ada tombol aksi

**Acuan:** F-25

1. Tampilkan notifikasi pengingat pada perangkat uji.
2. Periksa tombol pada notifikasi.
3. Ketuk notifikasi.

**Hasil yang diharapkan:** Tidak ada tombol aksi tambahan; mengetuk notifikasi membuka aplikasi di Dashboard.

**Hasil:** __________  **Catatan:** ______________________________________

### U-24 — Pengingat setelah perangkat dimulai ulang

**Acuan:** F-27, R-03

1. Pastikan izin notifikasi aktif dan pengingat sudah pernah dijadwalkan.
2. Mulai ulang HP.
3. Buka aplikasi sekali untuk memastikan penjadwalan tetap dibuat, lalu uji pengingat pada jadwal berikutnya.

**Hasil yang diharapkan:** Pengingat tetap terjadwal setelah perangkat dimulai ulang. Catat bila pengaturan baterai/perangkat menunda atau membatasi pekerjaan latar belakang.

**Hasil:** __________  **Catatan:** ______________________________________

### U-25 — Pengaturan notifikasi Android

**Acuan:** F-26

1. Buka Pengaturan aplikasi → Pengaturan notifikasi Android.
2. Matikan notifikasi dari pengaturan sistem, lalu kembali ke aplikasi.

**Hasil yang diharapkan:** Pintasan membuka pengaturan sistem untuk JanganBoros. Aplikasi tidak menyediakan sakelar untuk mematikan pengingat; pengaturan izin dikelola Android.

**Hasil:** __________  **Catatan:** ______________________________________

### U-26 — Data lokal dan penggunaan offline

**Acuan:** NF-03, lingkup aplikasi

1. Buat transaksi saat perangkat terhubung, lalu aktifkan mode pesawat.
2. Buat dan baca transaksi, buka kategori, budget, riwayat, dan laporan.
3. Tutup aplikasi sepenuhnya dan buka lagi saat mode pesawat masih aktif.

**Hasil yang diharapkan:** Fitur pencatatan dan pembacaan data lokal tetap berjalan tanpa internet; data tetap ada setelah aplikasi dibuka kembali. Tidak ada proses login atau sinkronisasi yang diminta.

**Catatan:** Uji dari antarmuka memastikan aplikasi dapat dipakai offline, tetapi tidak membuktikan enkripsi berkas database secara langsung.

**Hasil:** __________  **Catatan:** ______________________________________

### U-27 — Tema terang/gelap dan skala teks

**Acuan:** NF-05, NF-06, NF-07

1. Ganti tema sistem ke mode terang, lalu mode gelap.
2. Periksa Dashboard, form, dialog, filter, laporan, dan Pengaturan pada kedua mode.
3. Ubah ukuran teks sistem dan periksa kembali layar utama.

**Hasil yang diharapkan:** Tema mengikuti pengaturan sistem; teks, ikon, dan kontrol tetap terbaca; skala teks mengikuti sistem sampai batas aplikasi.

**Hasil:** __________  **Catatan:** ______________________________________

### U-28 — Kecepatan alur dan kompatibilitas perangkat

**Acuan:** NF-01, NF-02, NF-04

1. Dari Dashboard, mulai pencatatan dan hitung ketukan hingga transaksi tersimpan.
2. Ukur waktu dari menekan Simpan sampai transaksi selesai disimpan.
3. Uji aplikasi pada Android 7.0/API 24 atau perangkat yang sesuai bila tersedia.
4. Ulangi uji startup dan pencatatan pada Samsung A26 5G.

**Hasil yang diharapkan:** Alur pencatatan selesai maksimal 3 ketukan sebagaimana didefinisikan spesifikasi; penyimpanan kurang dari 0,5 detik pada perangkat uji; aplikasi dapat dibuka dan digunakan pada Android API 24+. Catat tipe perangkat, versi Android, waktu ukur, dan hasil karena kinerja bergantung perangkat.

**Hasil:** __________  **Perangkat/versi Android:** ______________________
**Waktu simpan:** __________  **Catatan:** _______________________________

## Rekap hasil

| Status | Jumlah skenario |
|---|---:|
| Lulus | |
| Gagal | |
| Belum diuji | |

Untuk setiap kegagalan, catat ID skenario, langkah yang dilakukan, hasil aktual, hasil yang diharapkan, perangkat/versi Android, dan tangkapan layar atau log bila tersedia.
