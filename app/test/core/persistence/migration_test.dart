import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/encrypted_executor.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'encryption_checks.dart';

/// Crea una base cifrada con el esquema exacto de schemaVersion 1 (Sprint 0)
/// y registros existentes, sin usar el código actual.
void createVersion1Database(File file, String key) {
  final db = sqlite3.open(file.path);
  applyEncryption(db, key);
  db
    ..execute(
      'CREATE TABLE IF NOT EXISTS "app_metadata" ("key" TEXT NOT NULL, '
      '"value" TEXT NOT NULL, PRIMARY KEY ("key"));',
    )
    ..execute(
      "INSERT INTO app_metadata VALUES ('welcome_seen', 'true'), "
      "('instalado_en', '2026-12-08');",
    )
    ..execute('PRAGMA user_version = 1;')
    ..close();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  late File file;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('ecosaurio_mig_');
    file = File('${dir.path}/ecosaurio.db');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  AppDatabase open(String key) =>
      AppDatabase(openEncryptedExecutor(file, key: key, inBackground: false));

  test('migra de 1 a 2 conservando datos y cifrado', () async {
    createVersion1Database(file, keyA);
    expect(fileLooksEncrypted(file), isTrue);

    final db = open(keyA);
    // Los registros existentes sobreviven.
    expect(await db.readMetadata('welcome_seen'), 'true');
    expect(await db.readMetadata('instalado_en'), '2026-12-08');

    // La tabla nueva existe y funciona.
    final repo = DriftAccountRepository(db, clock: () => 1000);
    await repo.save(
      const Account(
        id: 'a1',
        name: 'Cuenta corriente',
        type: AccountType.checking,
        initialBalance: Money.clp(-12000),
        status: AccountStatus.active,
      ),
    );
    expect(
      (await repo.getAll()).single.initialBalance,
      const Money.clp(-12000),
    );

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 2);
    await db.close();

    // Después de migrar, el archivo sigue cifrado y exige la misma clave.
    expect(fileLooksEncrypted(file), isTrue);
    expect(fileContains(file, 'Cuenta corriente'), isFalse);
    final wrong = open(keyB);
    await expectLater(wrong.readMetadata('welcome_seen'), throwsA(anything));
    await wrong.close();

    final reopened = open(keyA);
    expect(await reopened.readMetadata('welcome_seen'), 'true');
    expect(
      await DriftAccountRepository(reopened, clock: () => 0).getAll(),
      hasLength(1),
    );
    await reopened.close();
  });

  test('una base nueva se crea directamente en la versión 2', () async {
    final db = open(keyA);
    await db.putMetadata('x', '1');
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 2);
    await db.close();
  });
}
