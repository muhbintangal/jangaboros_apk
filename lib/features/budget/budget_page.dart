import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/amount_input_formatter.dart';
import '../../core/app_spacing.dart';
import '../../core/currency_format.dart';
import '../../data/models/budget.dart';
import '../../data/repositories/budget_repository.dart';
import '../dashboard/dashboard_controller.dart';

class BudgetPage extends StatefulWidget {
  const BudgetPage({super.key});

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    final budgetRepository = context.read<BudgetRepository>();
    final dashboardController = context.read<DashboardController>();
    try {
      await budgetRepository.simpan(
        Budget(
          bulan: now.month,
          tahun: now.year,
          batas: parseAmountInput(_amountController.text)!,
        ),
      );
      await dashboardController.load();
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final existing = context.read<DashboardController>().budget;
    if (_amountController.text.isEmpty && existing != null) {
      _amountController.text = formatAmountInput('${existing.batas}');
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Atur budget')),
      body: Padding(
        padding: AppSpacing.pagePadding,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Batas pengeluaran bulan ini (Rupiah)'),
              const SizedBox(height: AppSpacing.item),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [ThousandsSeparatorInputFormatter()],
                decoration: const InputDecoration(
                  prefixText: 'Rp ',
                  helperText: 'Contoh: 50.000',
                ),
                validator: (value) {
                  final amount = parseAmountInput(value);
                  if (amount == null || amount <= 0) {
                    return 'Budget harus lebih dari 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.fieldGap),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
              ),
              if (existing != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    'Budget saat ini: ${formatRupiah(existing.batas)}',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
