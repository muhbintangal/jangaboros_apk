import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../data/models/kategori.dart';

class KategoriChip extends StatelessWidget {
  const KategoriChip({required this.kategori, super.key});

  final Kategori kategori;

  @override
  Widget build(BuildContext context) {
    final color = categoryColors[kategori.warna] ?? Colors.grey;
    return Chip(
      avatar: Icon(
        categoryIconData[kategori.ikon] ?? Icons.category,
        size: 18,
        color: color,
      ),
      label: Text(kategori.nama),
    );
  }
}
