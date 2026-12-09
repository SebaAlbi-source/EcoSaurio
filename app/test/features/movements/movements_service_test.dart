import 'dart:async';

import 'package:ecosaurio/features/categories/application/categories_service.dart';
import 'package:ecosaurio/features/movements/application/movements_service.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../accounts/accounts_service_test.dart' show InMemoryAccountRepository;

class InMemoryMovementRepository implements MovementRepository {
  final items = <String, Movement>{};

  @override
  Future<List<Movement>> getAll() async => items.values.toList();

  @override
  Future<Movement?> getById(String id) async => items[id];

  @override
  Future<Transfer?> getTransfer(String transferId) async {
    final legs = items.values.where((m) => m.transferId == transferId);
    if (legs.length != 2) return null;
    return Transfer(
      id: transferId,
      out: legs.firstWhere((m) => m.kind == MovementKind.transferOut),
      into: legs.firstWhere((m) => m.kind == MovementKind.transferIn),
    );
  }

  @override
  Future<void> save(Movement movement) async => items[movement.id] = movement;

  @override
  Future<void> saveTransfer(Transfer transfer) async {
    items[transfer.out.id] = transfer.out;
    items[transfer.into.id] = transfer.into;
  }

  @override
  Future<void> delete(String movementId) async => items.remove(movementId);

  @override
  Future<void> deleteTransfer(String transferId) async =>
      items.removeWhere((_, m) => m.transferId == transferId);

  @override
  Stream<List<Movement>> watchAll() => const Stream.empty();
}

class InMemoryCategoryRepository implements CategoryRepository {
  final items = {for (final c in BaseCategories.all) c.id: c};

  @override
  Future<List<Category>> getAll() async => items.values.toList();

  @override
  Future<void> save(Category category) async => items[category.id] = category;

  @override
  Stream<List<Category>> watchAll() => const Stream.empty();
}

void main() {
  final today = LocalDate(2026, 12, 9);
  late InMemoryAccountRepository accounts;
  late InMemoryMovementRepository movements;
  late InMemoryCategoryRepository categories;
  late MovementsService service;
  late CategoriesService categoriesService;
  var counter = 0;

  setUp(() async {
    counter = 0;
    accounts = InMemoryAccountRepository();
    movements = InMemoryMovementRepository();
    categories = InMemoryCategoryRepository();
    service = MovementsService(
      movements,
      accounts,
      categories,
      newId: () => 'id${++counter}',
      today: () => today,
    );
    categoriesService = CategoriesService(
      categories,
      newId: () => 'cat${++counter}',
    );
    for (final (id, active) in [('A', true), ('B', true), ('X', false)]) {
      await accounts.save(
        Account(
          id: id,
          name: id,
          type: AccountType.demand,
          initialBalance: const Money.clp(100000),
          status: active ? AccountStatus.active : AccountStatus.inactive,
        ),
      );
    }
  });

  Future<MovementCommandResult> spend({
    int amount = 5000,
    String account = 'A',
    String category = 'base-ex-food',
    LocalDate? date,
    String? description,
  }) => service.create(
    kind: MovementKind.expense,
    amount: Money.clp(amount),
    date: date ?? today,
    accountId: account,
    categoryId: category,
    description: description,
  );

  test('registra un gasto manual confirmado con descripción limpia', () async {
    expect(await spend(description: '  Almacén  '), isA<MovementSaved>());
    final m = movements.items.values.single;
    expect(m.origin, MovementOrigin.manual);
    expect(m.status, MovementStatus.confirmed);
    expect(m.description, 'Almacén');
  });

  test(
    'rechaza fecha futura, cuenta desactivada y categoría de otro tipo',
    () async {
      expect(
        ((await spend(
          date: LocalDate(2026, 12, 10),
        )) as MovementRejected).violation,
        MovementRuleViolation.futureDate,
      );
      expect(
        ((await spend(account: 'X')) as MovementRejected).violation,
        MovementRuleViolation.inactiveAccount,
      );
      expect(
        ((await spend(
          category: 'base-in-salary',
        )) as MovementRejected).violation,
        MovementRuleViolation.invalidCategory,
      );
      expect(movements.items, isEmpty);
    },
  );

  test(
    'D2: no se edita ni elimina un movimiento de una cuenta desactivada',
    () async {
      await spend();
      final id = movements.items.keys.single;
      final a = (await accounts.getById('A'))!;
      await accounts.save(a.copyWith(status: AccountStatus.inactive));
      final edit = await service.update(
        id: id,
        amount: const Money.clp(1),
        date: today,
        accountId: 'B',
        categoryId: 'base-ex-food',
      );
      expect(
        (edit as MovementRejected).violation,
        MovementRuleViolation.inactiveAccount,
      );
      expect(await service.delete(id), isA<MovementRejected>());
    },
  );

  test('editar quita la descripción si queda vacía', () async {
    await spend(description: 'algo');
    final id = movements.items.keys.single;
    await service.update(
      id: id,
      amount: const Money.clp(9000),
      date: today,
      accountId: 'B',
      categoryId: 'base-ex-transport',
      description: '   ',
    );
    final m = movements.items[id]!;
    expect(m.description, isNull);
    expect(m.amount, const Money.clp(9000));
    expect(m.accountId, 'B');
  });

  test(
    'CA11.3: archivada no sirve para uno nuevo pero se conserva al editar',
    () async {
      final created = (await categoriesService.create(
        name: 'Café',
        kind: CategoryKind.expense,
      )) as CategorySaved;
      await spend(category: created.category.id);
      final id = movements.items.keys.single;
      await categoriesService.update(
        id: created.category.id,
        name: 'Café',
        archived: true,
      );
      expect(
        ((await spend(
          category: created.category.id,
        )) as MovementRejected).violation,
        MovementRuleViolation.archivedCategory,
      );
      final edit = await service.update(
        id: id,
        amount: const Money.clp(3000),
        date: today,
        accountId: 'A',
        categoryId: created.category.id,
      );
      expect(edit, isA<MovementSaved>());
    },
  );

  test('transferencias: crea, edita y elimina ambos lados', () async {
    final result = await service.createTransfer(
      fromAccountId: 'A',
      toAccountId: 'B',
      amount: const Money.clp(20000),
      date: today,
    );
    expect(result, isA<MovementSaved>());
    final transferId = movements.items.values.first.transferId!;
    await service.updateTransfer(
      transferId: transferId,
      fromAccountId: 'B',
      toAccountId: 'A',
      amount: const Money.clp(1000),
      date: today,
    );
    final t = (await movements.getTransfer(transferId))!;
    expect(t.fromAccountId, 'B');
    expect(t.amount, const Money.clp(1000));
    expect(await service.deleteTransfer(transferId), isA<MovementSaved>());
    expect(movements.items, isEmpty);
  });

  test(
    'CA6.4: no transfiere a la misma cuenta ni hacia una desactivada',
    () async {
      Future<MovementRuleViolation> fail(String from, String to) async =>
          ((await service.createTransfer(
            fromAccountId: from,
            toAccountId: to,
            amount: const Money.clp(1000),
            date: today,
          )) as MovementRejected).violation;
      expect(await fail('A', 'A'), MovementRuleViolation.sameAccount);
      expect(await fail('A', 'X'), MovementRuleViolation.inactiveAccount);
      expect(await fail('X', 'A'), MovementRuleViolation.inactiveAccount);
    },
  );

  test('categorías: no repite nombre por tipo y la base no cambia', () async {
    final dup = await categoriesService.create(
      name: ' sueldo ',
      kind: CategoryKind.income,
    );
    expect(
      (dup as CategoryRejected).violation,
      CategoryRuleViolation.duplicateName,
    );
    final base = await categoriesService.update(
      id: 'base-in-salary',
      name: 'Salario',
      archived: false,
    );
    expect(
      (base as CategoryRejected).violation,
      CategoryRuleViolation.baseIsFixed,
    );
  });
}
