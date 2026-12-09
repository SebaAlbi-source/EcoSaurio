import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/encrypted_executor.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:ecosaurio/features/categories/data/drift_category_repository.dart';
import 'package:ecosaurio/features/movements/data/drift_movement_repository.dart';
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

/// Crea una base cifrada con el esquema exacto de schemaVersion 2 (Sprint 1),
/// con cuentas y metadatos existentes, sin usar el código actual.
void createVersion2Database(File file, String key) {
  final db = sqlite3.open(file.path);
  applyEncryption(db, key);
  db
    ..execute(
      'CREATE TABLE IF NOT EXISTS "app_metadata" ("key" TEXT NOT NULL, '
      '"value" TEXT NOT NULL, PRIMARY KEY ("key"));',
    )
    ..execute(
      'CREATE TABLE IF NOT EXISTS "accounts" ("id" TEXT NOT NULL, '
      '"name" TEXT NOT NULL, "type" TEXT NOT NULL, "currency" TEXT NOT NULL, '
      '"initial_balance" INTEGER NOT NULL, "status" TEXT NOT NULL, '
      '"created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, '
      '"version" INTEGER NOT NULL DEFAULT 1, "deleted_at" INTEGER NULL, '
      'PRIMARY KEY ("id"));',
    )
    ..execute("INSERT INTO app_metadata VALUES ('welcome_seen', 'true');")
    ..execute(
      "INSERT INTO accounts VALUES ('a1', 'Cuenta RUT', 'demand', 'CLP', "
      "150000, 'active', 1, 1, 1, NULL), ('a2', 'Efectivo', 'cash', 'CLP', "
      "-20000, 'inactive', 2, 3, 2, NULL);",
    )
    ..execute('PRAGMA user_version = 2;')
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

  test('migra de 1 a la versión actual conservando datos y cifrado', () async {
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
    expect(version.read<int>('user_version'), 3);
    expect(
      await DriftCategoryRepository(db, clock: () => 0).getAll(),
      hasLength(BaseCategories.all.length),
    );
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

  test('una base nueva se crea en la versión 3 con la lista base', () async {
    final db = open(keyA);
    await db.putMetadata('x', '1');
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 3);
    expect(
      await DriftCategoryRepository(db, clock: () => 0).getAll(),
      BaseCategories.all,
    );
    await db.close();
  });

  test('migra de 2 a 3 conservando cuentas, metadatos y cifrado', () async {
    createVersion2Database(file, keyA);
    expect(fileLooksEncrypted(file), isTrue);

    final db = open(keyA);
    final accounts = DriftAccountRepository(db, clock: () => 10);
    final all = await accounts.getAll();
    expect(all.map((a) => a.name), ['Cuenta RUT', 'Efectivo']);
    expect(all.last.initialBalance, const Money.clp(-20000));
    expect(all.last.isActive, isFalse);
    expect(await db.readMetadata('welcome_seen'), 'true');

    // CA11.1: la lista base queda disponible en una base migrada.
    expect(
      await DriftCategoryRepository(db, clock: () => 10).getAll(),
      BaseCategories.all,
    );

    // Las tablas nuevas funcionan con las cuentas existentes.
    final movements = DriftMovementRepository(db, clock: () => 10);
    await movements.save(
      Movement(
        id: 'm1',
        kind: MovementKind.expense,
        amount: const Money.clp(5000),
        date: LocalDate(2026, 12, 9),
        accountId: 'a1',
        categoryId: 'base-ex-food',
        description: 'Gasto secreto',
      ),
    );
    expect(
      AccountBalances.currentBalance(all.first, await movements.getAll()),
      const Money.clp(145000),
    );
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 3);
    await db.close();

    expect(fileLooksEncrypted(file), isTrue);
    expect(fileContains(file, 'Gasto secreto'), isFalse);
    expect(fileContains(file, 'Cuenta RUT'), isFalse);
    final wrong = open(keyB);
    await expectLater(wrong.readMetadata('welcome_seen'), throwsA(anything));
    await wrong.close();
  });
}
