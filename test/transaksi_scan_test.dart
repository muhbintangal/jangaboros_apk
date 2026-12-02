import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jangaboros_apk/features/transaksi/transaksi_controller.dart';
import 'package:jangaboros_apk/services/receipt_scanner_service.dart';

void main() {
  test('fills a result when the amount column is empty', () async {
    final directory = await Directory.systemTemp.createTemp(
      'transaksi_scan_empty',
    );
    final photo = File('${directory.path}/receipt.jpg');
    await photo.writeAsString('temporary');

    final scanner = ReceiptScannerService(
      pickImage: (_) async => XFile(photo.path),
      processImage: (_) async => 'TOTAL 25.000',
    );
    final controller = TransaksiController(
      null,
      receiptScannerService: scanner,
    );

    await controller.scanStruk(
      ImageSource.gallery,
      jenis: 'pengeluaran',
      nominalLama: null,
    );

    expect(controller.statusScan, 'berhasil');
    expect(controller.nominalHasilScan, 25000);
    expect(controller.nominalSiapDiisi, isTrue);
    expect(controller.perluKonfirmasiGanti, isFalse);
  });

  test('does not request replacement for the same amount', () async {
    final directory = await Directory.systemTemp.createTemp(
      'transaksi_scan_same',
    );
    final photo = File('${directory.path}/receipt.jpg');
    await photo.writeAsString('temporary');

    final scanner = ReceiptScannerService(
      pickImage: (_) async => XFile(photo.path),
      processImage: (_) async => 'TOTAL 25.000',
    );
    final controller = TransaksiController(
      null,
      receiptScannerService: scanner,
    );

    await controller.scanStruk(ImageSource.camera, nominalLama: 25000);

    expect(controller.nominalSiapDiisi, isFalse);
    expect(controller.perluKonfirmasiGanti, isFalse);
  });

  test('marks replacement confirmation for a different amount', () async {
    final directory = await Directory.systemTemp.createTemp(
      'transaksi_scan_conflict',
    );
    final photo = File('${directory.path}/receipt.jpg');
    await photo.writeAsString('temporary');

    final scanner = ReceiptScannerService(
      pickImage: (_) async => XFile(photo.path),
      processImage: (_) async => 'TOTAL 25.000',
    );
    final controller = TransaksiController(
      null,
      receiptScannerService: scanner,
    );

    await controller.scanStruk(ImageSource.gallery, nominalLama: 30000);

    expect(controller.perluKonfirmasiGanti, isTrue);
    controller.pertahankanNominal();
    expect(controller.nominalSiapDiisi, isFalse);
    expect(controller.perluKonfirmasiGanti, isFalse);
  });

  test(
    'cancellation and unreadable results do not replace the amount',
    () async {
      final cancelledScanner = ReceiptScannerService(
        pickImage: (_) async => null,
      );
      final cancelledController = TransaksiController(
        null,
        receiptScannerService: cancelledScanner,
      );
      await cancelledController.scanStruk(
        ImageSource.camera,
        nominalLama: 30000,
      );
      expect(cancelledController.statusScan, 'dibatalkan');
      expect(cancelledController.nominalSiapDiisi, isFalse);

      final directory = await Directory.systemTemp.createTemp(
        'transaksi_scan_unreadable',
      );
      final photo = File('${directory.path}/receipt.jpg');
      await photo.writeAsString('temporary');
      final unreadableScanner = ReceiptScannerService(
        pickImage: (_) async => XFile(photo.path),
        processImage: (_) async => 'Tidak ada total',
      );
      final unreadableController = TransaksiController(
        null,
        receiptScannerService: unreadableScanner,
      );
      await unreadableController.scanStruk(
        ImageSource.gallery,
        nominalLama: 30000,
      );
      expect(unreadableController.statusScan, 'tidakTerbaca');
      expect(unreadableController.teksOcrGagal, 'Tidak ada total');
    },
  );

  test('income type does not start the scanner', () async {
    var pickerCalled = false;
    final scanner = ReceiptScannerService(
      pickImage: (_) async {
        pickerCalled = true;
        return null;
      },
    );
    final controller = TransaksiController(
      null,
      receiptScannerService: scanner,
    );

    await controller.scanStruk(ImageSource.camera, jenis: 'pemasukan');

    expect(pickerCalled, isFalse);
  });
}
