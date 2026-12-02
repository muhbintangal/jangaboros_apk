import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/amount_input_formatter.dart';
import '../../core/app_spacing.dart';
import '../../core/date_utils.dart';
import '../../core/validators.dart';
import '../../data/models/kategori.dart';
import '../../data/models/transaksi.dart';
import '../../data/repositories/kategori_repository.dart';
import '../../features/dashboard/dashboard_controller.dart';
import '../../services/budget_service.dart';
import '../../core/currency_format.dart';
import '../../widgets/empty_state.dart';
import 'transaksi_controller.dart';
import '../kategori/form_kategori_sheet.dart';

const _receiptOcrDiagnosticsEnabled = bool.fromEnvironment(
  'RECEIPT_OCR_DIAGNOSTICS',
);

class FormTransaksiPage extends StatefulWidget {
  const FormTransaksiPage({this.initial, super.key});

  final Transaksi? initial;

  @override
  State<FormTransaksiPage> createState() => _FormTransaksiPageState();
}

class _FormTransaksiPageState extends State<FormTransaksiPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  late DateTime _date;
  late String _jenis;
  int? _kategoriId;
  List<Kategori> _categories = [];
  bool _loading = true;
  bool _saving = false;
  bool _scanning = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _date = initial == null ? DateTime.now() : DateTime.parse(initial.tanggal);
    _jenis = initial?.jenis ?? 'pengeluaran';
    _kategoriId = initial?.kategoriId;
    _amountController.text = initial == null
        ? ''
        : formatAmountInput('${initial.nominal}');
    _noteController.text = initial?.catatan ?? '';
    _loadCategories();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final categories = await context.read<KategoriRepository>().daftar(
      jenis: _jenis,
      includeHidden: true,
    );
    if (mounted) {
      setState(() {
        _categories = categories
            .where(
              (category) => !category.isHidden || category.id == _kategoriId,
            )
            .toList();
        if (_kategoriId == null ||
            !_categories.any((category) => category.id == _kategoriId)) {
          _kategoriId = _categories.isEmpty ? null : _categories.first.id;
        }
        _loading = false;
      });
    }
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: 'Pilih tanggal transaksi',
    );
    if (selected != null) setState(() => _date = selected);
  }

  Future<void> _addCategory() async {
    final category = await showModalBottomSheet<Kategori>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FormKategoriSheet(initialType: _jenis),
    );
    if (category != null) {
      await _loadCategories();
      if (mounted) setState(() => _kategoriId = category.id);
    }
  }

  Future<void> _scanReceipt() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: AppSpacing.pagePadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_camera),
                title: const Text('Kamera'),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_library),
                title: const Text('Galeri'),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
              TextButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: const Text('Batal'),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null || !mounted) return;

    final controller = context.read<TransaksiController>();
    setState(() => _scanning = true);
    await controller.scanStruk(
      source,
      jenis: _jenis,
      nominalLama: parseAmountInput(_amountController.text),
    );
    if (!mounted) return;
    setState(() => _scanning = false);

    if (controller.statusScan == 'tidakTerbaca') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nominal tidak terbaca. Silakan isi manual.'),
        ),
      );
      if (_receiptOcrDiagnosticsEnabled) {
        final recognizedText = controller.teksOcrGagal?.trim();
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Teks OCR untuk diagnosis'),
            content: SingleChildScrollView(
              child: SelectableText(
                recognizedText == null || recognizedText.isEmpty
                    ? '(Tidak ada teks yang dikenali.)'
                    : recognizedText,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Tutup'),
              ),
            ],
          ),
        );
      }
      return;
    }
    if (controller.statusScan == 'gagal') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memindai struk. Silakan isi manual.'),
        ),
      );
      return;
    }
    if (controller.statusScan == 'dibatalkan') return;

    final result = controller.nominalHasilScan;
    if (result == null) return;
    if (controller.nominalSiapDiisi) {
      setState(() {
        _amountController.text = formatAmountInput('$result');
      });
      return;
    }
    if (!controller.perluKonfirmasiGanti) return;

    final oldAmount = controller.nominalKolomLama;
    final replace = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Ganti nominal ${formatRupiah(oldAmount ?? 0)} dengan '
          '${formatRupiah(result)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Pertahankan'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ganti'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (replace == true) {
      controller.gantiNominal();
      setState(() {
        _amountController.text = formatAmountInput('$result');
      });
    } else {
      controller.pertahankanNominal();
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_kategoriId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kategori terlebih dahulu')),
      );
      return;
    }
    setState(() => _saving = true);
    final transactionController = context.read<TransaksiController>();
    final budgetService = context.read<BudgetService>();
    final dashboardController = context.read<DashboardController>();
    try {
      final transaction = Transaksi(
        id: widget.initial?.id,
        jenis: _jenis,
        nominal: parseAmountInput(_amountController.text)!,
        tanggal: formatDate(_date),
        catatan: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        kategoriId: _kategoriId!,
      );
      await transactionController.simpan(transaction);
      if (!mounted) return;
      if (_jenis == 'pengeluaran') {
        final month = _date.month;
        final year = _date.year;
        final threshold = await budgetService.ambangTerlampaui(month, year);
        if (threshold != null && mounted) {
          await budgetService.tandaiTampil(month, year, threshold);
          if (!mounted) return;
          await showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Pengingat budget'),
              content: Text(
                threshold == 100
                    ? 'Pengeluaran bulan ini sudah mencapai budget.'
                    : 'Pengeluaran bulan ini sudah mencapai 80% budget.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Mengerti'),
                ),
              ],
            ),
          );
        }
      }
      if (!mounted) return;
      await dashboardController.load();
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.initial == null ? 'Tambah transaksi' : 'Ubah transaksi',
      ),
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : Form(
            key: _formKey,
            child: ListView(
              padding: AppSpacing.pagePadding,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'pengeluaran',
                      label: Text('Pengeluaran'),
                    ),
                    ButtonSegment(value: 'pemasukan', label: Text('Pemasukan')),
                  ],
                  selected: {_jenis},
                  onSelectionChanged: (value) async {
                    setState(() {
                      _jenis = value.first;
                      _kategoriId = null;
                      _loading = true;
                    });
                    await _loadCategories();
                  },
                ),
                const SizedBox(height: AppSpacing.fieldGap),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsSeparatorInputFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Nominal (Rupiah)',
                    prefixText: 'Rp ',
                    helperText: 'Contoh: 50.000',
                  ),
                  validator: validateAmount,
                ),
                if (_jenis == 'pengeluaran') ...[
                  const SizedBox(height: AppSpacing.fieldGap),
                  OutlinedButton.icon(
                    onPressed: _scanning ? null : _scanReceipt,
                    icon: _scanning
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.camera_alt),
                    label: Text(_scanning ? 'Memindai...' : 'Scan Struk'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.fieldGap),
                if (_categories.isEmpty)
                  const EmptyState(
                    message: 'Belum ada kategori. Tambahkan kategori baru.',
                  )
                else
                  DropdownButtonFormField<int>(
                    initialValue: _kategoriId,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                    ),
                    items: _categories
                        .map(
                          (category) => DropdownMenuItem(
                            value: category.id,
                            child: Text(category.nama),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _kategoriId = value),
                  ),
                TextButton.icon(
                  onPressed: _addCategory,
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah kategori'),
                ),
                const SizedBox(height: AppSpacing.compact),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tanggal'),
                  subtitle: Text(formatDate(_date)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _selectDate,
                ),
                const SizedBox(height: AppSpacing.item),
                TextFormField(
                  controller: _noteController,
                  maxLength: 200,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                    border: OutlineInputBorder(),
                  ),
                  validator: validateNote,
                ),
                if (validateDate(_date) != null)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Tanggal tidak boleh di masa depan',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                const SizedBox(height: AppSpacing.section),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Menyimpan...' : 'Simpan transaksi'),
                ),
              ],
            ),
          ),
  );
}
