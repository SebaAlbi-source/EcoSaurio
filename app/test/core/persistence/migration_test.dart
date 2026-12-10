import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/encrypted_executor.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:ecosaurio/features/budgets/data/drift_budget_repository.dart';
import 'package:ecosaurio/features/categories/data/drift_category_repository.dart';
import 'package:ecosaurio/features/companions/application/dialogue_bag.dart';
import 'package:ecosaurio/features/companions/data/companion_history_repository.dart';
import 'package:ecosaurio/features/commitments/data/drift_commitment_repository.dart';
import 'package:ecosaurio/features/goals/data/drift_goal_repository.dart';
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

/// Crea una base cifrada en schemaVersion 3 (Sprint 2) con cuentas y
/// movimientos. Las tablas de la v3 no cambiaron en la v4, así que su DDL se
/// toma de una base nueva; las tablas de la v4 no se crean.
Future<void> createVersion3Database(File file, String key) async {
  final scratch = AppDatabase(NativeDatabase.memory());
  final ddl = await scratch
      .customSelect(
        "SELECT sql FROM sqlite_master WHERE type = 'table' AND name IN "
        "('app_metadata', 'accounts', 'categories', 'transfers', 'movements', "
        "'change_log') ORDER BY CASE name WHEN 'movements' THEN 1 ELSE 0 END",
      )
      .map((row) => row.read<String>('sql'))
      .get();
  await scratch.close();

  final db = sqlite3.open(file.path);
  applyEncryption(db, key);
  for (final statement in ddl) {
    db.execute(statement);
  }
  db
    ..execute("INSERT INTO app_metadata VALUES ('welcome_seen', 'true');")
    ..execute(
      "INSERT INTO accounts VALUES ('a1', 'Cuenta RUT', 'demand', 'CLP', "
      "150000, 'active', 1, 1, 1, NULL);",
    )
    ..execute(
      "INSERT INTO categories (id, name, kind, is_base, archived, created_at, "
      "updated_at) VALUES ('base-ex-food', 'Alimentación', 'expense', 1, 0, "
      "1, 1);",
    )
    ..execute(
      "INSERT INTO movements (id, kind, amount, currency, date, account_id, "
      "category_id, description, origin, status, created_at, updated_at) "
      "VALUES ('m1', 'expense', 20000, 'CLP', '2026-12-01', 'a1', "
      "'base-ex-food', 'Gasto antiguo', 'manual', 'confirmed', 2, 2);",
    )
    ..execute('PRAGMA user_version = 3;')
    ..close();
}

/// Crea una base cifrada en schemaVersion 4 (Sprint 3) con cuentas,
/// movimientos y compromisos. Las tablas de la v4 no cambiaron en la v5; las
/// de la v5 no se crean.
Future<void> createVersion4Database(File file, String key) async {
  await createVersion3Database(file, key);
  final scratch = AppDatabase(NativeDatabase.memory());
  final ddl = await scratch
      .customSelect(
        "SELECT sql FROM sqlite_master WHERE type = 'table' AND name IN "
        "('commitments', 'commitment_resolutions') ORDER BY name",
      )
      .map((row) => row.read<String>('sql'))
      .get();
  await scratch.close();

  final db = sqlite3.open(file.path);
  applyEncryption(db, key);
  for (final statement in ddl) {
    db.execute(statement);
  }
  db
    ..execute(
      "INSERT INTO commitments (id, kind, name, category_id, "
      "estimated_amount, currency, frequency, interval_count, interval_unit, "
      "first_due, active_from, account_id, status, created_at, updated_at) "
      "VALUES ('c1', 'expense', 'Arriendo antiguo', 'base-ex-food', 300000, "
      "'CLP', 'monthly', 1, 'month', '2026-12-05', '2026-12-05', 'a1', "
      "'active', 3, 3);",
    )
    ..execute('PRAGMA user_version = 4;')
    ..close();
}

/// Crea una base cifrada en schemaVersion 5 (Sprint 5): la v4 más las tablas
/// de presupuestos y metas, con una meta. Sin la tabla de la v6.
Future<void> createVersion5Database(File file, String key) async {
  await createVersion4Database(file, key);
  final scratch = AppDatabase(NativeDatabase.memory());
  final ddl = await scratch
      .customSelect(
        "SELECT sql FROM sqlite_master WHERE type = 'table' AND name IN "
        "('budgets', 'budget_limits', 'goals', 'goal_contributions') "
        "ORDER BY CASE name WHEN 'budgets' THEN 0 WHEN 'goals' THEN 1 "
        'ELSE 2 END',
      )
      .map((row) => row.read<String>('sql'))
      .get();
  await scratch.close();

  final db = sqlite3.open(file.path);
  applyEncryption(db, key);
  for (final statement in ddl) {
    db.execute(statement);
  }
  db
    ..execute(
      "INSERT INTO goals (id, name, target_amount, currency, status, "
      "created_at, updated_at) VALUES ('g1', 'Meta antigua', 500000, 'CLP', "
      "'active', 4, 4);",
    )
    ..execute('PRAGMA user_version = 5;')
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
    expect(version.read<int>('user_version'), 6);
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

  test(
    'una base nueva se crea en la versión actual con la lista base',
    () async {
      final db = open(keyA);
      await db.putMetadata('x', '1');
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), 6);
      expect(
        await DriftCategoryRepository(db, clock: () => 0).getAll(),
        BaseCategories.all,
      );
      await db.close();
    },
  );

  test(
    'migra de 2 a la versión actual conservando cuentas y cifrado',
    () async {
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
      expect(version.read<int>('user_version'), 6);
      await db.close();

      expect(fileLooksEncrypted(file), isTrue);
      expect(fileContains(file, 'Gasto secreto'), isFalse);
      expect(fileContains(file, 'Cuenta RUT'), isFalse);
      final wrong = open(keyB);
      await expectLater(wrong.readMetadata('welcome_seen'), throwsA(anything));
      await wrong.close();
    },
  );

  test(
    'migra de 3 a la versión actual conservando movimientos y cifrado',
    () async {
      await createVersion3Database(file, keyA);
      expect(fileLooksEncrypted(file), isTrue);

      final db = open(keyA);
      final movements = await DriftMovementRepository(
        db,
        clock: () => 10,
      ).getAll();
      expect(movements.single.amount, const Money.clp(20000));
      final account = (await DriftAccountRepository(
        db,
        clock: () => 10,
      ).getAll()).single;
      expect(
        AccountBalances.currentBalance(account, movements),
        const Money.clp(130000),
      );

      // Las tablas nuevas funcionan.
      final commitments = DriftCommitmentRepository(db, clock: () => 10);
      await commitments.save(
        Commitment(
          id: 'c1',
          kind: CommitmentKind.expense,
          name: 'Arriendo secreto',
          categoryId: 'base-ex-food',
          estimatedAmount: const Money.clp(400000),
          schedule: Schedule(LocalDate(2026, 12, 5), Frequency.monthly),
          activeFrom: LocalDate(2026, 12, 5),
        ),
      );
      expect(await commitments.getAll(), hasLength(1));
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), 6);
      await db.close();

      expect(fileLooksEncrypted(file), isTrue);
      expect(fileContains(file, 'Arriendo secreto'), isFalse);
      expect(fileContains(file, 'Gasto antiguo'), isFalse);
    },
  );

  test(
    'migra de 4 a la versión actual conservando compromisos y cifrado',
    () async {
      await createVersion4Database(file, keyA);
      expect(fileLooksEncrypted(file), isTrue);

      final db = open(keyA);
      final commitments = await DriftCommitmentRepository(
        db,
        clock: () => 10,
      ).getAll();
      expect(commitments.single.name, 'Arriendo antiguo');
      expect(
        await DriftMovementRepository(db, clock: () => 10).getAll(),
        hasLength(1),
      );

      // Las tablas nuevas funcionan.
      final budgets = DriftBudgetRepository(db, clock: () => 10);
      await budgets.create(
        Budget(
          id: 'b1',
          categoryId: 'base-ex-food',
          limits: [
            BudgetLimit(
              id: 'l1',
              fromMonth: LocalDate(2026, 12, 1),
              amount: const Money.clp(200000),
            ),
          ],
        ),
      );
      expect(await budgets.getAll(), hasLength(1));
      final goals = DriftGoalRepository(db, clock: () => 10);
      await goals.save(
        const Goal(
          id: 'g1',
          name: 'Meta secreta',
          targetAmount: Money.clp(1000000),
          status: GoalStatus.active,
        ),
      );
      await goals.addContribution(
        GoalContribution(
          id: 'gc1',
          goalId: 'g1',
          amount: const Money.clp(5000),
          date: LocalDate(2026, 12, 9),
        ),
      );
      expect(await goals.getContributions(), hasLength(1));
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), 6);
      await db.close();

      expect(fileLooksEncrypted(file), isTrue);
      expect(fileContains(file, 'Meta secreta'), isFalse);
      expect(fileContains(file, 'Arriendo antiguo'), isFalse);
    },
  );

  test(
    'migra de 5 a 6: conserva los datos y crea el historial de Eco',
    () async {
      await createVersion5Database(file, keyA);

      final db = open(keyA);
      final goals = await DriftGoalRepository(db, clock: () => 10).getAll();
      expect(goals.single.name, 'Meta antigua');
      expect(
        await DriftCommitmentRepository(db, clock: () => 10).getAll(),
        hasLength(1),
      );
      final history = CompanionHistoryRepository(
        db,
        clock: () => DateTime(2026),
      );
      await history.write(
        'expense.new',
        const DialogueBag(remaining: ['expense.new.2'], last: 'expense.new.1'),
      );
      final bag = await history.read('expense.new');
      expect(bag!.remaining, ['expense.new.2']);
      expect(bag.last, 'expense.new.1');
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), 6);
      await db.close();

      expect(fileLooksEncrypted(file), isTrue);
      expect(fileContains(file, 'Meta antigua'), isFalse);
    },
  );
}
