import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_spacing.dart';
import '../../core/currency_format.dart';
import '../../data/models/kategori.dart';
import '../../data/models/transaksi.dart';
import '../../data/repositories/kategori_repository.dart';
import '../../data/repositories/transaksi_repository.dart';
import '../../features/dashboard/dashboard_controller.dart';
import '../../features/transaksi/form_transaksi_page.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/gradient_card.dart';
import 'filter_sheet.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({this.refreshToken = 0, super.key});

  final int refreshToken;

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  int? _month;
  int? _year;
  String? _startDate;
  String? _endDate;
  int? _categoryId;
  int _revision = 0;

  @override
  void didUpdateWidget(covariant RiwayatPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) _revision++;
  }

  Future<List<Transaksi>> _transactions() =>
      context.read<TransaksiRepository>().daftar(
        bulan: _month,
        tahun: _year,
        tanggalMulai: _startDate,
        tanggalSelesai: _endDate,
        kategoriId: _categoryId,
      );

  Future<void> _showFilters() async {
    final categories = await context.read<KategoriRepository>().daftar();
    if (!mounted) return;
    final filter = await showModalBottomSheet<HistoryFilter>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FilterSheet(
        categories: categories,
        initial: HistoryFilter(
          bulan: _month,
          tahun: _year,
          tanggalMulai: _startDate,
          tanggalSelesai: _endDate,
          kategoriId: _categoryId,
        ),
      ),
    );
    if (filter != null && mounted) {
      setState(() {
        _month = filter.bulan;
        _year = filter.tahun;
        _startDate = filter.tanggalMulai;
        _endDate = filter.tanggalSelesai;
        _categoryId = filter.kategoriId;
        _revision++;
      });
    }
  }

  Future<void> _edit(Transaksi transaction) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => FormTransaksiPage(initial: transaction),
      ),
    );
    if (mounted) {
      setState(() => _revision++);
      await context.read<DashboardController>().load();
    }
  }

  Future<void> _delete(Transaksi transaction) async {
    final transactionRepository = context.read<TransaksiRepository>();
    final dashboardController = context.read<DashboardController>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus transaksi',
      message: 'Transaksi ini akan dihapus permanen. Lanjutkan?',
    );
    if (confirmed && mounted) {
      await transactionRepository.hapus(transaction.id!);
      if (!mounted) return;
      setState(() => _revision++);
      await dashboardController.load();
    }
  }

  bool get _hasActiveFilter =>
      _month != null ||
      _startDate != null ||
      _endDate != null ||
      _categoryId != null;

  String get _activeFilterSummary {
    final parts = <String>[];
    if (_month != null && _year != null) {
      parts.add('Bulan $_month/$_year');
    }
    if (_startDate != null || _endDate != null) {
      parts.add('Rentang $_startDate – $_endDate');
    }
    if (_categoryId != null) parts.add('Kategori dipilih');
    return parts.join(' · ');
  }

  void _clearFilters() {
    setState(() {
      _month = null;
      _year = null;
      _startDate = null;
      _endDate = null;
      _categoryId = null;
      _revision++;
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.compact,
          AppSpacing.pageHorizontal,
          AppSpacing.compact,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_hasActiveFilter)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.compact),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Filter aktif: $_activeFilterSummary',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    TextButton(
                      onPressed: _clearFilters,
                      child: const Text('Hapus'),
                    ),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: _showFilters,
                icon: const Icon(Icons.filter_list),
                label: const Text('Filter'),
              ),
            ),
          ],
        ),
      ),
      Expanded(
        child: FutureBuilder<List<Transaksi>>(
          key: ValueKey(_revision),
          future: _transactions(),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final transactions = snapshot.data ?? [];
            if (transactions.isEmpty) {
              return EmptyState(
                message: _hasActiveFilter
                    ? 'Tidak ada transaksi yang sesuai dengan filter.'
                    : 'Data kosong',
              );
            }
            return FutureBuilder<List<Kategori>>(
              future: context.read<KategoriRepository>().daftar(),
              builder: (context, categorySnapshot) {
                final categories = {
                  for (final category in categorySnapshot.data ?? [])
                    category.id: category.nama,
                };
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageHorizontal,
                    AppSpacing.compact,
                    AppSpacing.pageHorizontal,
                    AppSpacing.floatingActionClearance + AppSpacing.pageBottom,
                  ),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final transaction = transactions[index];
                    return GradientCard(
                      child: ListTile(
                        onTap: () => _edit(transaction),
                        title: Text(
                          categories[transaction.kategoriId] ?? 'Kategori',
                        ),
                        subtitle: Text(
                          '${transaction.tanggal}${transaction.catatan == null ? '' : ' · ${transaction.catatan}'}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${transaction.jenis == 'pemasukan' ? '+' : '-'}${formatRupiah(transaction.nominal)}',
                            ),
                            PopupMenuButton<String>(
                              tooltip: 'Aksi transaksi',
                              onSelected: (action) => action == 'edit'
                                  ? _edit(transaction)
                                  : _delete(transaction),
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Ubah'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Hapus'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    ],
  );
}
