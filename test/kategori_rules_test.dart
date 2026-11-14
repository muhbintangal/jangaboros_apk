import 'package:flutter_test/flutter_test.dart';
import 'package:jangaboros_apk/data/repositories/kategori_repository.dart';

void main() {
  test('default categories cannot be deleted', () {
    expect(KategoriRepository.canDelete(isDefault: true), isFalse);
    expect(KategoriRepository.canDelete(isDefault: false), isTrue);
  });

  test('category replacement requires a matching transaction type', () {
    expect(
      KategoriRepository.isValidReplacement('pengeluaran', 'pengeluaran'),
      isTrue,
    );
    expect(
      KategoriRepository.isValidReplacement('pengeluaran', 'pemasukan'),
      isFalse,
    );
  });

  test('duplicate category names are checked case-insensitively', () {
    expect(
      KategoriRepository.validateName('belanja', ['Belanja']),
      'Nama kategori sudah digunakan',
    );
    expect(KategoriRepository.validateName('Hobi', ['Belanja']), isNull);
  });
}
