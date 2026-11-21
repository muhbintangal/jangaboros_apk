# Design: Aplikasi Pencatat Keuangan Harian Pribadi

Dokumen ini menjelaskan struktur folder, skema database, daftar kelas, dan navigasi. Kode harus mengikuti bagian ini. Jika perlu mengubah sesuatu di sini, perbarui dokumen ini dulu sebelum mengubah kode.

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
│   │   ├── constants.dart         ikon dan warna tetap, jam pengingat, ambang budget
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
│   │   ├── budget_service.dart    hitung total, cek ambang, catat alert
│   │   ├── notification_service.dart  inisialisasi, izin, tampilkan notifikasi
│   │   ├── reminder_worker.dart   callback WorkManager pukul 18.00
│   │   └── pdf_service.dart       buat dan simpan PDF laporan
│   ├── features/
│   │   ├── dashboard/             dashboard_page.dart, dashboard_controller.dart
│   │   ├── transaksi/             form_transaksi_page.dart, transaksi_controller.dart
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
│   └── validators_test.dart
├── pubspec.yaml
└── README.md
```

Aturan folder:
- `data/` tidak boleh mengimpor `features/`.
- `features/` boleh memanggil `services/` dan `data/repositories/`.
- `widgets/` tidak boleh memanggil database.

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

Versi dipilih saat `flutter pub add`. Sebelum dipasang, cek di pub.dev bahwa paket mendukung Android minSdk 23.

## 3. Skema database

Database bernama `keuangan.db`, dienkripsi dengan kunci dari `key_store.dart`.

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

### Fitur (`features/`)
Setiap fitur memiliki halaman dan controller (`ChangeNotifier` dengan `provider`). Controller memanggil repository dan service, bukan database langsung.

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

## 9. Navigasi

Navigasi bawah dengan empat tab: Dashboard, Riwayat, Laporan, Pengaturan. Tombol (+) mengapung di atas navigasi bawah pada dashboard dan riwayat.

Saat database lokal sedang disiapkan ketika aplikasi dibuka, tampilkan splash screen dengan judul “JanganBoros” dan tagline “Catat. Kelola. Hemat.”. Splash screen tidak menambahkan waktu tunggu buatan; setelah inisialisasi selesai, aplikasi langsung menampilkan halaman utama.

| Halaman | Isi | Aksi |
|---|---|---|
| Dashboard | Total masuk, keluar, dan saldo bulan ini. Progress bar budget. Maksimal 5 transaksi terakhir. Banner jika hari ini belum mencatat. | (+) ke form transaksi. Ketuk transaksi untuk ubah. Tombol untuk membuka Riwayat lengkap. |
| Form transaksi | Toggle jenis, nominal, dropdown kategori, tombol "Tambah kategori", tanggal, catatan | Simpan, Batal |
| Riwayat | Daftar transaksi, filter bulan, rentang tanggal, kategori | Ketuk untuk ubah atau hapus |
| Budget (dari Dashboard) | Input batas bulanan, progress bar | Simpan |
| Kategori (dari Pengaturan) | Daftar kategori per jenis, tampil/sembunyi default | Tambah, ubah, hapus, sembunyikan |
| Laporan | Pilih bulan dan tahun, rekap lengkap, maksimal 10 transaksi pada daftar layar, pratinjau, Ekspor PDF | Ekspor; tombol untuk membuka Riwayat lengkap. Batas 10 hanya untuk daftar layar; ringkasan dan PDF tetap memakai semua transaksi periode. |
| Statistik (dari Laporan) | Diagram persentase per kategori | Pilih bulan |
| Pengaturan | Info pengingat pukul 18.00, peringatan data, tentang aplikasi | Buka pengaturan notifikasi Android |

## 10. Tampilan dan aksesibilitas
- Tema terang dan gelap mengikuti pengaturan sistem.
- Progress bar budget: hijau di bawah 80%, kuning 80% sampai 99%, merah di 100% ke atas.
- Ukuran teks memakai skala font sistem, dibatasi 1,3.
- Target sentuh minimal 48 dp.
- Semua ikon kategori dengan label teks.

## 11. Pengujian
- Unit test untuk `BudgetService`, aturan kategori, dan validator.
- Uji manual di emulator dan di HP Android fisik untuk notifikasi dan PDF.
- Hasil uji dicatat di `tasks.md` dengan status Sesuai atau Tidak sesuai.
