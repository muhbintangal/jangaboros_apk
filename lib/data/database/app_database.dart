import 'package:sqflite_sqlcipher/sqflite.dart';

import 'key_store.dart';
import 'schema.dart';

class AppDatabase {
  AppDatabase({KeyStore? keyStore}) : _keyStore = keyStore ?? KeyStore();

  final KeyStore _keyStore;
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final key = await _keyStore.getOrCreateKey();
    final directory = await getDatabasesPath();
    _database = await openDatabase(
      '$directory/keuangan.db',
      password: key,
      version: 1,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: DatabaseSchema.create,
    );
    return _database!;
  }
}
