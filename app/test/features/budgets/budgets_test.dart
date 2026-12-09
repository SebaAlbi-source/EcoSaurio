import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/encrypted_executor.dart';
import 'package:ecosaurio/features/budgets/application/budgets_service.dart';
import 'package:ecosaurio/features/budgets/data/drift_budget_repository.dart';
import 'package:ecosaurio/features/categories/data/drift_category_repository.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/persistence/encryption_checks.dart';

/// Servicio y repositorio de presupuestos sobre una base cifrada real.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  late AppDatabase db;
  late DriftBudgetRepository budgets;
  late BudgetsService service;
  var today = LocalDate(2026, 11, 20);
  var counter = 0;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('ecosaurio_bud_');
    db = AppDatabase(
      openEncryptedExecutor(
        File('${dir.path}/test.db'),
        key: keyA,
        inBackground: false,
      ),
    );
    counter = 0;
    today = LocalDate(2026, 11, 20);
    budgets = DriftBudgetRepository(db, clock: () => 5);
    service = BudgetsService(
      budgets,
      DriftCategoryRepository(db, clock: () => 5),
      newId: () => 'id${++counter}',
      today: () => today,
    );
  });
  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  test('crea con el límite desde el mes en curso', () async {
    final r = await service.create(
      categoryId: 'base-ex-food',
      monthlyLimit: const Money.clp(200000),
    );
    expect(r, isA<BudgetDone>());
    final b = (await budgets.getAll()).single;
    expect(b.categoryId, 'base-ex-food');
    expect(b.limitFor(LocalDate(2026, 11, 1)), const Money.clp(200000));
    expect(b.limitFor(LocalDate(2026, 10, 31)), isNull);
  });

  test('rechaza duplicado, categoría de ingreso y monto 0', () async {
    await service.create(
      categoryId: 'base-ex-food',
      monthlyLimit: const Money.clp(200000),
    );
    Future<BudgetRuleViolation?> violation(String category, int amount) async {
      final r = await service.create(
        categoryId: category,
        monthlyLimit: Money.clp(amount),
      );
      return r is BudgetRejected ? r.violation : null;
    }

    expect(
      await violation('base-ex-food', 1),
      BudgetRuleViolation.duplicateCategory,
    );
    expect(
      await violation('base-in-salary', 1),
      BudgetRuleViolation.invalidCategory,
    );
    expect(
      await violation('base-ex-transport', 0),
      BudgetRuleViolation.nonPositiveAmount,
    );
  });

  test('CA20.3: cambiar el límite en diciembre no toca noviembre', () async {
    await service.create(
      categoryId: 'base-ex-food',
      monthlyLimit: const Money.clp(200000),
    );
    final id = (await budgets.getAll()).single.id;
    today = LocalDate(2026, 12, 9);
    await service.changeLimit(
      budgetId: id,
      monthlyLimit: const Money.clp(250000),
    );
    // Un segundo cambio el mismo mes reemplaza al anterior.
    await service.changeLimit(
      budgetId: id,
      monthlyLimit: const Money.clp(260000),
    );
    final b = (await budgets.getAll()).single;
    expect(b.limits, hasLength(2));
    expect(b.limitFor(LocalDate(2026, 11, 30)), const Money.clp(200000));
    expect(b.limitFor(LocalDate(2026, 12, 1)), const Money.clp(260000));
  });

  test('eliminar es lógico, deja registro y libera la categoría', () async {
    await service.create(
      categoryId: 'base-ex-food',
      monthlyLimit: const Money.clp(200000),
    );
    final id = (await budgets.getAll()).single.id;
    expect(await service.delete(id), isA<BudgetDone>());
    expect(await budgets.getAll(), isEmpty);
    final log = await db.select(db.changeLog).get();
    expect(log.map((l) => '${l.entity}:${l.action}'), [
      'budget:create',
      'budget_limit:create',
      'budget:delete',
    ]);
    expect(
      await service.create(
        categoryId: 'base-ex-food',
        monthlyLimit: const Money.clp(1),
      ),
      isA<BudgetDone>(),
    );
  });

  test('watchAll avisa al cambiar un límite', () async {
    await service.create(
      categoryId: 'base-ex-food',
      monthlyLimit: const Money.clp(200000),
    );
    final id = (await budgets.getAll()).single.id;
    final emitted = <Money?>[];
    final sub = budgets.watchAll().listen(
      (list) => emitted.add(list.single.limitFor(LocalDate(2026, 11, 1))),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await service.changeLimit(
      budgetId: id,
      monthlyLimit: const Money.clp(300000),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await sub.cancel();
    expect(emitted.last, const Money.clp(300000));
  });
}
