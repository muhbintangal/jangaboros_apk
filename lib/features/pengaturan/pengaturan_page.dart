import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/app_spacing.dart';
import '../../data/repositories/kategori_repository.dart';
import '../../widgets/gradient_card.dart';
import '../kategori/kategori_page.dart';

class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: AppSpacing.pagePadding,
    children: [
      GradientCard(
        child: ListTile(
          leading: const Icon(Icons.notifications_active_outlined),
          title: const Text('Pengingat harian'),
          subtitle: const Text(
            'Setiap hari pukul 18.00. Jika belum ada transaksi, notifikasi akan muncul.',
          ),
        ),
      ),
      GradientCard(
        child: ListTile(
          leading: const Icon(Icons.notifications_outlined),
          title: const Text('Pengaturan notifikasi Android'),
          subtitle: const Text(
            'Atur izin notifikasi dari pengaturan perangkat.',
          ),
          trailing: const Icon(Icons.open_in_new),
          onTap: openAppSettings,
        ),
      ),
      GradientCard(
        child: ListTile(
          leading: const Icon(Icons.category_outlined),
          title: const Text('Kelola kategori'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => Provider<KategoriRepository>.value(
                value: context.read<KategoriRepository>(),
                child: const _CategoryPageRoute(),
              ),
            ),
          ),
        ),
      ),
      const GradientCard(
        child: ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('Tentang JanganBoros'),
          subtitle: Text(
            'Pencatat keuangan pribadi yang menyimpan data di perangkat.',
          ),
        ),
      ),
      const GradientCard(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.cardPadding),
          child: Text(
            'Peringatan: jika aplikasi dihapus atau HP hilang, seluruh data keuangan akan ikut hilang.',
          ),
        ),
      ),
    ],
  );
}

class _CategoryPageRoute extends StatelessWidget {
  const _CategoryPageRoute();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kategori')),
    body: KategoriPage(),
  );
}
