import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_spacing.dart';
import '../../core/constants.dart';
import '../../data/models/kategori.dart';
import '../../data/repositories/kategori_repository.dart';

class FormKategoriSheet extends StatefulWidget {
  const FormKategoriSheet({this.initial, this.initialType, super.key});

  final Kategori? initial;
  final String? initialType;

  @override
  State<FormKategoriSheet> createState() => _FormKategoriSheetState();
}

class _FormKategoriSheetState extends State<FormKategoriSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _jenis;
  late String _ikon;
  late String _warna;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.nama ?? '');
    _jenis = initial?.jenis ?? widget.initialType ?? 'pengeluaran';
    _ikon = initial?.ikon ?? categoryIcons.first;
    _warna = initial?.warna ?? 'orange';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final repository = context.read<KategoriRepository>();
      final categories = await repository.daftar(jenis: _jenis);
      final duplicateNames = categories
          .where((category) => category.id != widget.initial?.id)
          .map((category) => category.nama);
      final name = _nameController.text.trim();
      final error = KategoriRepository.validateName(name, duplicateNames);
      if (error != null) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error)));
        }
        return;
      }
      if (widget.initial == null) {
        final id = await repository.tambah(
          Kategori(nama: name, jenis: _jenis, ikon: _ikon, warna: _warna),
        );
        if (mounted) {
          Navigator.pop(
            context,
            Kategori(
              id: id,
              nama: name,
              jenis: _jenis,
              ikon: _ikon,
              warna: _warna,
            ),
          );
        }
      } else {
        await repository.ubah(
          Kategori(
            id: widget.initial!.id,
            nama: name,
            jenis: _jenis,
            ikon: _ikon,
            warna: _warna,
          ),
        );
        if (mounted) Navigator.pop(context, true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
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
      child: Form(
        autovalidateMode: AutovalidateMode.onUserInteraction,
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(
              widget.initial == null ? 'Tambah kategori' : 'Ubah kategori',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.item),
            DropdownButtonFormField<String>(
              initialValue: _jenis,
              decoration: const InputDecoration(labelText: 'Jenis'),
              items: const [
                DropdownMenuItem(
                  value: 'pengeluaran',
                  child: Text('Pengeluaran'),
                ),
                DropdownMenuItem(value: 'pemasukan', child: Text('Pemasukan')),
              ],
              onChanged: widget.initial == null
                  ? (value) => setState(() => _jenis = value!)
                  : null,
            ),
            const SizedBox(height: AppSpacing.item),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nama kategori'),
              validator: (value) =>
                  KategoriRepository.validateName(value ?? '', const []),
            ),
            const SizedBox(height: AppSpacing.item),
            DropdownButtonFormField<String>(
              initialValue: _ikon,
              decoration: const InputDecoration(labelText: 'Ikon'),
              items: categoryIcons
                  .map(
                    (icon) => DropdownMenuItem(
                      value: icon,
                      child: Row(
                        children: [
                          Icon(categoryIconData[icon]),
                          const SizedBox(width: AppSpacing.compact),
                          Text(categoryIconLabels[icon] ?? icon),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _ikon = value!),
            ),
            const SizedBox(height: AppSpacing.item),
            DropdownButtonFormField<String>(
              initialValue: _warna,
              decoration: const InputDecoration(labelText: 'Warna'),
              items: categoryColors.keys
                  .map(
                    (colorName) => DropdownMenuItem(
                      value: colorName,
                      child: Row(
                        children: [
                          Icon(Icons.circle, color: categoryColors[colorName]),
                          const SizedBox(width: AppSpacing.compact),
                          Text(categoryColorLabels[colorName] ?? colorName),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _warna = value!),
            ),
            const SizedBox(height: AppSpacing.section),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Menyimpan...' : 'Simpan kategori'),
            ),
          ],
        ),
      ),
    ),
  );
}
