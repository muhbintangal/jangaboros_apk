import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_spacing.dart';
import '../../core/constants.dart';
import '../../core/currency_format.dart';
import '../../data/models/transaksi.dart';
import '../../data/repositories/kategori_repository.dart';
import '../../data/repositories/transaksi_repository.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/gradient_card.dart';

class StatistikPage extends StatelessWidget {
  const StatistikPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Statistik pengeluaran')),
      body: FutureBuilder<List<Transaksi>>(
        future: context.read<TransaksiRepository>().daftar(
          bulan: now.month,
          tahun: now.year,
          jenis: 'pengeluaran',
        ),
        builder: (context, transactionSnapshot) {
          if (transactionSnapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final transactions = transactionSnapshot.data ?? [];
          if (transactions.isEmpty) return const EmptyState();
          return FutureBuilder(
            future: context.read<KategoriRepository>().daftar(),
            builder: (context, categorySnapshot) {
              if (categorySnapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final categories = {
                for (final category in categorySnapshot.data ?? [])
                  category.id: category,
              };
              final totals = <int, int>{};
              for (final transaction in transactions) {
                totals.update(
                  transaction.kategoriId,
                  (value) => value + transaction.nominal,
                  ifAbsent: () => transaction.nominal,
                );
              }
              final total = totals.values.fold<int>(
                0,
                (sum, value) => sum + value,
              );
              final entries = totals.entries.toList()
                ..sort((first, second) => second.value.compareTo(first.value));
              final colors = categoryColors.values.toList();
              return ListView(
                padding: AppSpacing.pagePadding,
                children: [
                  GradientCard(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.cardPadding),
                      child: SizedBox(
                        height: 240,
                        child: PieChart(
                          PieChartData(
                            sections: entries.indexed.map((entry) {
                              final index = entry.$1;
                              final item = entry.$2;
                              final percent = item.value * 100 / total;
                              return PieChartSectionData(
                                color:
                                    categoryColors[categories[item.key]
                                            ?.warna ??
                                        'grey'] ??
                                    colors[index % colors.length],
                                value: item.value.toDouble(),
                                title: '${percent.toStringAsFixed(0)}%',
                                radius: 90,
                                titleStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              );
                            }).toList(),
                            sectionsSpace: 2,
                            centerSpaceRadius: 30,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.item),
                  ...entries.map((entry) {
                    final category = categories[entry.key];
                    final percent = entry.value * 100 / total;
                    return GradientCard(
                      child: ListTile(
                        leading: Icon(
                          categoryIconData[category?.ikon] ?? Icons.category,
                          color: categoryColors[category?.warna] ?? Colors.grey,
                        ),
                        title: Text(category?.nama ?? 'Kategori'),
                        subtitle: Text('${percent.toStringAsFixed(1)}%'),
                        trailing: Text(formatRupiah(entry.value)),
                      ),
                    );
                  }),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
