import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/encrypted_executor.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/persistence/encryption_checks.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  late AppDatabase db;
  late DriftAccountRepository repo;
  var now = 1000;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('ecosaurio_acc_');
    db = AppDatabase(
      openEncryptedExecutor(
        File('${dir.path}/test.db'),
        key: keyA,
        inBackground: false,
      ),
    );
    now = 1000;
    repo = DriftAccountRepository(db, clock: () => now);
  });
  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  const base = Account(
    id: 'a1',
    name: 'Banco',
    type: AccountType.checking,
    initialBalance: Money.clp(100000),
    status: AccountStatus.active,
  );

  test('crea y lee una cuenta con todos sus campos', () async {
    await repo.save(base);
    expect(await repo.getById('a1'), base);
    expect(await repo.getAll(), [base]);
  });

  test('edita, desactiva y reactiva conservando los datos', () async {
    await repo.save(base);
    now = 2000;
    final edited = base.copyWith(
      name: 'Banco Estado',
      type: AccountType.demand,
      initialBalance: const Money.clp(0),
    );
    await repo.save(edited);
    expect(await repo.getById('a1'), edited);

    final inactive = edited.copyWith(status: AccountStatus.inactive);
    await repo.save(inactive);
    expect(await repo.getById('a1'), inactive);
    expect(await repo.getAll(), [inactive]);

    final reactivated = inactive.copyWith(status: AccountStatus.active);
    await repo.save(reactivated);
    expect(await repo.getById('a1'), reactivated);
  });

  test(
    'cada edición sube la versión y conserva la fecha de creación',
    () async {
      await repo.save(base);
      now = 5000;
      await repo.save(base.copyWith(name: 'Otro'));
      final row = await db.select(db.accounts).getSingle();
      expect(row.version, 2);
      expect(row.createdAt, 1000);
      expect(row.updatedAt, 5000);
      expect(row.deletedAt, isNull);
      expect(row.currency, 'CLP');
    },
  );

  test('lista en orden de creación y avisa los cambios', () async {
    final emitted = <List<String>>[];
    final sub = repo.watchAll().listen(
      (list) => emitted.add(list.map((a) => a.id).toList()),
    );
    await repo.save(base);
    now = 2000;
    await repo.save(base.copyWith().copyWithId('a2', name: 'Efectivo'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await sub.cancel();
    expect(emitted.last, ['a1', 'a2']);
  });
}

extension on Account {
  Account copyWithId(String id, {required String name}) => Account(
    id: id,
    name: name,
    type: type,
    initialBalance: initialBalance,
    status: status,
  );
}
