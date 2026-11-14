import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../core/validators.dart';
import '../models/kategori.dart';

class KategoriRepository {
  KategoriRepository(this.database);

  final Database database;

  static String? validateName(String name, Iterable<String> existing) =>
      validateCategoryName(name, existing);

  static bool canDelete({required bool isDefault}) => !isDefault;

  static bool isValidReplacement(String sourceType, String targetType) =>
      sourceType == targetType;

  Future<List<Kategori>> daftar({
    String? jenis,
    bool includeHidden = true,
  }) async {
    final conditions = <String>[];
    final values = <Object>[];
    if (jenis != null) {
      conditions.add('jenis = ?');
      values.add(jenis);
    }
    if (!includeHidden) conditions.add('is_hidden = 0');
    final rows = await database.query(
      'kategori',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: values.isEmpty ? null : values,
      orderBy: 'nama COLLATE NOCASE',
    );
    return rows.map(Kategori.fromMap).toList();
  }

  Future<int> tambah(Kategori category) async {
    await _validateName(category.nama, category.jenis);
    return database.insert('kategori', category.toMap()..remove('id'));
  }

  Future<int> ubah(Kategori category) async {
    if (category.id == null) {
      throw ArgumentError.value(
        category.id,
        'id',
        'Kategori harus memiliki ID',
      );
    }
    await _validateName(
      category.nama,
      category.jenis,
      excludingId: category.id,
    );
    return database.update(
      'kategori',
      {
        'nama': category.nama.trim(),
        'ikon': category.ikon,
        'warna': category.warna,
      },
      where: 'id = ? AND is_default = 0',
      whereArgs: [category.id],
    );
  }

  Future<int> setTersembunyi(int id, bool hidden) => database.update(
    'kategori',
    {'is_hidden': hidden ? 1 : 0},
    where: 'id = ?',
    whereArgs: [id],
  );

  Future<int> jumlahTransaksi(int id) async {
    final rows = await database.rawQuery(
      'SELECT COUNT(*) AS total FROM transaksi WHERE kategori_id = ?',
      [id],
    );
    return rows.first['total'] as int;
  }

  Future<void> hapusDenganPemindahan({
    required int kategoriId,
    int? tujuanId,
  }) async {
    await database.transaction((txn) async {
      final sourceRows = await txn.query(
        'kategori',
        where: 'id = ?',
        whereArgs: [kategoriId],
      );
      if (sourceRows.isEmpty) throw StateError('Kategori tidak ditemukan');
      final source = Kategori.fromMap(sourceRows.first);
      if (!canDelete(isDefault: source.isDefault)) {
        throw StateError('Kategori bawaan tidak dapat dihapus');
      }

      final usage = await txn.rawQuery(
        'SELECT COUNT(*) AS total FROM transaksi WHERE kategori_id = ?',
        [kategoriId],
      );
      final usedCount = usage.first['total'] as int;
      if (usedCount > 0) {
        if (tujuanId == null) {
          throw StateError('Pilih kategori tujuan untuk memindahkan transaksi');
        }
        final targets = await txn.query(
          'kategori',
          where: 'id = ?',
          whereArgs: [tujuanId],
        );
        if (targets.isEmpty) {
          throw StateError('Kategori tujuan tidak ditemukan');
        }
        final target = Kategori.fromMap(targets.first);
        if (!isValidReplacement(source.jenis, target.jenis) ||
            target.id == source.id) {
          throw StateError('Kategori tujuan tidak sesuai');
        }
        await txn.update(
          'transaksi',
          {'kategori_id': tujuanId},
          where: 'kategori_id = ?',
          whereArgs: [kategoriId],
        );
      }
      await txn.delete('kategori', where: 'id = ?', whereArgs: [kategoriId]);
    });
  }

  Future<void> _validateName(
    String name,
    String jenis, {
    int? excludingId,
  }) async {
    final rows = await database.query(
      'kategori',
      columns: ['nama'],
      where: excludingId == null ? 'jenis = ?' : 'jenis = ? AND id != ?',
      whereArgs: excludingId == null ? [jenis] : [jenis, excludingId],
    );
    final error = validateName(name, rows.map((row) => row['nama'] as String));
    if (error != null) throw FormatException(error);
    if (jenis != 'pemasukan' && jenis != 'pengeluaran') {
      throw ArgumentError.value(jenis, 'jenis');
    }
  }
}
