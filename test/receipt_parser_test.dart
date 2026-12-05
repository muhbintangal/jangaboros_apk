import 'package:flutter_test/flutter_test.dart';
import 'package:jangaboros_apk/services/receipt_parser.dart';

void main() {
  const parser = ReceiptParser();

  group('ReceiptParser.ekstrakNominalTotal', () {
    test('parses a grouped amount', () {
      expect(parser.ekstrakNominalTotal('TOTAL 25.000'), 25000);
    });

    test('parses an OCR result with RP prefix', () {
      expect(parser.ekstrakNominalTotal('TOTAL RP 339.900'), 339900);
    });

    test(
      'parses one explicit negative Rupiah amount without a total label',
      () {
        const text = '''
RINCIAN TRANSAKSI
LAPAU NASI
-Rp9.000
ID TRANSAKSI ABC123456
DARI KANTONG UTAMA
SUMBER DANA 1234567890
TANGGAL DAN WAKTU 4 DESEMBER 2026, 15.10
BIAYA GRATIS
PAN MERCHANT 1234567890123456
PAN PELANGGAN 9876543210987654
''';

        expect(parser.ekstrakNominalTotal(text), 9000);
      },
    );

    test('does not use unrelated numbers without a total label', () {
      expect(
        parser.ekstrakNominalTotal(
          'ID TRANSAKSI 261204123456\n'
          'SUMBER DANA 109433651490\n'
          'BIAYA GRATIS\n'
          'PAN MERCHANT 9360091530363026332',
        ),
        isNull,
      );
    });

    test('rejects ambiguous multiple explicit negative amounts', () {
      expect(parser.ekstrakNominalTotal('-Rp9.000\n-Rp12.000'), isNull);
    });

    test('parses OCR spaces around the thousands separator', () {
      expect(parser.ekstrakNominalTotal('TOTAL RP 339 . 900'), 339900);
      expect(parser.ekstrakNominalTotal('TOTAL RP 1.250 . 000'), 1250000);
    });

    test('parses OCR spaces between thousands groups', () {
      expect(parser.ekstrakNominalTotal('TOTAL RP 339 900'), 339900);
      expect(parser.ekstrakNominalTotal('TOTAL RP 1 250 000'), 1250000);
    });

    test('parses Rupiah with decimal cents without the decimal part', () {
      expect(
        parser.ekstrakNominalTotal('TOTAL BAYAR Rp 1.250.000,00'),
        1250000,
      );
    });

    test('ignores subtotal and uses the total row', () {
      expect(
        parser.ekstrakNominalTotal('SUBTOTAL 30.000\nTOTAL 27.500'),
        27500,
      );
    });

    test('selects the largest total candidate', () {
      expect(
        parser.ekstrakNominalTotal('TOTAL 10.000\nGRAND TOTAL 12.000'),
        12000,
      );
    });

    test('finds an amount up to two lines below a total keyword', () {
      expect(
        parser.ekstrakNominalTotal('TOTAL\nPembayaran\nRp 1.250.000'),
        1250000,
      );
    });

    test('does not inspect more than two following lines', () {
      expect(
        parser.ekstrakNominalTotal('TOTAL\nInfo\nPembayaran\n25.000'),
        isNull,
      );
    });

    test('ignores every excluded total row', () {
      const excludedRows = [
        'SUBTOTAL 30.000',
        'SUB TOTAL 30.000',
        'TOTAL ITEM 30.000',
        'TOTAL QTY 30.000',
        'TOTAL HEMAT 30.000',
      ];

      for (final row in excludedRows) {
        expect(
          parser.ekstrakNominalTotal('$row\nGRAND TOTAL 27.500'),
          27500,
          reason: 'Should ignore "$row".',
        );
      }
    });

    test('does not parse a decimal amount', () {
      expect(parser.ekstrakNominalTotal('TOTAL 25,50'), isNull);
    });

    test('returns null when no total keyword exists', () {
      expect(parser.ekstrakNominalTotal('Barang 25.000\nBayar 30.000'), isNull);
    });

    test('does not treat cash as a total keyword', () {
      expect(parser.ekstrakNominalTotal('TUNAI 30.000'), isNull);
    });

    test('accepts only amounts within the specified range', () {
      expect(parser.ekstrakNominalTotal('TOTAL 999.999.999'), 999999999);
      expect(parser.ekstrakNominalTotal('TOTAL 1.000.000.000'), isNull);
    });
  });
}
