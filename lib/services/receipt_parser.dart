import '../core/constants.dart';

class ReceiptParser {
  const ReceiptParser();

  static final RegExp _lineBreakPattern = RegExp(r'\r\n|\n|\r');
  static final RegExp _groupedAmountPattern = RegExp(
    r'\d{1,3}(?:(?:\s*[.,]\s*)|\s+)\d{3}(?:(?:(?:\s*[.,]\s*)|\s+)\d{3})*',
  );
  static final RegExp _explicitExpenseAmountPattern = RegExp(
    r'[-−]\s*RP\s*(\d{1,3}(?:(?:\s*[.,]\s*)|\s+)\d{3}(?:(?:(?:\s*[.,]\s*)|\s+)\d{3})*|\d{4,9}|\d{1,3})(?!\d)',
  );
  static final RegExp _plainAmountPattern = RegExp(r'(?<!\d)\d{4,9}(?!\d)');
  static final RegExp _thousandsSeparatorPattern = RegExp(r'[.,\s]');

  int? ekstrakNominalTotal(String teks) {
    final lines = teks.toUpperCase().split(_lineBreakPattern);
    final amounts = <int>[];

    for (var index = 0; index < lines.length; index++) {
      final line = lines[index];
      if (_containsAny(line, receiptExcludedKeywords) ||
          !_containsAny(line, receiptTotalKeywords)) {
        continue;
      }

      final lineAmounts = _extractAmounts(line);
      if (lineAmounts.isNotEmpty) {
        amounts.addAll(lineAmounts);
        continue;
      }

      for (
        var offset = 1;
        offset <= receiptContinuationLineLimit && index + offset < lines.length;
        offset++
      ) {
        final continuationLine = lines[index + offset];
        if (!_containsAny(continuationLine, receiptExcludedKeywords)) {
          amounts.addAll(_extractAmounts(continuationLine));
        }
      }
    }

    final validAmounts = amounts.where(_isValidAmount).toList();
    if (validAmounts.isEmpty) return _extractExplicitExpenseAmount(lines);

    int? largestAmount;
    for (final amount in validAmounts) {
      if (largestAmount != null && amount <= largestAmount) {
        continue;
      }
      largestAmount = amount;
    }

    return largestAmount;
  }

  int? _extractExplicitExpenseAmount(List<String> lines) {
    final candidates = <int>{};
    for (final line in lines) {
      for (final match in _explicitExpenseAmountPattern.allMatches(line)) {
        final value = match
            .group(1)!
            .replaceAll(_thousandsSeparatorPattern, '');
        final amount = int.tryParse(value);
        if (amount != null && _isValidAmount(amount)) candidates.add(amount);
      }
    }
    return candidates.length == 1 ? candidates.single : null;
  }

  bool _isValidAmount(int amount) =>
      amount >= receiptMinimumAmount && amount <= receiptMaximumAmount;

  List<int> _extractAmounts(String line) {
    final groupedMatches = _groupedAmountPattern.allMatches(line);
    if (groupedMatches.isNotEmpty) {
      return groupedMatches
          .map((match) {
            final value = match
                .group(0)!
                .replaceAll(_thousandsSeparatorPattern, '');
            return int.tryParse(value);
          })
          .whereType<int>()
          .toList();
    }

    return _plainAmountPattern
        .allMatches(line)
        .map((match) => int.tryParse(match.group(0)!))
        .whereType<int>()
        .toList();
  }

  bool _containsAny(String text, List<String> words) =>
      words.any(text.contains);
}
