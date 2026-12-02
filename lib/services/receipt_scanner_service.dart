import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import 'receipt_parser.dart';

class HasilScan {
  const HasilScan({required this.teks, required this.nominal});

  final String teks;
  final int? nominal;
}

class ReceiptScannerException implements Exception {
  const ReceiptScannerException();
}

typedef PickReceiptImage = Future<XFile?> Function(ImageSource source);
typedef ProcessReceiptImage = Future<String> Function(String filePath);
typedef CloseReceiptRecognizer = Future<void> Function();

String receiptTextInVisualOrder(RecognizedText recognizedText) {
  final lines = recognizedText.blocks.expand((block) => block.lines).toList();
  if (lines.isEmpty) return recognizedText.text;

  lines.sort((first, second) {
    final verticalOrder = first.boundingBox.center.dy.compareTo(
      second.boundingBox.center.dy,
    );
    if (verticalOrder != 0) return verticalOrder;
    return first.boundingBox.left.compareTo(second.boundingBox.left);
  });

  final orderedText = lines
      .map((line) => line.text)
      .where((text) => text.trim().isNotEmpty)
      .join('\n');
  return orderedText.isEmpty ? recognizedText.text : orderedText;
}

class ReceiptScannerService {
  ReceiptScannerService({
    ImagePicker? imagePicker,
    TextRecognizer? textRecognizer,
    ReceiptParser? receiptParser,
    PickReceiptImage? pickImage,
    ProcessReceiptImage? processImage,
    CloseReceiptRecognizer? closeRecognizer,
  }) : _imagePicker = imagePicker ?? ImagePicker(),
       // ignore: prefer_initializing_formals
       _textRecognizer = textRecognizer,
       _receiptParser = receiptParser ?? const ReceiptParser(),
       // ignore: prefer_initializing_formals
       _pickImage = pickImage,
       // ignore: prefer_initializing_formals
       _processImage = processImage,
       // ignore: prefer_initializing_formals
       _closeRecognizer = closeRecognizer;

  final ImagePicker _imagePicker;
  TextRecognizer? _textRecognizer;
  final ReceiptParser _receiptParser;
  final PickReceiptImage? _pickImage;
  final ProcessReceiptImage? _processImage;
  final CloseReceiptRecognizer? _closeRecognizer;

  Future<HasilScan?> scan(ImageSource sumber) async {
    XFile? photo;

    try {
      photo = _pickImage != null
          ? await _pickImage(sumber)
          : await _imagePicker.pickImage(
              source: sumber,
              maxWidth: 2400,
              maxHeight: 2400,
              imageQuality: 85,
              requestFullMetadata: false,
            );
      if (photo == null) return null;

      final text = _processImage != null
          ? await _processImage(photo.path)
          : await _processImageWithMlKit(photo);
      return HasilScan(
        teks: text,
        nominal: _receiptParser.ekstrakNominalTotal(text),
      );
    } on ReceiptScannerException {
      rethrow;
    } catch (_) {
      throw const ReceiptScannerException();
    } finally {
      if (photo != null) {
        try {
          final file = File(photo.path);
          if (await file.exists()) await file.delete();
        } catch (_) {}
      }
    }
  }

  Future<String> _processImageWithMlKit(XFile photo) async {
    final recognizer = _textRecognizer ??= TextRecognizer(
      script: TextRecognitionScript.latin,
    );
    try {
      final inputImage = InputImage.fromFilePath(photo.path);
      final result = await recognizer.processImage(inputImage);
      return receiptTextInVisualOrder(result);
    } catch (_) {
      final bytes = await photo.readAsBytes();
      final tempDirectory = await Directory.systemTemp.createTemp(
        'jangaboros_receipt_',
      );
      final tempFile = File('${tempDirectory.path}/receipt.jpg');

      try {
        await tempFile.writeAsBytes(bytes, flush: true);
        final inputImage = InputImage.fromFile(tempFile);
        final result = await recognizer.processImage(inputImage);
        return receiptTextInVisualOrder(result);
      } finally {
        if (await tempFile.exists()) await tempFile.delete();
        if (await tempDirectory.exists()) await tempDirectory.delete();
      }
    }
  }

  Future<void> dispose() async {
    if (_closeRecognizer != null) {
      await _closeRecognizer();
    } else if (_textRecognizer != null) {
      await _textRecognizer!.close();
      _textRecognizer = null;
    }
  }
}
