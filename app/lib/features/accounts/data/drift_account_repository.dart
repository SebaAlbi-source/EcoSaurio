import 'package:drift/drift.dart';
import 'package:finance_core/finance_core.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/persistence/clock.dart';

/// Implementación de [AccountRepository] sobre la base local cifrada.
class DriftAccountRepository implements AccountRepository {
  DriftAccountRepository(this._db, {required this._clock});

  final AppDatabase _db;
  final Clock _clock;

  SimpleSelectStatement<$AccountsTable, AccountRow> _notDeleted() =>
      _db.select(_db.accounts)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);

  @override
  Stream<List<Account>> watchAll() =>
      _notDeleted().watch().map((rows) => rows.map(_toDomain).toList());

  @override
  Future<List<Account>> getAll() async =>
      (await _notDeleted().get()).map(_toDomain).toList();

  @override
  Future<Account?> getById(String id) async {
    final row = await (_db.select(
      _db.accounts,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<void> save(Account account) => _db.transaction(() async {
    final now = _clock();
    final existing = await (_db.select(
      _db.accounts,
    )..where((t) => t.id.equals(account.id))).getSingleOrNull();
    final values = AccountsCompanion(
      id: Value(account.id),
      name: Value(account.name),
      type: Value(account.type.name),
      currency: Value(account.currency.code),
      initialBalance: Value(account.initialBalance.minorUnits),
      status: Value(account.status.name),
      updatedAt: Value(now),
    );
    if (existing == null) {
      await _db
          .into(_db.accounts)
          .insert(
            values.copyWith(createdAt: Value(now), version: const Value(1)),
          );
    } else {
      await (_db.update(_db.accounts)..where((t) => t.id.equals(account.id)))
          .write(values.copyWith(version: Value(existing.version + 1)));
    }
  });

  static Account _toDomain(AccountRow row) => Account(
    id: row.id,
    name: row.name,
    type: AccountType.values.byName(row.type),
    initialBalance: Money(row.initialBalance, Currency.fromCode(row.currency)),
    status: AccountStatus.values.byName(row.status),
  );
}
