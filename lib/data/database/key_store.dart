import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class KeyStore {
  KeyStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _keyName = 'database_encryption_key';
  final FlutterSecureStorage _storage;

  Future<String> getOrCreateKey() async {
    final existingKey = await _storage.read(key: _keyName);
    if (existingKey != null) return existingKey;

    final random = Random.secure();
    final key = List<int>.generate(
      32,
      (_) => random.nextInt(256),
    ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    await _storage.write(key: _keyName, value: key);
    return key;
  }
}
