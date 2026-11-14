import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class FirstRunNotice {
  FirstRunNotice({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _shownKey = 'first_run_data_loss_notice_shown';
  final FlutterSecureStorage _storage;

  Future<void> showIfRequired(BuildContext context) async {
    if (await _storage.read(key: _shownKey) == 'true' || !context.mounted) {
      return;
    }
    final acknowledged = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Simpan data hanya di perangkat'),
        content: const Text(
          'Data keuangan tersimpan di HP ini. Jika aplikasi dihapus atau HP hilang, data akan ikut hilang.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Saya mengerti'),
          ),
        ],
      ),
    );
    if (acknowledged == true) {
      await _storage.write(key: _shownKey, value: 'true');
    }
  }
}
