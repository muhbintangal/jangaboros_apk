import 'package:flutter/services.dart';

int? parseAmountInput(String? value) {
  final input = value?.trim() ?? '';
  if (input.isEmpty) return null;
  if (!RegExp(r'^\d+$').hasMatch(input) &&
      !RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(input)) {
    return null;
  }
  return int.tryParse(input.replaceAll('.', ''));
}

String formatAmountInput(String digits) {
  final groups = <String>[];
  for (var end = digits.length; end > 0; end -= 3) {
    final start = (end - 3).clamp(0, digits.length);
    groups.add(digits.substring(start, end));
  }
  return groups.reversed.join('.');
}

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  const ThousandsSeparatorInputFormatter();

  static final _nonDigit = RegExp(r'\D');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final selectionOffset = newValue.selection.isValid
        ? newValue.selection.extentOffset.clamp(0, newValue.text.length)
        : newValue.text.length;
    final digitsBeforeSelection = newValue.text
        .substring(0, selectionOffset)
        .replaceAll(_nonDigit, '')
        .length;
    final digits = newValue.text.replaceAll(_nonDigit, '');
    final formatted = formatAmountInput(digits);

    var offset = 0;
    var digitCount = 0;
    while (offset < formatted.length && digitCount < digitsBeforeSelection) {
      if (!_nonDigit.hasMatch(formatted[offset])) digitCount++;
      offset++;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
