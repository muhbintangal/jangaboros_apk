String formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

String firstDayOfMonth(int month, int year) =>
    '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-01';

String lastDayOfMonth(int month, int year) {
  final date = DateTime(year, month + 1, 0);
  return formatDate(date);
}
