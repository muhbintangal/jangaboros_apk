# Design: Aplikasi Pencatat Keuangan Harian Pribadi (JanganBoros)

Dokumen ini menjelaskan struktur folder, skema database, daftar kelas, dan navigasi. Kode harus mengikuti bagian ini. Jika perlu mengubah sesuatu di sini, perbarui dokumen ini dulu sebelum mengubah kode.

**Riwayat revisi**
- Revisi 1: versi awal.
- Revisi 2: penambahan scan struk (parser nominal, service OCR, integrasi form pengeluaran). Bagian yang berubah atau baru diberi tanda **[rev 2]**. Skema database tidak berubah.
- Revisi 3: penyesuaian bahasa visual aplikasi berdasarkan referensi pengguna; tidak mengubah struktur atau perilaku layar.
- Revisi 4: fallback parsing generik untuk nominal pengeluaran Rupiah bertanda minus pada screenshot digital tanpa label total.
- Revisi 5: penggunaan logo resmi pada splash screen.
- Revisi 6: latar splash screen diubah menjadi putih polos agar serasi dengan logo.
- Revisi 7: logo yang sama dijadikan ikon launcher Android dengan padding aman dan adaptive icon.

## 1. Struktur folder

```
janganboros_apk/
├── .github/
│   └── copilot-instructions.md
├── specs/
│   ├── requirements.md
│   ├── design.md
│   └── tasks.md
├── android/                       (dibuat flutter create)
├── lib/
│   ├── main.dart                  titik masuk, inisialisasi database dan notifikasi
│   ├── app.dart                   MaterialApp, tema terang dan gelap, rute
│   ├── core/
│   │   ├── constants.dart         ikon dan warna tetap, jam pengingat, ambang budget, kata kunci struk
│   │   ├── currency_format.dart   format Rupiah
│   │   ├── date_utils.dart        format YYYY-MM-DD, awal dan akhir bulan
│   │   └── validators.dart        validasi nominal dan nama kategori
│   ├── data/
│   │   ├── database/
│   │   │   ├── app_database.dart  buka database terenkripsi, PRAGMA foreign_keys
│   │   │   ├── schema.dart        SQL CREATE TABLE, trigger, data awal
│   │   │   └── key_store.dart     baca dan buat kunci di flutter_secure_storage
│   │   ├── models/
│   │   │   ├── transaksi.dart
│   │   │   ├── kategori.dart
│   │   │   └── budget.dart
│   │   └── repositories/
│   │       ├── transaksi_repository.dart
│   │       ├── kategori_repository.dart
│   │       ├── budget_repository.dart
│   │       └── alert_log_repository.dart
│   ├── services/
│   │   ├── budget_service.dart        hitung total, cek ambang, catat alert
│   │   ├── notification_service.dart  inisialisasi, izin, tampilkan notifikasi
│   │   ├── reminder_worker.dart       callback WorkManager pukul 18.00
│   │   ├── pdf_service.dart           buat dan simpan PDF laporan
│   │   ├── receipt_parser.dart        **[rev 2]** fungsi murni pencari nominal total dari teks. Tidak mengimpor paket ML Kit.
│   │   └── receipt_scanner_service.dart  **[rev 2]** ambil foto, jalankan OCR ML Kit, hapus foto sementara
│   ├── features/
│   │   ├── dashboard/             dashboard_page.dart, dashboard_controller.dart
│   │   ├── transaksi/             form_transaksi_page.dart, transaksi_controller.dart (berisi alur scan **[rev 2]**)
│   │   ├── kategori/              kategori_page.dart, form_kategori_sheet.dart, hapus_kategori_dialog.dart
│   │   ├── budget/                budget_page.dart
│   │   ├── riwayat/               riwayat_page.dart, filter_sheet.dart
│   │   ├── laporan/               laporan_page.dart
│   │   ├── statistik/             statistik_page.dart   (tambahan)
│   │   └── pengaturan/            pengaturan_page.dart  (info pengingat dan peringatan data)
│   └── widgets/
│       ├── progress_budget.dart
│       ├── kategori_chip.dart
│       ├── empty_state.dart
│       └── confirm_dialog.dart
├── test/
│   ├── budget_service_test.dart
│   ├── kategori_rules_test.dart
│   ├── validators_test.dart
│   └── receipt_parser_test.dart   **[rev 2]**
├── pubspec.yaml
└── README.md
```

Aturan folder:
- `data/` tidak boleh mengimpor `features/`.
- `features/` boleh memanggil `services/` dan `data/repositories/`.
- `widgets/` tidak boleh memanggil database.
- **[rev 2]** `receipt_parser.dart` tidak boleh mengimpor paket ML Kit atau `image_picker`. Hanya `receipt_scanner_service.dart` yang memakai kedua paket tersebut.
- **[rev 2]** `features/` tidak memanggil paket ML Kit secara langsung. Pemanggilan melalui `ReceiptScannerService`.

## 2. Paket yang dipakai

| Paket | Fungsi |
|---|---|
| `sqflite_sqlcipher` | SQLite terenkripsi |
| `flutter_secure_storage` | Menyimpan kunci enkripsi di Android Keystore |
| `flutter_local_notifications` | Menampilkan notifikasi |
| `workmanager` | Pengecekan harian pukul 18.00 di latar belakang |
| `permission_handler` | Meminta izin notifikasi (Android 13 ke atas) |
| `pdf` | Membuat dokumen PDF |
| `printing` | Pratinjau PDF |
| `file_picker` | Memilih folder simpan PDF |
| `provider` | State management |
| `fl_chart` | Grafik statistik (tambahan) |
| `intl` | Format tanggal dan angka |
| **[rev 2]** `google_mlkit_text_recognition` | Pengenalan teks pada foto struk, berjalan di perangkat |
| **[rev 2]** `image_picker` | Mengambil foto dari kamera atau memilih dari galeri |

Versi dipilih saat `flutter pub add`. Sebelum dipasang, cek di pub.dev bahwa paket mendukung Android minSdk 24 dan kompatibel dengan Gradle serta Kotlin proyek. **[rev 2]** Versi yang tercantum di panduan implementasi bersifat contoh dan wajib dicek ulang.

## 3. Skema database

Database bernama `keuangan.db`, dienkripsi dengan kunci dari `key_store.dart`. Backup Android untuk data aplikasi dinonaktifkan agar database terenkripsi tidak dipulihkan tanpa kunci Android Keystore yang cocok. **[rev 2]** Tidak ada perubahan skema pada revisi ini. Foto struk tidak disimpan di tabel mana pun.

```sql
PRAGMA foreign_keys = ON;

CREATE TABLE kategori (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    nama        TEXT    NOT NULL CHECK (length(trim(nama)) > 0 AND length(nama) <= 20),
    jenis       TEXT    NOT NULL CHECK (jenis IN ('pemasukan', 'pengeluaran')),
    ikon        TEXT    NOT NULL,
    warna       TEXT    NOT NULL,
    is_default  INTEGER NOT NULL DEFAULT 0 CHECK (is_default IN (0, 1)),
    is_hidden   INTEGER NOT NULL DEFAULT 0 CHECK (is_hidden IN (0, 1)),
    UNIQUE (nama, jenis)
);

CREATE TABLE transaksi (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    jenis        TEXT    NOT NULL CHECK (jenis IN ('pemasukan', 'pengeluaran')),
    nominal      INTEGER NOT NULL CHECK (nominal > 0),
    tanggal      TEXT    NOT NULL CHECK (tanggal GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'),
    catatan      TEXT    CHECK (catatan IS NULL OR length(catatan) <= 200),
    kategori_id  INTEGER NOT NULL,
    created_at   TEXT    NOT NULL DEFAULT (datetime('now', 'localtime')),
    FOREIGN KEY (kategori_id) REFERENCES kategori (id) ON DELETE RESTRICT
);

CREATE TABLE budget (
    id      INTEGER PRIMARY KEY AUTOINCREMENT,
    bulan   INTEGER NOT NULL CHECK (bulan BETWEEN 1 AND 12),
    tahun   INTEGER NOT NULL CHECK (tahun >= 2000),
    batas   INTEGER NOT NULL CHECK (batas > 0),
    UNIQUE (bulan, tahun)
);

CREATE TABLE alert_budget_log (
    bulan       INTEGER NOT NULL,
    tahun       INTEGER NOT NULL,
    ambang      INTEGER NOT NULL CHECK (ambang IN (80, 100)),
    tampil_pada TEXT    NOT NULL DEFAULT (datetime('now', 'localtime')),
    PRIMARY KEY (bulan, tahun, ambang)
);

CREATE INDEX idx_transaksi_tanggal  ON transaksi (tanggal);
CREATE INDEX idx_transaksi_kategori ON transaksi (kategori_id);

CREATE TRIGGER trg_transaksi_jenis_insert
BEFORE INSERT ON transaksi
WHEN (SELECT jenis FROM kategori WHERE id = NEW.kategori_id) <> NEW.jenis
BEGIN
    SELECT RAISE(ABORT, 'Jenis transaksi tidak sesuai dengan jenis kategori');
END;

CREATE TRIGGER trg_transaksi_jenis_update
BEFORE UPDATE OF jenis, kategori_id ON transaksi
WHEN (SELECT jenis FROM kategori WHERE id = NEW.kategori_id) <> NEW.jenis
BEGIN
    SELECT RAISE(ABORT, 'Jenis transaksi tidak sesuai dengan jenis kategori');
END;
```

Data awal kategori default (dimasukkan saat database pertama kali dibuat):

| nama | jenis | ikon | warna |
|---|---|---|---|
| Makanan | pengeluaran | restaurant | orange |
| Transportasi | pengeluaran | directions_car | blue |
| Belanja | pengeluaran | shopping_bag | pink |
| Tagihan | pengeluaran | receipt | red |
| Hiburan | pengeluaran | movie | purple |
| Lainnya | pengeluaran | more_horiz | grey |
| Gaji | pemasukan | payments | green |
| Kiriman | pemasukan | card_giftcard | teal |
| Lainnya | pemasukan | more_horiz | grey |

Kategori default memiliki `is_default = 1`.

## 4. Konstanta tetap (`core/constants.dart`)

- Ikon yang tersedia untuk kategori buatan pengguna (20 ikon): restaurant, directions_car, shopping_bag, receipt, movie, more_horiz, payments, card_giftcard, school, home, local_hospital, flight, sports_soccer, pets, phone_android, wifi, fitness_center, coffee, local_grocery_store, savings.
- Warna yang tersedia (8 warna): orange, blue, pink, red, purple, grey, green, teal.
- Jam pengingat: 18 (pukul 18.00).
- Ambang alert: 80 dan 100 (persen).
- Batas panjang nama kategori: 20. Batas panjang catatan: 200.
- **[rev 2]** Kata kunci total: `GRAND TOTAL`, `TOTAL BAYAR`, `TOTAL BELANJA`, `TOTAL`, `JUMLAH`, `TAGIHAN`.
- **[rev 2]** Kata pengecualian (baris yang memuatnya diabaikan): `SUBTOTAL`, `SUB TOTAL`, `TOTAL ITEM`, `TOTAL QTY`, `TOTAL HEMAT`.
- **[rev 2]** Jumlah baris lanjutan yang diperiksa jika baris kata kunci tidak memuat angka: 2.
- **[rev 2]** Rentang nominal hasil scan yang diterima: 1 sampai 999.999.999.
- **[rev 2]** Target waktu pengenalan teks per foto: 2 detik (lihat NF-08).

## 5. Daftar kelas dan tanggung jawab

### Model (`data/models/`)
- `Transaksi`: id, jenis, nominal (int), tanggal (String), catatan, kategoriId.
- `Kategori`: id, nama, jenis, ikon, warna, isDefault, isHidden.
- `Budget`: id, bulan, tahun, batas.

### Repository (`data/repositories/`)
- `TransaksiRepository`: tambah, ubah, hapus, daftar dengan filter, total pengeluaran bulan, cek ada transaksi hari ini.
- `KategoriRepository`: daftar, tambah, ubah, sembunyikan, hapus dengan pemindahan transaksi (dalam satu transaksi database), cek nama duplikat.
- `BudgetRepository`: ambil dan simpan budget per bulan.
- `AlertLogRepository`: cek dan catat alert per bulan dan ambang.

### Service (`services/`)
- `BudgetService`
  - `hitungSisa(bulan, tahun)`: batas dikurangi total pengeluaran.
  - `ambangTerlampaui(bulan, tahun)`: mengembalikan ambang tertinggi yang baru tercapai dan belum pernah ditampilkan (80, 100, atau null).
  - `tandaiTampil(bulan, tahun, ambang)`.
- `NotificationService`
  - `inisialisasi()`, `mintaIzin()`, `tampilkanPengingat()`.
- `ReminderWorker`
  - `jadwalHarian()`: daftar tugas periodik pukul 18.00 dengan WorkManager.
  - `jalankan()`: cek transaksi hari ini lalu tampilkan notifikasi bila perlu.
- `PdfService`
  - `buatLaporan(bulan, tahun)`: mengembalikan bytes PDF atau null jika data kosong.
- **[rev 2]** `ReceiptParser`
  - `int? ekstrakNominalTotal(String teks)`: mengembalikan nominal total terbesar dari teks struk, atau null jika tidak ada kandidat yang valid. Fungsi murni tanpa efek samping.
- **[rev 2]** `ReceiptScannerService`
  - `Future<HasilScan?> scan(ImageSource sumber)`: mengambil foto dari kamera atau galeri, menjalankan OCR, menghapus foto sementara, lalu mengembalikan `HasilScan`. Mengembalikan null jika pengguna membatalkan.
  - `dispose()`: menutup `TextRecognizer`. Dipanggil saat controller dibuang.
- **[rev 2]** `HasilScan` (kelas data kecil): `teks` (String), `nominal` (int?).

### Fitur (`features/`)
Setiap fitur memiliki halaman dan controller (`ChangeNotifier` dengan `provider`). Controller memanggil repository dan service, bukan database langsung.
- **[rev 2]** `TransaksiController.scanStruk(ImageSource sumber)`: memanggil `ReceiptScannerService.scan`, mengonversi nominal ke `int`, mengisi state nominal, dan menyimpan status pesan (`berhasil`, `tidakTerbaca`, `gagal`, `dibatalkan`). Hanya berjalan jika jenis transaksi = pengeluaran. Jika kolom nominal sudah berisi angka yang berbeda dari hasil scan, controller menandai kondisi ini (`perluKonfirmasiGanti`) dan menunggu pilihan pengguna dari halaman: `ganti` atau `pertahankan`. Halaman menampilkan pesan dan dialog sesuai status.

## 6. Aturan validasi

| Kondisi | Hasil |
|---|---|
| Nominal kosong | "Nominal wajib diisi" |
| Nominal 0 atau negatif | "Nominal harus lebih dari 0" |
| Nominal berisi desimal | Desimal tidak diterima. Form hanya menerima angka bulat. |
| Tanggal di masa depan | "Tanggal tidak boleh di masa depan" |
| Nama kategori kosong | "Nama kategori wajib diisi" |
| Nama kategori lebih dari 20 karakter | "Maksimal 20 karakter" |
| Nama kategori sudah ada di jenis yang sama | "Nama kategori sudah digunakan" |
| Hapus kategori dipakai transaksi tanpa tujuan | Tombol konfirmasi tidak aktif sampai tujuan dipilih |
| Tujuan pemindahan jenisnya berbeda | Tujuan tidak ditampilkan dalam daftar pilihan |
| Kategori default dihapus | Tombol hapus tidak tersedia. Yang tersedia: sembunyikan. |
| **[rev 2]** Scan: nominal tidak ditemukan | Kolom nominal tidak diubah. Pesan "Nominal tidak terbaca. Silakan isi manual." |
| **[rev 2]** Scan: nominal di luar 1 sampai 999.999.999 | Dianggap tidak terbaca. Sama seperti baris di atas. |
| **[rev 2]** Scan: error saat OCR atau pengambilan foto | Pesan "Gagal memindai struk. Silakan isi manual." Form tetap utuh. |
| **[rev 2]** Scan: pengguna membatalkan | Tidak ada perubahan pada form. |
| **[rev 2]** Jenis pemasukan dipilih | Tombol "Scan Struk" tidak ditampilkan. |
| **[rev 2]** Scan: kolom nominal kosong | Kolom langsung terisi hasil scan. Tidak ada dialog. |
| **[rev 2]** Scan: kolom berisi angka yang sama dengan hasil scan | Kolom tidak berubah. Tidak ada dialog. |
| **[rev 2]** Scan: kolom berisi angka berbeda dari hasil scan | Dialog "Ganti nominal Rp{lama} dengan Rp{baru}?" dengan tombol Ganti dan Pertahankan. Tombol Ganti mengisi kolom. Pertahankan, atau dialog ditutup, membiarkan kolom tetap. |

## 7. Alur alert budget (di dalam service)

```
setelah transaksi pengeluaran disimpan:
    total = totalPengeluaran(bulan, tahun)
    batas = budget(bulan, tahun)
    jika batas tidak ada: selesai
    jika total >= batas AND alert 100 belum tampil:
        tampilkan alert 100, catat
    jika total >= 0.8 * batas AND alert 80 belum tampil AND alert 100 belum tampil:
        tampilkan alert 80, catat
```

Aturan: alert 80 tidak tampil jika alert 100 bulan itu sudah pernah tampil.

## 8. Alur pengingat harian

```
pukul 18.00 (WorkManager):
    jika izin notifikasi tidak diberikan: selesai
    jika ada transaksi dengan tanggal = hari ini: selesai
    tampilkan notifikasi "Hari ini kamu belum mencatat. Segera catat!"
ketuk notifikasi: buka aplikasi di dashboard
```

WorkManager dijadwalkan ulang setiap kali aplikasi dibuka dan setelah HP dinyalakan ulang.

## 9. Alur scan struk **[rev 2]**

```
pengguna menekan "Scan Struk" di form pengeluaran:
    pilih sumber: Kamera | Galeri
    jika dibatalkan: selesai, form tidak berubah
    foto disimpan sementara di folder cache aplikasi
    hasil OCR foto menggunakan TextRecognizer (Latin)
    susun baris teks berdasarkan posisi visual: atas ke bawah, lalu kiri ke kanan
    teks = baris tersusun yang dipisahkan dengan newline
    hapus foto sementara (selalu, di blok finally, baik berhasil maupun gagal)
    jika OCR error: tampilkan "Gagal memindai struk. Silakan isi manual."
    nominal = ReceiptParser.ekstrakNominalTotal(teks)
    jika nominal null: tampilkan "Nominal tidak terbaca. Silakan isi manual."
    jika ada:
        jika kolom nominal kosong, atau nilainya sama dengan hasil scan:
            isi kolom nominal dengan int; tidak ada dialog
        jika kolom berisi angka berbeda:
            tampilkan dialog "Ganti nominal Rp{lama} dengan Rp{baru}?" (tombol Ganti, Pertahankan)
            Ganti: isi kolom dengan hasil scan
            Pertahankan atau dialog ditutup: kolom tidak berubah
    tidak ada penyimpanan otomatis; transaksi baru tersimpan saat pengguna menekan Simpan
```

### Aturan parsing nominal (`ReceiptParser`) **[rev 2]**

1. Ubah teks menjadi huruf besar dan pecah per baris.
2. Baris kandidat adalah baris yang memuat salah satu kata kunci total dan tidak memuat kata pengecualian.
3. Dalam setiap baris kandidat, cari angka dengan dua pola, dengan urutan berikut:
   - Pola ribuan standar: `\d{1,3}(?:[.,]\d{3})+`. Contoh cocok: `25.000`, `1.250.000`.
   - **[rev 2]** Untuk toleransi OCR struk thermal, pola ribuan juga menerima spasi di sekitar pemisah atau spasi sebagai pemisah kelompok tiga digit. Contoh: `339 . 900`, `339 900`, `1.250 . 000`. Spasi dan pemisah ribuan dibuang sebelum dikonversi.
   - Pola polos: `(?<!\d)\d{4,9}(?!\d)`. Dipakai hanya jika pola ribuan tidak cocok. Contoh: `25000`.
   - Bagian desimal seperti `,00` tidak ikut dicocokkan karena pola ribuan berhenti sebelum koma desimal. Angka dengan desimal dua digit seperti `25,50` tidak dicocokkan sama sekali, sehingga dilewati.
   - Pemisah `.` dan `,` pada pola ribuan dihapus sebelum dikonversi ke `int`.
4. Jika baris kata kunci tidak memuat angka, periksa hingga 2 baris berikutnya.
5. Kumpulkan semua kandidat nominal, lalu pilih yang terbesar.
6. Nilai di luar rentang 1 sampai 999.999.999 diabaikan.
7. Kata TUNAI tidak dipakai sebagai kata kunci.
8. Jika tidak ada nominal valid dari baris kata kunci total, cari nominal pengeluaran eksplisit dengan tanda minus tepat sebelum `Rp`, misalnya `-Rp9.000`. Hanya gunakan fallback ini jika tepat satu nilai unik berada dalam rentang yang diterima; beberapa kandidat berarti ambigu dan hasilnya null. Jangan mengambil angka tanpa penanda Rupiah, seperti ID transaksi, tanggal, atau nomor kartu.

Catatan: aturan ini menggantikan pendekatan pada panduan implementasi yang (a) mengambil kecocokan pertama, (b) menghapus semua pemisah termasuk bagian desimal, dan (c) memakai pola polos yang terlalu longgar.

ML Kit dapat mengembalikan teks per blok/kolom sehingga label `TOTAL` dan nominal di sebelah kanannya berjauhan dalam `RecognizedText.text`. Sebelum parsing, service meratakan baris dari semua blok lalu mengurutkannya berdasarkan titik tengah vertikal dan posisi horizontal. Ini menjaga label dan nominal yang berada pada baris visual sama tetap berdekatan.

Untuk APK diagnostik sementara, `RECEIPT_OCR_DIAGNOSTICS=true` dapat diaktifkan saat build. Jika nominal tidak ditemukan, aplikasi tetap menampilkan pesan sesuai F-42 lalu menampilkan teks OCR tersusun dalam dialog yang dapat dipilih. Teks hanya ditampilkan sementara di perangkat, tidak disimpan atau dikirim; jangan aktifkan pada rilis umum.

## 10. Navigasi

Navigasi bawah dengan empat tab: Dashboard, Riwayat, Laporan, Pengaturan. Tombol (+) mengapung di atas navigasi bawah pada dashboard dan riwayat.

Saat database lokal sedang disiapkan ketika aplikasi dibuka, tampilkan logo `assets/images/janganboros_logo_v6.png` dan tagline "Catat. Kelola. Hemat." pada latar putih polos agar menyatu dengan tampilan logo. Splash screen tidak menambahkan waktu tunggu buatan; setelah inisialisasi selesai, aplikasi langsung menampilkan halaman utama.

Ikon launcher Android menggunakan logo yang sama pada kanvas persegi putih. Ukuran raster tersedia untuk tiap density Android; Android 8 ke atas memakai adaptive icon dengan logo diperkecil di zona aman agar tidak terpotong oleh mask launcher.

| Halaman | Isi | Aksi |
|---|---|---|
| Dashboard | Total masuk, keluar, dan saldo bulan ini. Progress bar budget. Maksimal 5 transaksi terakhir. Banner jika hari ini belum mencatat. | (+) ke form transaksi. Ketuk transaksi untuk ubah. Tombol untuk membuka Riwayat lengkap. |
| Form transaksi | Toggle jenis, nominal, dropdown kategori, tombol "Tambah kategori", tanggal, catatan. **[rev 2]** Tombol "Scan Struk" (hanya jenis pengeluaran) dengan pilihan Kamera atau Galeri. | Simpan, Batal, Scan Struk |
| Riwayat | Daftar transaksi, filter bulan, rentang tanggal, kategori | Ketuk untuk ubah atau hapus |
| Budget (dari Dashboard) | Input batas bulanan, progress bar | Simpan |
| Kategori (dari Pengaturan) | Daftar kategori per jenis, tampil/sembunyi default | Tambah, ubah, hapus, sembunyikan |
| Laporan | Pilih bulan dan tahun, rekap lengkap, maksimal 10 transaksi pada daftar layar, pratinjau, Ekspor PDF | Ekspor; tombol untuk membuka Riwayat lengkap. Batas 10 hanya untuk daftar layar; ringkasan dan PDF tetap memakai semua transaksi periode. |
| Statistik (dari Laporan) | Diagram persentase per kategori | Pilih bulan |
| Pengaturan | Info pengingat pukul 18.00, peringatan data, tentang aplikasi | Buka pengaturan notifikasi Android |

## 11. Tampilan dan aksesibilitas
- Tema terang dan gelap mengikuti pengaturan sistem.
- **[rev 3]** Gaya visual memakai palet mint lembut dan hijau-teal, latar dan kartu bergradien halus, sudut komponen membulat, bayangan lembut, dan aksen kontras. Tema diterapkan tanpa mengubah struktur, urutan, atau perilaku layar.
- Progress bar budget: hijau di bawah 80%, kuning 80% sampai 99%, merah di 100% ke atas.
- Ukuran teks memakai skala font sistem, dibatasi 1,3.
- Target sentuh minimal 48 dp.
- Semua ikon kategori dengan label teks.
- **[rev 2]** Saat OCR berjalan, tampilkan indikator proses dan nonaktifkan tombol Scan Struk sampai proses selesai.
- **[rev 2]** Tata letak form pengeluaran: tombol "Scan Struk" berada tepat di bawah kolom nominal, lebar penuh, dengan ikon kamera. Saat ditekan, muncul bottom sheet dengan dua pilihan, "Kamera" dan "Galeri", masing-masing tinggi minimal 48 dp. Tombol Batal berada di bawah bottom sheet.

## 12. Pengujian
- Unit test untuk `BudgetService`, aturan kategori, dan validator.
- **[rev 2]** Unit test untuk `ReceiptParser` di `receipt_parser_test.dart`, minimal mencakup:
  - `TOTAL 25.000` menghasilkan 25000.
  - `TOTAL BAYAR Rp 1.250.000,00` menghasilkan 1250000.
  - `SUBTOTAL 30.000` disertai `TOTAL 27.500` menghasilkan 27500.
  - `TOTAL 10.000` dan `GRAND TOTAL 12.000` dalam teks yang sama menghasilkan 12000.
  - Nominal di baris di bawah kata kunci (sampai 2 baris) terbaca.
  - `TOTAL ITEM 3` tanpa nominal lain menghasilkan null.
  - `TOTAL 25,50` menghasilkan null.
  - Teks tanpa kata kunci menghasilkan null.
  - Kata `TUNAI` saja menghasilkan null.
- Uji manual di emulator dan di HP Android fisik untuk notifikasi, PDF, dan scan struk.
- **[rev 2]** Uji manual scan dengan minimal 10 struk berbeda: thermal pudar, foto miring, dari kamera, dari galeri, dan screenshot e-wallet. Hasil dicatat per struk.
- Hasil uji dicatat di `tasks_v2.md` dengan status Sesuai atau Tidak sesuai.
