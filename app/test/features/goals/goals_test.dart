import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/encrypted_executor.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:ecosaurio/features/goals/application/goals_service.dart';
import 'package:ecosaurio/features/goals/data/drift_goal_repository.dart';
import 'package:ecosaurio/features/movements/data/drift_movement_repository.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/persistence/encryption_checks.dart';

/// Servicio y repositorio de metas sobre una base cifrada real.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final today = LocalDate(2026, 12, 9);
  late Directory dir;
  late AppDatabase db;
  late DriftGoalRepository goals;
  late DriftMovementRepository movements;
  late DriftAccountRepository accounts;
  late GoalsService service;
  var counter = 0;

  Account account(String id, int balance) => Account(
    id: id,
    name: id,
    type: AccountType.checking,
    initialBalance: Money.clp(balance),
    status: AccountStatus.active,
  );

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('ecosaurio_goal_');
    db = AppDatabase(
      openEncryptedExecutor(
        File('${dir.path}/test.db'),
        key: keyA,
        inBackground: false,
      ),
    );
    counter = 0;
    accounts = DriftAccountRepository(db, clock: () => 1);
    await accounts.save(account('C', 500000));
    await accounts.save(account('S', 0));
    goals = DriftGoalRepository(db, clock: () => 5);
    movements = DriftMovementRepository(db, clock: () => 5);
    service = GoalsService(
      goals,
      accounts,
      newId: () => 'id${++counter}',
      today: () => today,
    );
  });
  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  Future<Goal> createTrip({String? accountId = 'S'}) async {
    final r = await service.create(
      name: ' Viaje ',
      target: const Money.clp(1000000),
      targetDate: LocalDate(2027, 6, 30),
      accountId: accountId,
    );
    expect(r, isA<GoalDone>());
    return (await goals.getAll()).single;
  }

  Future<Map<String, Money>> balances() async {
    final all = await movements.getAll();
    return {
      for (final a in await accounts.getAll())
        a.id: AccountBalances.currentBalance(a, all),
    };
  }

  test('CA21.1: crear y aportar sin mover dinero', () async {
    final g = await createTrip();
    expect(g.name, 'Viaje');
    await service.contribute(
      goalId: g.id,
      amount: const Money.clp(300000),
      date: today,
    );
    final p = GoalProgress.of(g, await goals.getContributions(), today);
    expect(p.percent, 30);
    expect(p.monthlySuggestion, const Money.clp(100000));
    expect(await movements.getAll(), isEmpty);
  });

  test('CA21.2: mover el dinero crea una transferencia propia', () async {
    final g = await createTrip();
    final r = await service.contribute(
      goalId: g.id,
      amount: const Money.clp(100000),
      date: today,
      fromAccountId: 'C',
    );
    expect(r, isA<GoalDone>());
    final b = await balances();
    expect(b['C'], const Money.clp(400000));
    expect(b['S'], const Money.clp(100000));
    final all = await movements.getAll();
    expect(all.every((m) => m.kind.isTransfer), isTrue);
    expect(MovementQuery.totals(all, Currency.clp).expense.isZero, isTrue);
    final c = (await goals.getContributions()).single;
    expect(c.transferId, isNotNull);
  });

  test('CA21.3: un retiro mayor que lo ahorrado se rechaza', () async {
    final g = await createTrip();
    await service.contribute(
      goalId: g.id,
      amount: const Money.clp(50000),
      date: today,
    );
    final r = await service.withdraw(
      goalId: g.id,
      amount: const Money.clp(60000),
      date: today,
    );
    expect((r as GoalRejected).violation, GoalRuleViolation.withdrawalTooLarge);
    expect(
      await service.withdraw(
        goalId: g.id,
        amount: const Money.clp(50000),
        date: today,
      ),
      isA<GoalDone>(),
    );
    expect(
      GoalProgress.savedOf(g, await goals.getContributions()).isZero,
      isTrue,
    );
  });

  test('mover dinero sin cuenta en la meta se rechaza', () async {
    final g = await createTrip(accountId: null);
    final r = await service.contribute(
      goalId: g.id,
      amount: const Money.clp(1),
      date: today,
      fromAccountId: 'C',
    );
    expect((r as GoalRejected).violation, GoalRuleViolation.invalidTransfer);
  });

  test('CA21.4: cumplir y reabrir', () async {
    final g = await createTrip();
    await service.complete(g.id);
    expect((await goals.getById(g.id))!.status, GoalStatus.completed);
    await service.reopen(g.id);
    expect((await goals.getById(g.id))!.status, GoalStatus.active);
  });

  test('CA21.5: eliminar un aporte elimina su transferencia', () async {
    final g = await createTrip();
    await service.contribute(
      goalId: g.id,
      amount: const Money.clp(100000),
      date: today,
      fromAccountId: 'C',
    );
    final c = (await goals.getContributions()).single;
    await service.deleteContribution(c.id);
    expect(await goals.getContributions(), isEmpty);
    expect(await movements.getAll(), isEmpty);
    final b = await balances();
    expect(b['C'], const Money.clp(500000));
    expect(b['S'], const Money.clp(0));
  });

  test('si se elimina la transferencia en Movimientos, el aporte deja de '
      'contar', () async {
    final g = await createTrip();
    await service.contribute(
      goalId: g.id,
      amount: const Money.clp(100000),
      date: today,
      fromAccountId: 'C',
    );
    final c = (await goals.getContributions()).single;
    await movements.deleteTransfer(c.transferId!);
    expect(await goals.getContributions(), isEmpty);
  });

  test('eliminar una meta conserva sus transferencias reales', () async {
    final g = await createTrip();
    await service.contribute(
      goalId: g.id,
      amount: const Money.clp(100000),
      date: today,
      fromAccountId: 'C',
    );
    await service.delete(g.id);
    expect(await goals.getAll(), isEmpty);
    expect(await goals.getContributions(), isEmpty);
    expect((await balances())['S'], const Money.clp(100000));
    final log = await db.select(db.changeLog).get();
    expect(log.where((l) => l.entity == 'goal').map((l) => l.action), [
      'create',
      'delete',
    ]);
  });
}
