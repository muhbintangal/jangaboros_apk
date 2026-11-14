import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/currency_format.dart';
import '../data/repositories/kategori_repository.dart';
import '../data/repositories/transaksi_repository.dart';

class PdfService {
  PdfService({
    required this.transaksiRepository,
    required this.kategoriRepository,
  });

  final TransaksiRepository transaksiRepository;
  final KategoriRepository kategoriRepository;

  Future<Uint8List?> buatLaporan(int bulan, int tahun) async {
    final transactions = await transaksiRepository.daftar(
      bulan: bulan,
      tahun: tahun,
    );
    if (transactions.isEmpty) return null;
    final categories = await kategoriRepository.daftar();
    final categoryNames = {
      for (final category in categories) category.id!: category.nama,
    };
    final incomes = transactions
        .where((transaction) => transaction.jenis == 'pemasukan')
        .fold<int>(0, (total, transaction) => total + transaction.nominal);
    final expenses = transactions
        .where((transaction) => transaction.jenis == 'pengeluaran')
        .fold<int>(0, (total, transaction) => total + transaction.nominal);

    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text(
            'Laporan Keuangan $bulan/$tahun',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.Text('Total pemasukan: ${formatRupiah(incomes)}'),
          pw.Text('Total pengeluaran: ${formatRupiah(expenses)}'),
          pw.Text('Selisih: ${formatRupiah(incomes - expenses)}'),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Tanggal',
              'Jenis',
              'Kategori',
              'Nominal',
              'Catatan',
            ],
            data: transactions
                .map(
                  (transaction) => [
                    transaction.tanggal,
                    transaction.jenis == 'pemasukan'
                        ? 'Pemasukan'
                        : 'Pengeluaran',
                    categoryNames[transaction.kategoriId] ?? 'Kategori',
                    formatRupiah(transaction.nominal),
                    transaction.catatan ?? '-',
                  ],
                )
                .toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellAlignment: pw.Alignment.centerLeft,
          ),
        ],
      ),
    );
    return document.save();
  }
}
