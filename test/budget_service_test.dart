import 'package:flutter_test/flutter_test.dart';
import 'package:jangaboros_apk/data/models/budget.dart';
import 'package:jangaboros_apk/data/repositories/alert_log_repository.dart';
import 'package:jangaboros_apk/data/repositories/budget_repository.dart';
import 'package:jangaboros_apk/data/repositories/transaksi_repository.dart';
import 'package:jangaboros_apk/services/budget_service.dart';

void main() {
  late _BudgetRepository budget;
  late _TransaksiRepository transactions;
  late _AlertRepository alerts;
  late BudgetService service;

  setUp(() {
    budget = _BudgetRepository(Budget(bulan: 11, tahun: 2026, batas: 100000));
    transactions = _TransaksiRepository();
    alerts = _AlertRepository();
    service = BudgetService(
      budgetRepository: budget,
      transaksiRepository: transactions,
      alertLogRepository: alerts,
    );
  });

  test('alerts at exactly 80 percent', () async {
    transactions.total = 80000;
    expect(await service.ambangTerlampaui(11, 2026), 80);
  });

  test('alerts at and above 100 percent', () async {
    transactions.total = 100000;
    expect(await service.ambangTerlampaui(11, 2026), 100);
    transactions.total = 120000;
    expect(await service.ambangTerlampaui(11, 2026), 100);
    alerts.shown.add((11, 2026, 100));
    expect(await service.ambangTerlampaui(11, 2026), isNull);
  });

  test(
    'each threshold is shown once and 100 percent suppresses 80 percent',
    () async {
      transactions.total = 80000;
      expect(await service.ambangTerlampaui(11, 2026), 80);
      await service.tandaiTampil(11, 2026, 80);
      expect(await service.ambangTerlampaui(11, 2026), isNull);
    },
  );

  test('a previously shown 100 percent alert suppresses an unshown 80 percent alert', () async {
    transactions.total = 100000;
    alerts.shown.add((11, 2026, 100));
    expect(await service.ambangTerlampaui(11, 2026), isNull);
  });

  test(
    'remaining budget can become negative without changing the amount',
    () async {
      transactions.total = 120000;
      expect(await service.hitungSisa(11, 2026), -20000);
    },
  );
}

class _BudgetRepository implements BudgetRepository {
  _BudgetRepository(this.value);
  final Budget value;

  @override
  Future<Budget?> ambil(int bulan, int tahun) async => value;

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TransaksiRepository implements TransaksiRepository {
  int total = 0;

  @override
  Future<int> totalPengeluaran(int bulan, int tahun) async => total;

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AlertRepository implements AlertLogRepository {
  final Set<(int, int, int)> shown = {};

  @override
  Future<bool> sudahTampil(int bulan, int tahun, int ambang) async =>
      shown.contains((bulan, tahun, ambang));

  @override
  Future<void> tandaiTampil(int bulan, int tahun, int ambang) async {
    shown.add((bulan, tahun, ambang));
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
