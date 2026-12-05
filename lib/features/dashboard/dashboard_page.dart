import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_spacing.dart';
import '../../core/currency_format.dart';
import '../../features/statistik/statistik_page.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/progress_budget.dart';
import '../budget/budget_page.dart';
import 'dashboard_controller.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({required this.onViewAllTransactions, super.key});

  final VoidCallback onViewAllTransactions;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    return RefreshIndicator(
      onRefresh: controller.load,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.pageTop,
          AppSpacing.pageHorizontal,
          AppSpacing.pageBottom + AppSpacing.floatingActionClearance,
        ),
        children: [
          if (!controller.hasTransactionToday)
            GradientCard(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.tertiaryContainer,
                  Theme.of(context).colorScheme.secondaryContainer,
                ],
              ),
              child: const ListTile(
                leading: Icon(Icons.edit_note),
                title: Text('Hari ini kamu belum mencatat transaksi.'),
              ),
            ),
          GradientCard(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.cardPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Saldo bulan ini',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.compact),
                  Text(
                    formatRupiah(controller.saldo),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.fieldGap),
                  _SummaryLine(
                    label: 'Pemasukan',
                    value: controller.pemasukan,
                    color: Colors.green,
                  ),
                  _SummaryLine(
                    label: 'Pengeluaran',
                    value: controller.pengeluaran,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ],
              ),
            ),
          ),
          GradientCard(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.cardPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Budget bulan ini',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const BudgetPage(),
                            ),
                          );
                          if (context.mounted) await controller.load();
                        },
                        child: const Text('Atur'),
                      ),
                    ],
                  ),
                  if (controller.budget == null)
                    const Text('Belum ada budget bulan ini')
                  else ...[
                    ProgressBudget(
                      spent: controller.pengeluaran,
                      limit: controller.budget!.batas,
                    ),
                    const SizedBox(height: AppSpacing.compact),
                    if (controller.sisaBudget >= 0)
                      Text(
                        'Sisa budget: ${formatRupiah(controller.sisaBudget)}',
                      ),
                  ],
                ],
              ),
            ),
          ),
          GradientCard(
            child: ListTile(
              leading: const Icon(Icons.pie_chart_outline),
              title: const Text('Statistik pengeluaran'),
              subtitle: const Text('Persentase per kategori bulan ini'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const StatistikPage()),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.section),
          Text(
            '5 transaksi terakhir',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.compact),
          if (controller.recentTransactions.isEmpty)
            const SizedBox(height: 120, child: EmptyState())
          else
            ...controller.recentTransactions.map(
              (transaction) => GradientCard(
                child: ListTile(
                  title: Text(
                    transaction.catatan?.isNotEmpty == true
                        ? transaction.catatan!
                        : transaction.jenis == 'pemasukan'
                        ? 'Pemasukan'
                        : 'Pengeluaran',
                  ),
                  subtitle: Text(transaction.tanggal),
                  trailing: Text(
                    '${transaction.jenis == 'pemasukan' ? '+' : '-'}${formatRupiah(transaction.nominal)}',
                  ),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.compact),
          OutlinedButton.icon(
            onPressed: onViewAllTransactions,
            icon: const Icon(Icons.receipt_long),
            label: const Text('Lihat semua di Riwayat'),
          ),
          const SizedBox(height: AppSpacing.item),
          Text(
            'Data keuangan tersimpan hanya di perangkat ini.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(formatRupiah(value), style: TextStyle(color: color)),
      ],
    ),
  );
}
