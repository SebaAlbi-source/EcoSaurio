// Validación del cifrado en un dispositivo o emulador real (Android e iOS).
//
// Ejecutar con un emulador o teléfono conectado:
//   flutter test integration_test/encryption_test.dart -d <dispositivo>
//
// Prueba la librería nativa que se empaqueta en la app, el Keychain/Keystore
// real y la ruta real donde se guarda la base.
import 'dart:convert';
import 'dart:io';

import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/database_key_store.dart';
import 'package:ecosaurio/core/persistence/database_provider.dart';
import 'package:ecosaurio/core/persistence/encrypted_executor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<File> databaseFile() async => File(
    p.join((await getApplicationSupportDirectory()).path, databaseFileName),
  );

  Future<void> reset() async {
    final file = await databaseFile();
    if (file.existsSync()) file.deleteSync();
    await const FlutterSecureStorage().delete(
      key: DatabaseKeyStore.keyName,
      iOptions: DatabaseKeyStore.storageOptions.iOptions,
      aOptions: DatabaseKeyStore.storageOptions.aOptions,
    );
  }

  setUp(reset);
  tearDown(reset);

  testWidgets('la librería nativa del dispositivo trae cifrado', (_) async {
    final db = sqlite3.openInMemory();
    addTearDown(db.close);
    expect(isCipherAvailable(db), isTrue);
  });

  testWidgets('la base real queda cifrada y su clave persiste', (_) async {
    final container = ProviderContainer();
    final db = await container.read(appDatabaseProvider.future);
    await db.putMetadata('validacion', 'cifrado-ok');
    container.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final file = await databaseFile();
    final header = ascii.decode(
      file.readAsBytesSync().take(15).toList(),
      allowInvalid: true,
    );
    expect(header, isNot('SQLite format 3'));
    expect(
      latin1.decode(file.readAsBytesSync()).contains('cifrado-ok'),
      isFalse,
    );

    // Segunda apertura: la clave sale del Keychain/Keystore real.
    final second = ProviderContainer();
    final reopened = await second.read(appDatabaseProvider.future);
    expect(await reopened.readMetadata('validacion'), 'cifrado-ok');
    second.dispose();
  });

  testWidgets('con otra clave la base no se puede leer', (_) async {
    final container = ProviderContainer();
    final db = await container.read(appDatabaseProvider.future);
    await db.putMetadata('x', '1');
    container.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final wrongKey = DatabaseKeyStore(const FlutterSecureStorage())
        .generateKey();
    final wrong = AppDatabase(
      openEncryptedExecutor(await databaseFile(), key: wrongKey),
    );
    await expectLater(wrong.readMetadata('x'), throwsA(anything));
    await wrong.close();
  });

  testWidgets('si falta la clave, no se crea una nueva sobre la base', (
    _,
  ) async {
    // Drift crea el archivo con la primera consulta: se escribe algo para
    // que la base exista de verdad antes de borrar la clave.
    final container = ProviderContainer();
    final db = await container.read(appDatabaseProvider.future);
    await db.putMetadata('x', '1');
    container.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect((await databaseFile()).existsSync(), isTrue);
    await const FlutterSecureStorage().delete(
      key: DatabaseKeyStore.keyName,
      iOptions: DatabaseKeyStore.storageOptions.iOptions,
      aOptions: DatabaseKeyStore.storageOptions.aOptions,
    );

    final second = ProviderContainer();
    addTearDown(second.dispose);
    await expectLater(
      second.read(appDatabaseProvider.future),
      throwsA(isA<DatabaseKeyMissingError>()),
    );
  });
}
