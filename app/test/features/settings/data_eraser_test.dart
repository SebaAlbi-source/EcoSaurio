import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/database_key_store.dart';
import 'package:ecosaurio/core/persistence/database_provider.dart';
import 'package:ecosaurio/features/settings/application/privacy_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/persistence/encryption_checks.dart';

/// Borrar todo (US-26) y clave faltante (US-27) sobre archivos reales y
/// cifrados, con el almacén seguro simulado.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  late ProviderContainer container;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('ecosaurio_erase_');
    FlutterSecureStorage.setMockInitialValues({});
    container = ProviderContainer(
      overrides: [
        databaseFilesProvider.overrideWithValue(DatabaseFiles(() async => dir)),
        nextFrameProvider.overrideWithValue(() async {}),
        exportLeftoversProvider.overrideWithValue(
          ExportLeftovers(() async => dir),
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    dir.deleteSync(recursive: true);
  });

  File baseFile() => File('${dir.path}/$databaseFileName');
  Future<String?> storedKey() =>
      DatabaseKeyStore(const FlutterSecureStorage()).read();
  Future<AppDatabase> open() => container.read(appDatabaseProvider.future);

  test(
    'CA26.2, CA26.3: borra base y clave, y abre una base nueva y vacía',
    () async {
      final db = await open();
      await db.putMetadata('welcome_seen', 'true');
      final oldKey = await storedKey();
      expect(baseFile().existsSync(), isTrue);
      final shareDir = Directory('${dir.path}/share_plus')..createSync();
      final leftover = File('${shareDir.path}/ecosaurio-datos-2026-12-09.zip')
        ..writeAsStringSync('sin cifrar');

      await container.read(dataEraserProvider).eraseAll();

      // Lo viejo ya no está: ni archivo ni clave.
      expect(baseFile().existsSync(), isFalse);
      expect(leftover.existsSync(), isFalse);
      expect(await storedKey(), isNull);
      final fresh = await open();
      expect(identical(fresh, db), isFalse);
      expect(await fresh.readMetadata('welcome_seen'), isNull);
      final newKey = await storedKey();
      expect(newKey, isNotNull);
      expect(newKey, isNot(oldKey));
      await fresh.close();
      expect(fileLooksEncrypted(baseFile()), isTrue);
    },
  );

  test('borra también los archivos auxiliares de SQLite', () async {
    final base = baseFile()..writeAsStringSync('x');
    final wal = File('${base.path}-wal')..writeAsStringSync('x');
    final shm = File('${base.path}-shm')..writeAsStringSync('x');
    await DatabaseFiles(() async => dir).deleteAll();
    expect([base, wal, shm].any((f) => f.existsSync()), isFalse);
  });

  test('CA27.1: base sin clave avisa y no toca el archivo', () async {
    final db = await open();
    await db.putMetadata('welcome_seen', 'true');
    await db.close();
    final before = baseFile().readAsBytesSync();
    await DatabaseKeyStore(const FlutterSecureStorage()).delete();
    container.invalidate(appDatabaseProvider);

    await expectLater(open(), throwsA(isA<DatabaseKeyMissingError>()));
    expect(baseFile().readAsBytesSync(), before);
    expect(await storedKey(), isNull);
  });

  test('CA27.2: con la clave de vuelta, reintentar abre los datos', () async {
    final db = await open();
    await db.putMetadata('welcome_seen', 'true');
    await db.close();
    final key = await storedKey();
    final store = DatabaseKeyStore(const FlutterSecureStorage());
    await store.delete();
    container.invalidate(appDatabaseProvider);
    await expectLater(open(), throwsA(isA<DatabaseKeyMissingError>()));

    FlutterSecureStorage.setMockInitialValues({DatabaseKeyStore.keyName: key!});
    container.invalidate(appDatabaseProvider);
    final reopened = await open();
    expect(await reopened.readMetadata('welcome_seen'), 'true');
    await reopened.close();
  });

  test('empezar de cero sin clave borra la base ilegible', () async {
    final db = await open();
    await db.putMetadata('welcome_seen', 'true');
    await db.close();
    await DatabaseKeyStore(const FlutterSecureStorage()).delete();
    container.invalidate(appDatabaseProvider);
    await expectLater(open(), throwsA(isA<DatabaseKeyMissingError>()));

    await container.read(dataEraserProvider).eraseAll();
    final fresh = await open();
    expect(await fresh.readMetadata('welcome_seen'), isNull);
    await fresh.close();
  });
}
