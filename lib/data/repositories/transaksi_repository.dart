import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../core/date_utils.dart';
import '../../core/validators.dart';
import '../models/transaksi.dart';

class TransaksiRepository {
  TransaksiRepository(this.database);

  final Database database;

  Future<int> tambah(Transaksi transaksi) async {
    _validate(transaksi);
    return database.insert('transaksi', transaksi.toMap());
  }

  Future<int> ubah(Transaksi transaksi) async {
    _validate(transaksi);
    if (transaksi.id == null) {
      throw ArgumentError.value(
        transaksi.id,
        'id',
        'Transaksi harus memiliki ID',
      );
    }
    return database.update(
      'transaksi',
      transaksi.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [transaksi.id],
    );
  }

  Future<int> hapus(int id) =>
      database.delete('transaksi', where: 'id = ?', whereArgs: [id]);

  Future<List<Transaksi>> daftar({
    int? bulan,
    int? tahun,
    String? tanggalMulai,
    String? tanggalSelesai,
    int? kategoriId,
    String? jenis,
  }) async {
    final conditions = <String>[];
    final values = <Object>[];
    if (bulan != null && tahun != null) {
      conditions.add('tanggal BETWEEN ? AND ?');
      values
        ..add(firstDayOfMonth(bulan, tahun))
        ..add(lastDayOfMonth(bulan, tahun));
    }
    if (tanggalMulai != null) {
      conditions.add('tanggal >= ?');
      values.add(tanggalMulai);
    }
    if (tanggalSelesai != null) {
      conditions.add('tanggal <= ?');
      values.add(tanggalSelesai);
    }
    if (kategoriId != null) {
      conditions.add('kategori_id = ?');
      values.add(kategoriId);
    }
    if (jenis != null) {
      conditions.add('jenis = ?');
      values.add(jenis);
    }
    final rows = await database.query(
      'transaksi',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: values.isEmpty ? null : values,
      orderBy: 'tanggal DESC, id DESC',
    );
    return rows.map(Transaksi.fromMap).toList();
  }

  Future<int> totalPengeluaran(int bulan, int tahun) async {
    final rows = await database.rawQuery(
      '''
      SELECT COALESCE(SUM(nominal), 0) AS total
      FROM transaksi
      WHERE jenis = 'pengeluaran' AND tanggal BETWEEN ? AND ?
      ''',
      [firstDayOfMonth(bulan, tahun), lastDayOfMonth(bulan, tahun)],
    );
    return rows.first['total'] as int;
  }

  Future<int> totalJenis(int bulan, int tahun, String jenis) async {
    final rows = await database.rawQuery(
      '''
      SELECT COALESCE(SUM(nominal), 0) AS total
      FROM transaksi
      WHERE jenis = ? AND tanggal BETWEEN ? AND ?
      ''',
      [jenis, firstDayOfMonth(bulan, tahun), lastDayOfMonth(bulan, tahun)],
    );
    return rows.first['total'] as int;
  }

  Future<bool> adaTransaksiHariIni({DateTime? today}) async {
    final date = formatDate(today ?? DateTime.now());
    final rows = await database.query(
      'transaksi',
      columns: ['id'],
      where: 'tanggal = ?',
      whereArgs: [date],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<int> jumlahKategori(int kategoriId) async {
    final rows = await database.rawQuery(
      'SELECT COUNT(*) AS total FROM transaksi WHERE kategori_id = ?',
      [kategoriId],
    );
    return rows.first['total'] as int;
  }

  void _validate(Transaksi transaksi) {
    final amountError = validateAmount(transaksi.nominal.toString());
    final dateError = validateDate(DateTime.parse(transaksi.tanggal));
    final noteError = validateNote(transaksi.catatan);
    if (amountError != null) throw FormatException(amountError);
    if (dateError != null) throw FormatException(dateError);
    if (noteError != null) throw FormatException(noteError);
  }
}
