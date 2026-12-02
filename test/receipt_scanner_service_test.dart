import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jangaboros_apk/services/receipt_parser.dart';
import 'package:jangaboros_apk/services/receipt_scanner_service.dart';

void main() {
  test('orders OCR lines visually so the total label meets its amount', () {
    TextLine line(String text, double top, double left) => TextLine(
      text: text,
      elements: const [],
      boundingBox: Rect.fromLTWH(left, top, 80, 10),
      recognizedLanguages: const [],
      cornerPoints: const <Point<int>>[],
      confidence: null,
      angle: null,
    );

    final recognizedText = RecognizedText(
      text: 'TOTAL\nCASH\nRP 339.900\nRP 339 I00',
      blocks: [
        TextBlock(
          text: 'TOTAL\nCASH\nRP 339.900\nRP 339 I00',
          lines: [
            line('TOTAL', 100, 10),
            line('CASH', 120, 10),
            line('RP 339.900', 100, 180),
            line('RP 339 I00', 120, 180),
          ],
          boundingBox: Rect.fromLTWH(10, 100, 260, 30),
          recognizedLanguages: const [],
          cornerPoints: const <Point<int>>[],
        ),
      ],
    );

    final orderedText = receiptTextInVisualOrder(recognizedText);

    expect(orderedText, 'TOTAL\nRP 339.900\nCASH\nRP 339 I00');
    expect(const ReceiptParser().ekstrakNominalTotal(orderedText), 339900);
  });

  test('returns null when image selection is cancelled', () async {
    final service = ReceiptScannerService(pickImage: (_) async => null);

    expect(await service.scan(ImageSource.camera), isNull);
  });

  test('returns OCR text and parsed nominal', () async {
    final directory = await Directory.systemTemp.createTemp(
      'receipt_scanner_success',
    );
    final photo = File('${directory.path}/receipt.jpg');
    await photo.writeAsString('temporary');

    final service = ReceiptScannerService(
      pickImage: (_) async => XFile(photo.path),
      processImage: (_) async => 'TOTAL BAYAR Rp 125.000',
    );

    final result = await service.scan(ImageSource.gallery);

    expect(result?.teks, 'TOTAL BAYAR Rp 125.000');
    expect(result?.nominal, 125000);
    expect(await photo.exists(), isFalse);
  });

  test('deletes the temporary photo when OCR fails', () async {
    final directory = await Directory.systemTemp.createTemp(
      'receipt_scanner_error',
    );
    final photo = File('${directory.path}/receipt.jpg');
    await photo.writeAsString('temporary');

    final service = ReceiptScannerService(
      pickImage: (_) async => XFile(photo.path),
      processImage: (_) async => throw Exception('OCR failed'),
    );

    await expectLater(
      service.scan(ImageSource.camera),
      throwsA(isA<ReceiptScannerException>()),
    );
    expect(await photo.exists(), isFalse);
  });

  test('dispose closes the recognizer', () async {
    var wasClosed = false;
    final service = ReceiptScannerService(
      closeRecognizer: () async {
        wasClosed = true;
      },
    );

    await service.dispose();
    expect(wasClosed, isTrue);
  });
}
