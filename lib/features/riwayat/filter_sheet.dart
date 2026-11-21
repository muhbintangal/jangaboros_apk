import 'package:flutter/material.dart';

import '../../core/app_spacing.dart';
import '../../core/date_utils.dart';
import '../../data/models/kategori.dart';

class HistoryFilter {
  const HistoryFilter({
    this.bulan,
    this.tahun,
    this.tanggalMulai,
    this.tanggalSelesai,
    this.kategoriId,
  });

  final int? bulan;
  final int? tahun;
  final String? tanggalMulai;
  final String? tanggalSelesai;
  final int? kategoriId;
}

class FilterSheet extends StatefulWidget {
  const FilterSheet({
    required this.categories,
    required this.initial,
    super.key,
  });

  final List<Kategori> categories;
  final HistoryFilter initial;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late int? _month = widget.initial.bulan;
  late int? _year = widget.initial.tahun;
  late String? _startDate = widget.initial.tanggalMulai;
  late String? _endDate = widget.initial.tanggalSelesai;
  late int? _categoryId = widget.initial.kategoriId;

  Future<void> _selectMonth() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(_year ?? now.year, _month ?? now.month),
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month),
      helpText: 'Pilih bulan',
    );
    if (date != null) {
      setState(() {
        _month = date.month;
        _year = date.year;
        _startDate = null;
        _endDate = null;
      });
    }
  }

  Future<void> _selectRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: 'Pilih rentang tanggal',
    );
    if (range != null) {
      setState(() {
        _startDate = formatDate(range.start);
        _endDate = formatDate(range.end);
        _month = null;
        _year = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.pageTop,
        AppSpacing.pageHorizontal,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.pageTop,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Filter riwayat', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.item),
          OutlinedButton.icon(
            onPressed: _selectMonth,
            icon: const Icon(Icons.calendar_month),
            label: Text(
              _month == null ? 'Pilih bulan' : 'Bulan $_month/$_year',
            ),
          ),
          const SizedBox(height: AppSpacing.compact),
          OutlinedButton.icon(
            onPressed: _selectRange,
            icon: const Icon(Icons.date_range),
            label: Text(
              _startDate == null
                  ? 'Pilih rentang tanggal'
                  : '$_startDate – $_endDate',
            ),
          ),
          const SizedBox(height: AppSpacing.compact),
          DropdownButtonFormField<int?>(
            initialValue: _categoryId,
            decoration: const InputDecoration(labelText: 'Kategori'),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('Semua kategori'),
              ),
              ...widget.categories.map(
                (category) => DropdownMenuItem<int?>(
                  value: category.id,
                  child: Text(category.nama),
                ),
              ),
            ],
            onChanged: (value) => setState(() => _categoryId = value),
          ),
          const SizedBox(height: AppSpacing.item),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    _month = null;
                    _year = null;
                    _startDate = null;
                    _endDate = null;
                    _categoryId = null;
                  }),
                  child: const Text('Hapus filter'),
                ),
              ),
              const SizedBox(width: AppSpacing.item),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(
                    context,
                    HistoryFilter(
                      bulan: _month,
                      tahun: _year,
                      tanggalMulai: _startDate,
                      tanggalSelesai: _endDate,
                      kategoriId: _categoryId,
                    ),
                  ),
                  icon: const Icon(Icons.check),
                  label: const Text('Terapkan'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
