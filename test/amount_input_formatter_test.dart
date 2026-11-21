import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jangaboros_apk/core/amount_input_formatter.dart';
import 'package:jangaboros_apk/core/validators.dart';

void main() {
  group('amount input formatting', () {
    const formatter = ThousandsSeparatorInputFormatter();

    test('groups thousands and preserves the caret after the input', () {
      final formatted = formatter.formatEditUpdate(
        const TextEditingValue(),
        const TextEditingValue(
          text: '50000',
          selection: TextSelection.collapsed(offset: 5),
        ),
      );

      expect(formatted.text, '50.000');
      expect(formatted.selection.extentOffset, 6);
    });

    test('keeps the cursor position relative to entered digits', () {
      final formatted = formatter.formatEditUpdate(
        const TextEditingValue(
          text: '50.000',
          selection: TextSelection.collapsed(offset: 6),
        ),
        const TextEditingValue(
          text: '500.000',
          selection: TextSelection.collapsed(offset: 3),
        ),
      );

      expect(formatted.text, '500.000');
      expect(formatted.selection.extentOffset, 3);
    });

    test('parses grouped integer Rupiah and rejects invalid grouping', () {
      expect(parseAmountInput('50.000'), 50000);
      expect(validateAmount('50.000'), isNull);
      expect(parseAmountInput('5.00'), isNull);
      expect(validateAmount('5.00'), startsWith('Desimal tidak diterima'));
      expect(parseAmountInput(''), isNull);
    });
  });
}
