import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/encrypted_executor.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:ecosaurio/features/categories/data/drift_category_repository.dart';
import 'package:ecosaurio/features/commitments/application/commitments_service.dart';
import 'package:ecosaurio/features/commitments/data/drift_commitment_repository.dart';
import 'package:ecosaurio/features/movements/data/drift_movement_repository.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/persistence/encryption_checks.dart';

/// Servicio y repositorio de compromisos sobre una base cifrada real.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final today = LocalDate(2026, 12, 9);
  late Directory dir;
  late AppDatabase db;
  late DriftCommitmentRepository commitments;
  late DriftMovementRepository movements;
  late CommitmentsService service;
  var counter = 0;

  const account = Account(
    id: 'A',
    name: 'Banco',
    type: AccountType.checking,
    initialBalance: Money.clp(1000000),
    status: AccountStatus.active,
  );

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('ecosaurio_com_');
    db = AppDatabase(
      openEncryptedExecutor(
        File('${dir.path}/test.db'),
        key: keyA,
        inBackground: false,
      ),
    );
    counter = 0;
    final accounts = DriftAccountRepository(db, clock: () => 1);
    await accounts.save(account);
    commitments = DriftCommitmentRepository(db, clock: () => 5);
    movements = DriftMovementRepository(db, clock: () => 5);
    service = CommitmentsService(
      commitments,
      movements,
      accounts,
      DriftCategoryRepository(db, clock: () => 5),
      newId: () => 'id${++counter}',
      today: () => today,
    );
  });
  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  Future<Commitment> createRent() async {
    final r = await service.create(
      kind: CommitmentKind.expense,
      name: '  Arriendo ',
      amount: const Money.clp(50000),
      categoryId: 'base-ex-housing',
      schedule: Schedule(LocalDate(2026, 12, 5), Frequency.monthly),
      accountId: 'A',
    );
    expect(r, isA<CommitmentDone>());
    return (await commitments.getAll()).single;
  }

  Future<Money> balance() async =>
      AccountBalances.currentBalance(account, await movements.getAll());

  test('CA12.1, CA13.2: crear un compromiso no cambia saldos', () async {
    final rent = await createRent();
    expect(rent.name, 'Arriendo');
    expect(rent.activeFrom, LocalDate(2026, 12, 5));
    expect(await movements.getAll(), isEmpty);
    expect(await balance(), const Money.clp(1000000));
  });

  test(
    'CA16.1: confirmar crea el gasto real enlazado, en una transacción',
    () async {
      final rent = await createRent();
      final r = await service.confirm(
        commitmentId: rent.id,
        dueDate: LocalDate(2026, 12, 5),
        amount: const Money.clp(52000),
        date: LocalDate(2026, 12, 7),
        accountId: 'A',
        categoryId: 'base-ex-housing',
      );
      expect(r, isA<CommitmentDone>());
      final m = (await movements.getAll()).single;
      expect(m.amount, const Money.clp(52000));
      expect(m.origin, MovementOrigin.recurrence);
      expect(m.description, 'Arriendo');
      expect(await balance(), const Money.clp(948000));
      final res = (await commitments.getResolutions()).single;
      expect(res.status, ResolutionStatus.paid);
      expect(res.movementId, m.id);
      expect(
        CommitmentAgenda.overdue(
          await commitments.getAll(),
          await commitments.getResolutions(),
          today,
        ),
        isEmpty,
      );
    },
  );

  test(
    'no se confirma dos veces el mismo vencimiento ni una fecha que no vence',
    () async {
      final rent = await createRent();
      Future<CommitmentCommandResult> pay(LocalDate due) => service.confirm(
        commitmentId: rent.id,
        dueDate: due,
        amount: const Money.clp(50000),
        date: today,
        accountId: 'A',
        categoryId: 'base-ex-housing',
      );
      await pay(LocalDate(2026, 12, 5));
      expect(
        ((await pay(LocalDate(2026, 12, 5))) as CommitmentRejected).violation,
        CommitmentRuleViolation.alreadyResolved,
      );
      expect(await pay(LocalDate(2026, 12, 6)), isA<CommitmentNotFound>());
      expect(await movements.getAll(), hasLength(1));
    },
  );

  test(
    'el pago respeta las reglas de movimientos (sin fecha futura)',
    () async {
      final rent = await createRent();
      final r = await service.confirm(
        commitmentId: rent.id,
        dueDate: LocalDate(2026, 12, 5),
        amount: const Money.clp(50000),
        date: LocalDate(2026, 12, 10),
        accountId: 'A',
        categoryId: 'base-ex-housing',
      );
      expect(
        (r as PaymentRejected).violation,
        MovementRuleViolation.futureDate,
      );
      expect(await commitments.getResolutions(), isEmpty);
    },
  );

  test(
    'CA16.2, CA16.3: asociar no duplica; un gasto no se enlaza dos veces',
    () async {
      final rent = await createRent();
      final other = (await service.create(
        kind: CommitmentKind.expense,
        name: 'Luz',
        amount: const Money.clp(30000),
        categoryId: 'base-ex-utilities',
        schedule: Schedule(LocalDate(2026, 12, 5), Frequency.monthly),
      ));
      expect(other, isA<CommitmentDone>());
      final luz = (await commitments.getAll()).firstWhere(
        (c) => c.name == 'Luz',
      );
      await movements.save(
        Movement(
          id: 'm1',
          kind: MovementKind.expense,
          amount: const Money.clp(50000),
          date: LocalDate(2026, 12, 4),
          accountId: 'A',
          categoryId: 'base-ex-housing',
        ),
      );
      expect(
        await service.associate(
          commitmentId: rent.id,
          dueDate: LocalDate(2026, 12, 5),
          movementId: 'm1',
        ),
        isA<CommitmentDone>(),
      );
      expect(await movements.getAll(), hasLength(1));
      expect(await balance(), const Money.clp(950000));
      final again = await service.associate(
        commitmentId: luz.id,
        dueDate: LocalDate(2026, 12, 5),
        movementId: 'm1',
      );
      expect(
        (again as CommitmentRejected).violation,
        CommitmentRuleViolation.movementAlreadyLinked,
      );
    },
  );

  test('no se asocia un ingreso a un compromiso de gasto', () async {
    final rent = await createRent();
    await movements.save(
      Movement(
        id: 'i1',
        kind: MovementKind.income,
        amount: const Money.clp(1),
        date: today,
        accountId: 'A',
        categoryId: 'base-in-other',
      ),
    );
    final r = await service.associate(
      commitmentId: rent.id,
      dueDate: LocalDate(2026, 12, 5),
      movementId: 'i1',
    );
    expect(
      (r as CommitmentRejected).violation,
      CommitmentRuleViolation.movementNotEligible,
    );
  });

  test('CA16.4: eliminar el gasto enlazado reabre el vencimiento', () async {
    final rent = await createRent();
    await service.confirm(
      commitmentId: rent.id,
      dueDate: LocalDate(2026, 12, 5),
      amount: const Money.clp(50000),
      date: today,
      accountId: 'A',
      categoryId: 'base-ex-housing',
    );
    final m = (await movements.getAll()).single;
    await movements.delete(m.id);
    expect(await commitments.getResolutions(), isEmpty);
    final overdue = CommitmentAgenda.overdue(
      await commitments.getAll(),
      await commitments.getResolutions(),
      today,
    );
    expect(overdue.single.dueDate, LocalDate(2026, 12, 5));
    // Se puede volver a pagar ese vencimiento.
    final again = await service.confirm(
      commitmentId: rent.id,
      dueDate: LocalDate(2026, 12, 5),
      amount: const Money.clp(50000),
      date: today,
      accountId: 'A',
      categoryId: 'base-ex-housing',
    );
    expect(again, isA<CommitmentDone>());
  });

  test('CA16.5: omitir saca el vencimiento de los atrasados', () async {
    final rent = await createRent();
    await service.skip(commitmentId: rent.id, dueDate: LocalDate(2026, 12, 5));
    expect(
      CommitmentAgenda.overdue(
        await commitments.getAll(),
        await commitments.getResolutions(),
        today,
      ),
      isEmpty,
    );
    expect(await movements.getAll(), isEmpty);
  });

  test('CA15.2: pausar, reanudar sin atrasados y finalizar', () async {
    final rent = await createRent();
    await service.pause(rent.id);
    expect(
      (await commitments.getById(rent.id))!.status,
      CommitmentStatus.paused,
    );
    await service.resume(rent.id);
    final resumed = (await commitments.getById(rent.id))!;
    expect(resumed.isActive, isTrue);
    expect(resumed.activeFrom, today);
    expect(
      CommitmentAgenda.overdue(
        [resumed],
        await commitments.getResolutions(),
        today,
      ),
      isEmpty,
    );
    await service.end(rent.id);
    expect(
      (await commitments.getById(rent.id))!.status,
      CommitmentStatus.ended,
    );
  });

  test('editar el compromiso deja registro en change_log', () async {
    final rent = await createRent();
    await service.update(
      id: rent.id,
      name: 'Arriendo depto',
      amount: const Money.clp(55000),
      categoryId: 'base-ex-housing',
      schedule: rent.schedule,
      accountId: 'A',
    );
    final c = (await commitments.getById(rent.id))!;
    expect(c.estimatedAmount, const Money.clp(55000));
    expect(c.activeFrom, rent.activeFrom);
    final log = await (db.select(
      db.changeLog,
    )..where((t) => t.entity.equals('commitment'))).get();
    expect(log.map((e) => e.action), ['create', 'update']);
  });

  test(
    'rechaza categoría de otro tipo y cuenta prevista desactivada',
    () async {
      final r = await service.create(
        kind: CommitmentKind.income,
        name: 'Sueldo',
        amount: const Money.clp(900000),
        categoryId: 'base-ex-housing',
        schedule: Schedule(today, Frequency.monthly),
      );
      expect(
        (r as CommitmentRejected).violation,
        CommitmentRuleViolation.invalidCategory,
      );
      final r2 = await service.create(
        kind: CommitmentKind.income,
        name: 'Sueldo',
        amount: const Money.clp(900000),
        categoryId: 'base-in-salary',
        schedule: Schedule(today, Frequency.monthly),
        accountId: 'NO',
      );
      expect(
        (r2 as CommitmentRejected).violation,
        CommitmentRuleViolation.inactiveAccount,
      );
    },
  );
}
