import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/encrypted_executor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'encryption_checks.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('ecosaurio_db_'));
  tearDown(() => dir.deleteSync(recursive: true));

  AppDatabase open(File file, String key) =>
      AppDatabase(openEncryptedExecutor(file, key: key, inBackground: false));

  test('la librería SQLite cargada trae cifrado', () {
    final db = sqlite3.openInMemory();
    addTearDown(db.close);
    expect(isCipherAvailable(db), isTrue);
  });

  test('el archivo queda cifrado y se reabre con la misma clave', () async {
    final file = File('${dir.path}/test.db');
    final db = open(file, keyA);
    await db.putMetadata('saludo', 'hola');
    await db.close();

    expect(fileLooksEncrypted(file), isTrue);
    expect(fileContains(file, 'hola'), isFalse);

    final reopened = open(file, keyA);
    expect(await reopened.readMetadata('saludo'), 'hola');
    await reopened.close();
  });

  test('una clave incorrecta no abre la base', () async {
    final file = File('${dir.path}/test.db');
    final db = open(file, keyA);
    await db.putMetadata('x', '1');
    await db.close();

    final wrong = open(file, keyB);
    await expectLater(wrong.readMetadata('x'), throwsA(anything));
    await wrong.close();
  });

  test('sin clave, SQLite normal no puede leer el archivo', () async {
    final file = File('${dir.path}/test.db');
    final db = open(file, keyA);
    await db.putMetadata('x', '1');
    await db.close();

    final raw = sqlite3.open(file.path);
    addTearDown(raw.close);
    expect(() => raw.select('SELECT * FROM app_metadata'), throwsA(anything));
  });

  test('rechaza claves con formato inválido', () {
    final db = sqlite3.openInMemory();
    addTearDown(db.close);
    expect(
      () => applyEncryption(db, "x'; DROP TABLE a; --"),
      throwsArgumentError,
    );
  });
}
