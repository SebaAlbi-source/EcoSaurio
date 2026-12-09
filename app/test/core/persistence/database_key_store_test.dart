import 'package:ecosaurio/core/persistence/database_key_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  DatabaseKeyStore store() => DatabaseKeyStore(const FlutterSecureStorage());

  test('crea una clave de 64 caracteres hexadecimales', () async {
    final key = await store().readOrCreate(databaseExists: false);
    expect(key, matches(RegExp(r'^[0-9a-f]{64}$')));
  });

  test('entrega siempre la misma clave una vez creada', () async {
    final first = await store().readOrCreate(databaseExists: false);
    final second = await store().readOrCreate(databaseExists: true);
    expect(second, first);
  });

  test('dos claves generadas son distintas', () {
    final s = store();
    expect(s.generateKey(), isNot(s.generateKey()));
  });

  test('no inventa una clave nueva si ya existe una base sin clave', () {
    expect(
      store().readOrCreate(databaseExists: true),
      throwsA(isA<DatabaseKeyMissingError>()),
    );
  });
}
