import 'package:flutter_test/flutter_test.dart';
import 'package:jangaboros_apk/core/validators.dart';

void main() {
  group('validateAmount', () {
    test('requires a positive whole-number amount', () {
      expect(validateAmount(''), 'Nominal wajib diisi');
      expect(validateAmount('0'), 'Nominal harus lebih dari 0');
      expect(validateAmount('-2'), isNotNull);
      expect(validateAmount('1.5'), startsWith('Desimal tidak diterima'));
      expect(validateAmount('25000'), isNull);
      expect(validateAmount('25.000'), isNull);
    });
  });

  test('rejects future dates and accepts today', () {
    final today = DateTime(2026, 11, 13);
    expect(validateDate(DateTime(2026, 11, 14), today: today), isNotNull);
    expect(validateDate(today, today: today), isNull);
  });

  test('validates category names without case sensitivity', () {
    expect(validateCategoryName('  ', []), 'Nama kategori wajib diisi');
    expect(validateCategoryName('A' * 21, []), 'Maksimal 20 karakter');
    expect(
      validateCategoryName('mAKANAN', ['Makanan']),
      'Nama kategori sudah digunakan',
    );
    expect(validateCategoryName('Kesehatan', ['Makanan']), isNull);
    expect(validateCategoryName('A' * 20, []), isNull);
  });
}
