import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Guarda y entrega la clave de la base local.
///
/// La clave se genera una vez (32 bytes aleatorios seguros) y vive solo en el
/// almacén seguro del sistema: Keychain en iOS, Keystore en Android. Nunca se
/// escribe en disco en texto plano ni sale del teléfono.
class DatabaseKeyStore {
  DatabaseKeyStore(this._storage, {Random? random})
    : _random = random ?? Random.secure();

  static const keyName = 'ecosaurio.database_key.v1';

  /// Opciones del almacén seguro.
  ///
  /// iOS: la clave queda solo en este dispositivo y no viaja en respaldos
  /// de iCloud ni a un teléfono nuevo. Los respaldos de datos se hacen con la
  /// exportación de la app (docs/SECURITY_PRIVACY.md).
  static const storageOptions = (
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
    aOptions: AndroidOptions(),
  );

  final FlutterSecureStorage _storage;
  final Random _random;

  Future<String?> read() => _storage.read(
    key: keyName,
    iOptions: storageOptions.iOptions,
    aOptions: storageOptions.aOptions,
  );

  /// Entrega la clave existente o crea una nueva.
  ///
  /// Si ya existe un archivo de base ([databaseExists]) pero no hay clave,
  /// falla con [DatabaseKeyMissingError] en vez de crear una clave nueva:
  /// eso dejaría la base existente ilegible sin avisar.
  Future<String> readOrCreate({required bool databaseExists}) async {
    final existing = await read();
    if (existing != null) return existing;
    if (databaseExists) throw DatabaseKeyMissingError();
    final created = generateKey();
    await _storage.write(
      key: keyName,
      value: created,
      iOptions: storageOptions.iOptions,
      aOptions: storageOptions.aOptions,
    );
    return created;
  }

  /// Borra la clave del almacén seguro (US-26). Sin ella, la base anterior
  /// queda ilegible; solo se llama junto con el borrado de la base.
  Future<void> delete() => _storage.delete(
    key: keyName,
    iOptions: storageOptions.iOptions,
    aOptions: storageOptions.aOptions,
  );

  /// 32 bytes aleatorios en hexadecimal (64 caracteres).
  String generateKey() => List<String>.generate(
    32,
    (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

/// Hay una base de datos guardada pero su clave no está en el almacén seguro.
///
/// Pasa, por ejemplo, si se restauró el archivo desde un respaldo del sistema
/// en otro teléfono. La app debe informarlo al usuario; nunca borrar en
/// silencio.
final class DatabaseKeyMissingError extends Error {
  DatabaseKeyMissingError();

  @override
  String toString() =>
      'DatabaseKeyMissingError: existe una base local pero falta su clave.';
}
