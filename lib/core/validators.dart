import 'constants.dart';
import 'amount_input_formatter.dart';
import 'date_utils.dart';

String? validateAmount(String? value) {
  final trimmed = value?.trim() ?? '';
  if (trimmed.isEmpty) return 'Nominal wajib diisi';
  final amount = parseAmountInput(trimmed);
  if (amount == null) {
    return 'Desimal tidak diterima. Form hanya menerima angka bulat.';
  }
  if (amount <= 0) return 'Nominal harus lebih dari 0';
  return null;
}

String? validateDate(DateTime date, {DateTime? today}) {
  final currentDate = today ?? DateTime.now();
  if (formatDate(date).compareTo(formatDate(currentDate)) > 0) {
    return 'Tanggal tidak boleh di masa depan';
  }
  return null;
}

String? validateCategoryName(String? value, Iterable<String> existingNames) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Nama kategori wajib diisi';
  if (name.length > categoryNameMaxLength) return 'Maksimal 20 karakter';
  if (existingNames.any(
    (existing) => existing.toLowerCase() == name.toLowerCase(),
  )) {
    return 'Nama kategori sudah digunakan';
  }
  return null;
}

String? validateNote(String? value) {
  if ((value?.length ?? 0) > transactionNoteMaxLength) {
    return 'Catatan maksimal 200 karakter';
  }
  return null;
}
