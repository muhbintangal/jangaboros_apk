import 'package:flutter/material.dart';

import '../../data/models/kategori.dart';
import '../../data/repositories/kategori_repository.dart';

Future<bool> showDeleteCategoryDialog(
  BuildContext context, {
  required Kategori kategori,
  required KategoriRepository repository,
  required List<Kategori> categories,
}) async {
  if (kategori.isDefault) return false;
  final usageCount = await repository.jumlahTransaksi(kategori.id!);
  if (!context.mounted) return false;
  int? targetId;
  final possibleTargets = categories
      .where(
        (candidate) =>
            candidate.id != kategori.id &&
            candidate.jenis == kategori.jenis &&
            !candidate.isHidden,
      )
      .toList();
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: const Text('Hapus kategori'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              usageCount > 0
                  ? 'Kategori ini dipakai $usageCount transaksi. Pilih kategori tujuan.'
                  : 'Kategori ${kategori.nama} akan dihapus.',
            ),
            if (usageCount > 0) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: targetId,
                decoration: const InputDecoration(labelText: 'Pindahkan ke'),
                items: possibleTargets
                    .map(
                      (candidate) => DropdownMenuItem(
                        value: candidate.id,
                        child: Text(candidate.nama),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setDialogState(() => targetId = value),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: usageCount > 0 && targetId == null
                ? null
                : () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    ),
  );
  if (confirmed != true) return false;
  await repository.hapusDenganPemindahan(
    kategoriId: kategori.id!,
    tujuanId: targetId,
  );
  return true;
}
