import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/models/transaksi.dart';
import '../../data/repositories/transaksi_repository.dart';
import '../../services/receipt_scanner_service.dart';

class TransaksiController extends ChangeNotifier {
  TransaksiController(
    this.repository, {
    ReceiptScannerService? receiptScannerService,
  }) : _receiptScannerService =
           receiptScannerService ?? ReceiptScannerService();

  final TransaksiRepository? repository;
  final ReceiptScannerService _receiptScannerService;

  bool sedangMemindai = false;
  String? statusScan;
  String? teksOcrGagal;
  int? nominalHasilScan;
  int? nominalKolomLama;
  bool perluKonfirmasiGanti = false;
  bool nominalSiapDiisi = false;

  Future<void> scanStruk(
    ImageSource sumber, {
    String jenis = 'pengeluaran',
    int? nominalLama,
  }) async {
    if (jenis != 'pengeluaran') return;

    sedangMemindai = true;
    statusScan = null;
    teksOcrGagal = null;
    nominalHasilScan = null;
    nominalKolomLama = nominalLama;
    perluKonfirmasiGanti = false;
    nominalSiapDiisi = false;
    notifyListeners();

    try {
      final hasil = await _receiptScannerService.scan(sumber);
      if (hasil == null) {
        statusScan = 'dibatalkan';
        return;
      }

      if (hasil.nominal == null) {
        teksOcrGagal = hasil.teks;
        statusScan = 'tidakTerbaca';
        return;
      }

      nominalHasilScan = hasil.nominal;
      statusScan = 'berhasil';
      if (nominalLama == null || nominalLama == 0) {
        nominalSiapDiisi = true;
      } else if (nominalLama == hasil.nominal) {
        nominalSiapDiisi = false;
      } else {
        perluKonfirmasiGanti = true;
      }
    } on ReceiptScannerException {
      statusScan = 'gagal';
      nominalHasilScan = null;
    } finally {
      sedangMemindai = false;
      notifyListeners();
    }
  }

  void gantiNominal() {
    if (nominalHasilScan == null) return;
    nominalSiapDiisi = true;
    perluKonfirmasiGanti = false;
    notifyListeners();
  }

  void pertahankanNominal() {
    nominalSiapDiisi = false;
    perluKonfirmasiGanti = false;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_receiptScannerService.dispose());
    super.dispose();
  }

  Future<void> simpan(Transaksi transaksi) async {
    final activeRepository = repository;
    if (activeRepository == null) {
      throw StateError('Repository transaksi tidak tersedia');
    }
    if (transaksi.id == null) {
      await activeRepository.tambah(transaksi);
    } else {
      await activeRepository.ubah(transaksi);
    }
    notifyListeners();
  }

  Future<void> hapus(int id) async {
    final activeRepository = repository;
    if (activeRepository == null) {
      throw StateError('Repository transaksi tidak tersedia');
    }
    await activeRepository.hapus(id);
    notifyListeners();
  }
}
