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

/// Archivos de la base local en el teléfono.
class DatabaseFiles {
  const DatabaseFiles(this._directory);

  /// Carpeta de soporte de la app (no visible para el usuario).
  final Future<Directory> Function() _directory;

  /// Archivos auxiliares que SQLite puede dejar junto a la base.
  static const _suffixes = ['', '-wal', '-shm', '-journal'];

  Future<File> main() async =>
      File(p.join((await _directory()).path, databaseFileName));

  /// Borra la base y sus archivos auxiliares (US-26).
  Future<void> deleteAll() async {
    final base = (await main()).path;
    for (final suffix in _suffixes) {
      final file = File('$base$suffix');
      if (file.existsSync()) await file.delete();
    }
  }
}

final databaseFilesProvider = Provider<DatabaseFiles>(
  (ref) => const DatabaseFiles(getApplicationSupportDirectory),
);

/// Cierre de la base anterior, si se está cerrando.
Future<void>? _closingDatabase;

/// Tiempo máximo que se espera el cierre de la base anterior antes de abrir
/// la nueva. Su conexión ya está cerrada (ver `DataEraser`); esto solo evita
/// que dos instancias convivan mientras Drift termina de liberarla.
const _closeWait = Duration(seconds: 2);

/// Base local cifrada, abierta una vez por ejecución. Se vuelve a abrir
/// (con una base nueva) después de borrar todos los datos, siempre después
/// de cerrar la anterior: dos instancias abiertas a la vez pueden dañar los
/// datos (aviso de Drift visto en la validación del Sprint 7).
final appDatabaseProvider = FutureProvider<AppDatabase>((ref) async {
  final closing = _closingDatabase;
  if (closing != null) {
    await closing.timeout(_closeWait, onTimeout: () {});
  }
  final file = await ref.read(databaseFilesProvider).main();
  final key = await ref
      .read(databaseKeyStoreProvider)
      .readOrCreate(databaseExists: file.existsSync());
  final database = AppDatabase(openEncryptedExecutor(file, key: key));
  ref.onDispose(() => _closingDatabase = database.close());
  return database;
});
