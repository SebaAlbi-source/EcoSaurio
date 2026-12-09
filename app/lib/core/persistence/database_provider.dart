import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';
import 'database_key_store.dart';
import 'encrypted_executor.dart';

const databaseFileName = 'ecosaurio.db';

final databaseKeyStoreProvider = Provider<DatabaseKeyStore>(
  (ref) => DatabaseKeyStore(const FlutterSecureStorage()),
);

/// Base local cifrada, abierta una vez por ejecución.
final appDatabaseProvider = FutureProvider<AppDatabase>((ref) async {
  final directory = await getApplicationSupportDirectory();
  final file = File(p.join(directory.path, databaseFileName));
  final key = await ref
      .read(databaseKeyStoreProvider)
      .readOrCreate(databaseExists: file.existsSync());
  final database = AppDatabase(openEncryptedExecutor(file, key: key));
  ref.onDispose(database.close);
  return database;
});
