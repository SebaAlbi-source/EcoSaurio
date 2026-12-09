import 'dart:async';

import 'package:ecosaurio/features/accounts/application/accounts_service.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter_test/flutter_test.dart';

class InMemoryAccountRepository implements AccountRepository {
  final _items = <String, Account>{};
  final _changes = StreamController<List<Account>>.broadcast();

  @override
  Future<List<Account>> getAll() async => _items.values.toList();

  @override
  Future<Account?> getById(String id) async => _items[id];

  @override
  Future<void> save(Account account) async {
    _items[account.id] = account;
    _changes.add(_items.values.toList());
  }

  @override
  Stream<List<Account>> watchAll() => _changes.stream;
}

void main() {
  late InMemoryAccountRepository repo;
  late AccountsService service;
  var counter = 0;

  setUp(() {
    repo = InMemoryAccountRepository();
    counter = 0;
    service = AccountsService(repo, newId: () => 'id${++counter}');
  });

  Future<Account> create(String name, {int balance = 0}) async {
    final result = await service.create(
      name: name,
      type: AccountType.checking,
      initialBalance: Money.clp(balance),
    );
    return (result as AccountSaved).account;
  }

  test(
    'toda cuenta creada queda activa y con el nombre sin espacios',
    () async {
      final account = await create('  Cuenta RUT  ', balance: -5000);
      expect(account.status, AccountStatus.active);
      expect(account.name, 'Cuenta RUT');
      expect(account.initialBalance, const Money.clp(-5000));
      expect(await repo.getById(account.id), account);
    },
  );

  test('rechaza crear con nombre vacío', () async {
    final result = await service.create(
      name: '   ',
      type: AccountType.cash,
      initialBalance: const Money.clp(0),
    );
    expect(
      (result as AccountRejected).violation,
      AccountRuleViolation.emptyName,
    );
    expect(await repo.getAll(), isEmpty);
  });

  test('rechaza crear un nombre repetido entre activas', () async {
    await create('Ahorro');
    final result = await service.create(
      name: ' AHORRO ',
      type: AccountType.savings,
      initialBalance: const Money.clp(0),
    );
    expect(
      (result as AccountRejected).violation,
      AccountRuleViolation.duplicateActiveName,
    );
  });

  test('no reactiva si existe otra activa con el mismo nombre', () async {
    final first = await create('Ahorro');
    await service.update(
      id: first.id,
      name: first.name,
      type: first.type,
      initialBalance: first.initialBalance,
      status: AccountStatus.inactive,
    );
    await create(' ahorro ');

    final result = await service.update(
      id: first.id,
      name: first.name,
      type: first.type,
      initialBalance: first.initialBalance,
      status: AccountStatus.active,
    );
    expect(
      (result as AccountRejected).violation,
      AccountRuleViolation.duplicateActiveName,
    );
    expect((await repo.getById(first.id))!.status, AccountStatus.inactive);
  });

  test('modificar el saldo inicial cambia el total de activas', () async {
    final a = await create('Banco', balance: 100000);
    await create('Efectivo', balance: 20000);
    await service.update(
      id: a.id,
      name: a.name,
      type: a.type,
      initialBalance: const Money.clp(0),
      status: AccountStatus.active,
    );
    expect(
      AccountBalances.totalOfActive(await repo.getAll(), Currency.clp),
      const Money.clp(20000),
    );
  });

  test('editar una cuenta inexistente avisa', () async {
    final result = await service.update(
      id: 'nada',
      name: 'X',
      type: AccountType.other,
      initialBalance: const Money.clp(0),
      status: AccountStatus.active,
    );
    expect(result, isA<AccountNotFound>());
  });
}
