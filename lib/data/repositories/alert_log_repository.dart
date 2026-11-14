import 'package:sqflite_sqlcipher/sqflite.dart';

class AlertLogRepository {
  AlertLogRepository(this.database);

  final Database database;

  Future<bool> sudahTampil(int bulan, int tahun, int ambang) async {
    final rows = await database.query(
      'alert_budget_log',
      columns: ['ambang'],
      where: 'bulan = ? AND tahun = ? AND ambang = ?',
      whereArgs: [bulan, tahun, ambang],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> tandaiTampil(int bulan, int tahun, int ambang) async {
    if (ambang != 80 && ambang != 100) {
      throw ArgumentError.value(ambang, 'ambang');
    }
    await database.insert('alert_budget_log', {
      'bulan': bulan,
      'tahun': tahun,
      'ambang': ambang,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }
}
