import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/encrypted_executor.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:ecosaurio/features/movements/data/drift_movement_repository.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/persistence/encryption_checks.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  late AppDatabase db;
  late DriftMovementRepository repo;
  var now = 1000;

  const a = Account(
    id: 'A',
    name: 'Banco',
    type: AccountType.checking,
    initialBalance: Money.clp(100000),
    status: AccountStatus.active,
  );
  const b = Account(
    id: 'B',
    name: 'Efectivo',
    type: AccountType.cash,
    initialBalance: Money.clp(0),
    status: AccountStatus.active,
  );

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('ecosaurio_mov_');
    db = AppDatabase(
      openEncryptedExecutor(
        File('${dir.path}/test.db'),
        key: keyA,
        inBackground: false,
      ),
    );
    now = 1000;
    repo = DriftMovementRepository(db, clock: () => now);
    final accounts = DriftAccountRepository(db, clock: () => now);
    await accounts.save(a);
    await accounts.save(b);
  });
  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  Movement expense(String id, int amount, {String day = '2026-12-05'}) =>
      Movement(
        id: id,
        kind: MovementKind.expense,
        amount: Money.clp(amount),
        date: LocalDate.parse(day),
        accountId: 'A',
        categoryId: 'base-ex-food',
        description: 'Almacén',
      );

  Transfer transfer(String id, {String to = 'B', int amount = 30000}) =>
      Transfer.create(
        id: id,
        outId: '$id-out',
        inId: '$id-in',
        fromAccountId: 'A',
        toAccountId: to,
        amount: Money.clp(amount),
        date: LocalDate(2026, 12, 6),
      );

  Future<List<ChangeLogRow>> log() => db.select(db.changeLog).get();

  test('guarda y lee un gasto con todos sus campos', () async {
    final m = expense('m1', 5000);
    await repo.save(m);
    expect(await repo.getById('m1'), m.copyWith(recordedAt: 1000));
  });

  test('editar sube la versión y deja antes y después en change_log', () async {
    await repo.save(expense('m1', 5000));
    now = 2000;
    await repo.save(expense('m1', 7000));
    final row = await (db.select(
      db.movements,
    )..where((t) => t.id.equals('m1'))).getSingle();
    expect(row.version, 2);
    expect(row.createdAt, 1000);
    final entries = await log();
    expect(entries.map((e) => e.action), ['create', 'update']);
    expect(jsonDecode(entries.last.before!)['amount'], 5000);
    expect(jsonDecode(entries.last.after!)['amount'], 7000);
  });

  test(
    'CA10.2: eliminar es lógico, deja de contar y queda registrado',
    () async {
      await repo.save(expense('m1', 5000));
      await repo.save(expense('m2', 1000));
      await repo.delete('m1');
      expect((await repo.getAll()).map((m) => m.id), ['m2']);
      expect(await repo.getById('m1'), isNull);
      final row = await (db.select(
        db.movements,
      )..where((t) => t.id.equals('m1'))).getSingle();
      expect(row.deletedAt, isNotNull);
      expect((await log()).last.action, 'delete');
      expect(
        AccountBalances.currentBalance(a, await repo.getAll()),
        const Money.clp(99000),
      );
    },
  );

  test(
    'CA6.1: la transferencia guarda dos lados y mantiene el total',
    () async {
      await repo.saveTransfer(transfer('t1'));
      final all = await repo.getAll();
      expect(all, hasLength(2));
      expect(AccountBalances.currentBalance(a, all), const Money.clp(70000));
      expect(AccountBalances.currentBalance(b, all), const Money.clp(30000));
      expect(
        AccountBalances.totalOfActive([a, b], Currency.clp, all),
        const Money.clp(100000),
      );
      final t = await repo.getTransfer('t1');
      expect(t!.fromAccountId, 'A');
      expect(t.toAccountId, 'B');
    },
  );

  test('CA6.3: si falla un lado, no queda ninguno', () async {
    // El destino no existe: la clave foránea hace fallar el segundo lado.
    await expectLater(
      repo.saveTransfer(transfer('t1', to: 'NO-EXISTE')),
      throwsA(anything),
    );
    expect(await repo.getAll(), isEmpty);
    expect(await db.select(db.transfers).get(), isEmpty);
    expect(await log(), isEmpty);
  });

  test(
    'CA10.3: editar y eliminar una transferencia afecta ambos lados',
    () async {
      await repo.saveTransfer(transfer('t1'));
      now = 2000;
      await repo.saveTransfer(transfer('t1', amount: 45000));
      var all = await repo.getAll();
      expect(all.map((m) => m.amount), everyElement(const Money.clp(45000)));
      expect(all, hasLength(2));

      await repo.deleteTransfer('t1');
      all = await repo.getAll();
      expect(all, isEmpty);
      expect(await repo.getTransfer('t1'), isNull);
      final actions = (await log()).map((e) => e.action).toList();
      expect(actions.where((a) => a == 'delete'), hasLength(2));
    },
  );

  test('la base rechaza montos cero aunque se salte el dominio', () async {
    await expectLater(repo.save(expense('m0', 0)), throwsA(anything));
    expect(await repo.getAll(), isEmpty);
  });
}
