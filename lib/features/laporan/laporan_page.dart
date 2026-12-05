import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';

import '../../core/app_spacing.dart';
import '../../core/currency_format.dart';
import '../../data/models/transaksi.dart';
import '../../data/repositories/kategori_repository.dart';
import '../../data/repositories/transaksi_repository.dart';
import '../../services/pdf_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/gradient_card.dart';

class LaporanPage extends StatefulWidget {
  const LaporanPage({
    required this.onViewAllTransactions,
    this.refreshToken = 0,
    super.key,
  });

  final VoidCallback onViewAllTransactions;
  final int refreshToken;

  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  static const int _visibleTransactionLimit = 10;

  int _month = DateTime.now().month;
  int _year = DateTime.now().year;
  int _revision = 0;
  bool _exporting = false;

  @override
  void didUpdateWidget(covariant LaporanPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) _revision++;
  }

  Future<void> _selectMonth() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(_year, _month),
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month),
      helpText: 'Pilih bulan laporan',
    );
    if (selected != null) {
      setState(() {
        _month = selected.month;
        _year = selected.year;
        _revision++;
      });
    }
  }

  Future<void> _export() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Privasi berkas PDF',
      message: 'PDF berisi data keuangan pribadi. Berkas yang disimpan di folder umum dapat dibaca aplikasi lain.',
      confirmLabel: 'Pilih folder',
    );
    if (!confirmed || !mounted) return;
    setState(() => _exporting = true);
    try {
      final bytes = await context.read<PdfService>().buatLaporan(_month, _year);
      if (bytes == null) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Data kosong')));
        }
        return;
      }
      final monthText = _month.toString().padLeft(2, '0');
      final savedUri = await FilePicker.saveFile(
        fileName: 'Laporan_$_year-$monthText.pdf',
        bytes: bytes,
        mimeType: 'application/pdf',
        dialogTitle: 'Pilih folder penyimpanan PDF',
      );
      if (savedUri != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF berhasil disimpan: $savedUri')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _preview() async {
    final bytes = await context.read<PdfService>().buatLaporan(_month, _year);
    if (bytes == null) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Data kosong')));
      }
      return;
    }
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Transaksi>>(
    key: ValueKey(_revision),
    future: context.read<TransaksiRepository>().daftar(
      bulan: _month,
      tahun: _year,
    ),
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      final transactions = snapshot.data ?? [];
      final income = transactions
          .where((transaction) => transaction.jenis == 'pemasukan')
          .fold<int>(0, (total, transaction) => total + transaction.nominal);
      final expense = transactions
          .where((transaction) => transaction.jenis == 'pengeluaran')
          .fold<int>(0, (total, transaction) => total + transaction.nominal);
      return ListView(
        padding: AppSpacing.pagePadding,
        children: [
          GradientCard(
            child: ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text('Periode laporan'),
              subtitle: Text('$_month/$_year'),
              trailing: const Icon(Icons.edit_calendar),
              onTap: _selectMonth,
            ),
          ),
          const SizedBox(height: AppSpacing.item),
          if (transactions.isEmpty)
            const SizedBox(height: 200, child: EmptyState())
          else ...[
            _ReportLine(label: 'Total pemasukan', amount: income),
            _ReportLine(label: 'Total pengeluaran', amount: expense),
            _ReportLine(label: 'Selisih', amount: income - expense),
            const SizedBox(height: AppSpacing.section),
            OutlinedButton.icon(
              onPressed: _preview,
              icon: const Icon(Icons.preview),
              label: const Text('Pratinjau PDF'),
            ),
            const SizedBox(height: AppSpacing.compact),
            FilledButton.icon(
              onPressed: _exporting ? null : _export,
              icon: const Icon(Icons.picture_as_pdf),
              label: Text(_exporting ? 'Membuat PDF...' : 'Ekspor PDF'),
            ),
            const SizedBox(height: AppSpacing.section),
            Text(
              'Transaksi periode ini (maks. $_visibleTransactionLimit)',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.compact),
            FutureBuilder(
              future: context.read<KategoriRepository>().daftar(),
              builder: (context, categorySnapshot) {
                final names = {
                  for (final category in categorySnapshot.data ?? [])
                    category.id: category.nama,
                };
                return Column(
                  children:
                      transactions
                          .take(_visibleTransactionLimit)
                          .map<Widget>(
                            (transaction) => GradientCard(
                              child: ListTile(
                                title: Text(
                                  names[transaction.kategoriId] ?? 'Kategori',
                                ),
                                subtitle: Text(transaction.tanggal),
                                trailing: Text(
                                  formatRupiah(transaction.nominal),
                                ),
                              ),
                            ),
                          )
                          .toList()
                        ..add(
                          OutlinedButton.icon(
                            onPressed: widget.onViewAllTransactions,
                            icon: const Icon(Icons.receipt_long),
                            label: const Text('Lihat semua di Riwayat'),
                          ),
                        ),
                );
              },
            ),
          ],
        ],
      );
    },
  );
}

class _ReportLine extends StatelessWidget {
  const _ReportLine({required this.label, required this.amount});

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) => GradientCard(
    child: ListTile(title: Text(label), trailing: Text(formatRupiah(amount))),
  );
}
