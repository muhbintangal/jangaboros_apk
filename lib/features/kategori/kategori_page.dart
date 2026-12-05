import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_spacing.dart';
import '../../data/models/kategori.dart';
import '../../data/repositories/kategori_repository.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/kategori_chip.dart';
import 'form_kategori_sheet.dart';
import 'hapus_kategori_dialog.dart';

class KategoriPage extends StatefulWidget {
  const KategoriPage({super.key});

  @override
  State<KategoriPage> createState() => _KategoriPageState();
}

class _KategoriPageState extends State<KategoriPage> {
  int _reloadKey = 0;

  Future<void> _openForm([Kategori? initial]) async {
    final result = await showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FormKategoriSheet(initial: initial),
    );
    if (result != null && mounted) setState(() => _reloadKey++);
  }

  Future<void> _toggleHidden(Kategori category) async {
    await context.read<KategoriRepository>().setTersembunyi(
      category.id!,
      !category.isHidden,
    );
    if (mounted) setState(() => _reloadKey++);
  }

  Future<void> _delete(Kategori category, List<Kategori> categories) async {
    final removed = await showDeleteCategoryDialog(
      context,
      kategori: category,
      repository: context.read<KategoriRepository>(),
      categories: categories,
    );
    if (removed && mounted) setState(() => _reloadKey++);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _openForm(),
      icon: const Icon(Icons.add),
      label: const Text('Tambah kategori'),
    ),
    body: FutureBuilder<List<Kategori>>(
      key: ValueKey(_reloadKey),
      future: context.read<KategoriRepository>().daftar(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final categories = snapshot.data ?? [];
        if (categories.isEmpty) return const EmptyState();
        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            AppSpacing.pageTop,
            AppSpacing.pageHorizontal,
            AppSpacing.floatingActionClearance + AppSpacing.pageBottom,
          ),
          children: [
            _section('Pengeluaran', categories, 'pengeluaran'),
            _section('Pemasukan', categories, 'pemasukan'),
          ],
        );
      },
    ),
  );

  Widget _section(String title, List<Kategori> all, String type) {
    final categories = all.where((category) => category.jenis == type).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.section,
            bottom: AppSpacing.item,
          ),
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ...categories.map(
          (category) => GradientCard(
            child: ListTile(
              leading: KategoriChip(kategori: category),
              title: Text(category.nama),
              subtitle: Text(
                category.isDefault
                    ? category.isHidden
                          ? 'Kategori bawaan · disembunyikan'
                          : 'Kategori bawaan'
                    : 'Kategori pribadi',
              ),
              trailing: PopupMenuButton<String>(
                tooltip: 'Aksi kategori',
                onSelected: (action) {
                  if (action == 'toggle') _toggleHidden(category);
                  if (action == 'edit') _openForm(category);
                  if (action == 'delete') _delete(category, all);
                },
                itemBuilder: (context) => [
                  if (category.isDefault)
                    PopupMenuItem(
                      value: 'toggle',
                      child: Text(
                        category.isHidden ? 'Tampilkan' : 'Sembunyikan',
                      ),
                    ),
                  if (!category.isDefault) ...[
                    const PopupMenuItem(value: 'edit', child: Text('Ubah')),
                    const PopupMenuItem(value: 'delete', child: Text('Hapus')),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
