import 'package:sqflite_sqlcipher/sqflite.dart';

import '../models/budget.dart';

class BudgetRepository {
  BudgetRepository(this.database);

  final Database database;

  Future<Budget?> ambil(int bulan, int tahun) async {
    final rows = await database.query(
      'budget',
      where: 'bulan = ? AND tahun = ?',
      whereArgs: [bulan, tahun],
      limit: 1,
    );
    return rows.isEmpty ? null : Budget.fromMap(rows.first);
  }

  Future<void> simpan(Budget budget) async {
    if (budget.bulan < 1 || budget.bulan > 12 || budget.tahun < 2000) {
      throw ArgumentError('Bulan atau tahun tidak valid');
    }
    if (budget.batas <= 0) {
      throw FormatException('Budget harus lebih dari 0');
    }
    await database.insert(
      'budget',
      budget.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
