import 'package:sqflite_sqlcipher/sqflite.dart';

class DatabaseSchema {
  static Future<void> create(Database database, int version) async {
    await database.execute('''
      CREATE TABLE kategori (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL CHECK (length(trim(nama)) > 0 AND length(nama) <= 20),
        jenis TEXT NOT NULL CHECK (jenis IN ('pemasukan', 'pengeluaran')),
        ikon TEXT NOT NULL,
        warna TEXT NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0 CHECK (is_default IN (0, 1)),
        is_hidden INTEGER NOT NULL DEFAULT 0 CHECK (is_hidden IN (0, 1)),
        UNIQUE (nama, jenis)
      )
    ''');
    await database.execute('''
      CREATE TABLE transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        jenis TEXT NOT NULL CHECK (jenis IN ('pemasukan', 'pengeluaran')),
        nominal INTEGER NOT NULL CHECK (nominal > 0),
        tanggal TEXT NOT NULL CHECK (
          tanggal GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'
        ),
        catatan TEXT CHECK (catatan IS NULL OR length(catatan) <= 200),
        kategori_id INTEGER NOT NULL,
        created_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
        FOREIGN KEY (kategori_id) REFERENCES kategori (id) ON DELETE RESTRICT
      )
    ''');
    await database.execute('''
      CREATE TABLE budget (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bulan INTEGER NOT NULL CHECK (bulan BETWEEN 1 AND 12),
        tahun INTEGER NOT NULL CHECK (tahun >= 2000),
        batas INTEGER NOT NULL CHECK (batas > 0),
        UNIQUE (bulan, tahun)
      )
    ''');
    await database.execute('''
      CREATE TABLE alert_budget_log (
        bulan INTEGER NOT NULL,
        tahun INTEGER NOT NULL,
        ambang INTEGER NOT NULL CHECK (ambang IN (80, 100)),
        tampil_pada TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
        PRIMARY KEY (bulan, tahun, ambang)
      )
    ''');
    await database.execute(
      'CREATE INDEX idx_transaksi_tanggal ON transaksi (tanggal)',
    );
    await database.execute(
      'CREATE INDEX idx_transaksi_kategori ON transaksi (kategori_id)',
    );
    await database.execute('''
      CREATE TRIGGER trg_transaksi_jenis_insert
      BEFORE INSERT ON transaksi
      WHEN (SELECT jenis FROM kategori WHERE id = NEW.kategori_id) <> NEW.jenis
      BEGIN
        SELECT RAISE(ABORT, 'Jenis transaksi tidak sesuai dengan jenis kategori');
      END
    ''');
    await database.execute('''
      CREATE TRIGGER trg_transaksi_jenis_update
      BEFORE UPDATE OF jenis, kategori_id ON transaksi
      WHEN (SELECT jenis FROM kategori WHERE id = NEW.kategori_id) <> NEW.jenis
      BEGIN
        SELECT RAISE(ABORT, 'Jenis transaksi tidak sesuai dengan jenis kategori');
      END
    ''');

    final defaults = [
      ['Makanan', 'pengeluaran', 'restaurant', 'orange'],
      ['Transportasi', 'pengeluaran', 'directions_car', 'blue'],
      ['Belanja', 'pengeluaran', 'shopping_bag', 'pink'],
      ['Tagihan', 'pengeluaran', 'receipt', 'red'],
      ['Hiburan', 'pengeluaran', 'movie', 'purple'],
      ['Lainnya', 'pengeluaran', 'more_horiz', 'grey'],
      ['Gaji', 'pemasukan', 'payments', 'green'],
      ['Kiriman', 'pemasukan', 'card_giftcard', 'teal'],
      ['Lainnya', 'pemasukan', 'more_horiz', 'grey'],
    ];
    final batch = database.batch();
    for (final row in defaults) {
      batch.insert('kategori', {
        'nama': row[0],
        'jenis': row[1],
        'ikon': row[2],
        'warna': row[3],
        'is_default': 1,
        'is_hidden': 0,
      });
    }
    await batch.commit(noResult: true);
  }
}
