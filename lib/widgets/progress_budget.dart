import 'package:flutter/material.dart';

import '../core/app_spacing.dart';
import '../core/currency_format.dart';

class ProgressBudget extends StatelessWidget {
  const ProgressBudget({required this.spent, required this.limit, super.key});

  final int spent;
  final int limit;

  @override
  Widget build(BuildContext context) {
    if (limit <= 0) return const SizedBox.shrink();
    final ratio = spent / limit;
    final color = ratio >= 1
        ? Theme.of(context).colorScheme.error
        : ratio >= 0.8
        ? Colors.amber.shade800
        : Colors.green.shade700;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: ratio.clamp(0.0, 1.0),
          color: color,
          minHeight: 10,
          borderRadius: BorderRadius.circular(8),
        ),
        const SizedBox(height: AppSpacing.compact),
        if (ratio >= 1)
          Text(
            'Melebihi budget ${formatRupiah(spent - limit)}',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          )
        else
          Text('${formatRupiah(spent)} dari ${formatRupiah(limit)}'),
      ],
    );
  }
}
