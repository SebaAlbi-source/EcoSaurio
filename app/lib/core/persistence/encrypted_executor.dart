import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

/// Abre la base local cifrada.
///
/// Usa SQLite3 Multiple Ciphers en modo compatible con SQLCipher 4
/// (ver docs/adr/0004-cifrado-base-local.md). Si la librería nativa no trae
/// cifrado, falla en vez de abrir una base sin cifrar.
QueryExecutor openEncryptedExecutor(
  File file, {
  required String key,
  bool inBackground = true,
}) {
  void setup(Database db) => applyEncryption(db, key);
  return inBackground
      ? NativeDatabase.createInBackground(file, setup: setup)
      : NativeDatabase(file, setup: setup);
}

/// Aplica el cifrado a una conexión recién abierta y verifica la clave.
void applyEncryption(Database db, String key) {
  if (!isCipherAvailable(db)) {
    throw EncryptionUnavailableError();
  }
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(key)) {
    // La clave la genera DatabaseKeyStore; este formato evita inyección SQL.
    throw ArgumentError('La clave debe tener 64 caracteres hexadecimales');
  }
  db
    ..execute("PRAGMA cipher = 'sqlcipher';")
    ..execute('PRAGMA legacy = 4;')
    ..execute("PRAGMA key = '$key';");
  // Con una clave incorrecta, esta lectura falla con SQLITE_NOTADB.
  db.select('SELECT count(*) FROM sqlite_master;');
}

/// `PRAGMA cipher` solo existe cuando SQLite trae cifrado.
bool isCipherAvailable(Database db) => db.select('PRAGMA cipher;').isNotEmpty;

/// La librería SQLite cargada no soporta cifrado.
final class EncryptionUnavailableError extends Error {
  EncryptionUnavailableError();

  @override
  String toString() =>
      'EncryptionUnavailableError: SQLite sin cifrado; no se abre la base.';
}
