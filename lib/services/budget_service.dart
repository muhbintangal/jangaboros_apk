import '../core/constants.dart';
import '../data/models/budget.dart';
import '../data/repositories/alert_log_repository.dart';
import '../data/repositories/budget_repository.dart';
import '../data/repositories/transaksi_repository.dart';

class BudgetService {
  BudgetService({
    required this.budgetRepository,
    required this.transaksiRepository,
    required this.alertLogRepository,
  });

  final BudgetRepository budgetRepository;
  final TransaksiRepository transaksiRepository;
  final AlertLogRepository alertLogRepository;

  Future<int?> hitungSisa(int bulan, int tahun) async {
    final budget = await budgetRepository.ambil(bulan, tahun);
    if (budget == null) return null;
    final total = await transaksiRepository.totalPengeluaran(bulan, tahun);
    return budget.batas - total;
  }

  Future<int?> ambangTerlampaui(int bulan, int tahun) async {
    final budget = await budgetRepository.ambil(bulan, tahun);
    if (budget == null) return null;
    final total = await transaksiRepository.totalPengeluaran(bulan, tahun);
    if (total * 100 >= budget.batas * budgetExceededPercent &&
        !await alertLogRepository.sudahTampil(
          bulan,
          tahun,
          budgetExceededPercent,
        )) {
      return budgetExceededPercent;
    }
    final alert100Shown = await alertLogRepository.sudahTampil(
      bulan,
      tahun,
      budgetExceededPercent,
    );
    if (!alert100Shown &&
        total * 100 >= budget.batas * budgetWarningPercent &&
        !await alertLogRepository.sudahTampil(
          bulan,
          tahun,
          budgetWarningPercent,
        )) {
      return budgetWarningPercent;
    }
    return null;
  }

  Future<void> tandaiTampil(int bulan, int tahun, int ambang) =>
      alertLogRepository.tandaiTampil(bulan, tahun, ambang);

  Future<Budget?> getBudget(int bulan, int tahun) =>
      budgetRepository.ambil(bulan, tahun);
}
