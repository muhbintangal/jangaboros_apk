import 'package:flutter/foundation.dart';

import '../../data/models/budget.dart';
import '../../data/models/transaksi.dart';
import '../../data/repositories/budget_repository.dart';
import '../../data/repositories/transaksi_repository.dart';

class DashboardController extends ChangeNotifier {
  DashboardController({
    required this.transaksiRepository,
    required this.budgetRepository,
  });

  final TransaksiRepository transaksiRepository;
  final BudgetRepository budgetRepository;

  int pemasukan = 0;
  int pengeluaran = 0;
  Budget? budget;
  List<Transaksi> recentTransactions = [];
  bool hasTransactionToday = false;

  int get saldo => pemasukan - pengeluaran;
  int get sisaBudget => (budget?.batas ?? 0) - pengeluaran;
  double get progress =>
      budget == null ? 0 : (pengeluaran / budget!.batas).clamp(0.0, 1.0);

  Future<void> load() async {
    final now = DateTime.now();
    final month = now.month;
    final year = now.year;
    pemasukan = await transaksiRepository.totalJenis(month, year, 'pemasukan');
    pengeluaran = await transaksiRepository.totalPengeluaran(month, year);
    budget = await budgetRepository.ambil(month, year);
    hasTransactionToday = await transaksiRepository.adaTransaksiHariIni();
    recentTransactions = (await transaksiRepository.daftar(
      bulan: month,
      tahun: year,
    )).take(5).toList();
    notifyListeners();
  }
}
