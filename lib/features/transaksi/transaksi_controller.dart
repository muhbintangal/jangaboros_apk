import 'package:flutter/foundation.dart';

import '../../data/models/transaksi.dart';
import '../../data/repositories/transaksi_repository.dart';

class TransaksiController extends ChangeNotifier {
  TransaksiController(this.repository);

  final TransaksiRepository repository;

  Future<void> simpan(Transaksi transaksi) async {
    if (transaksi.id == null) {
      await repository.tambah(transaksi);
    } else {
      await repository.ubah(transaksi);
    }
    notifyListeners();
  }

  Future<void> hapus(int id) async {
    await repository.hapus(id);
    notifyListeners();
  }
}
