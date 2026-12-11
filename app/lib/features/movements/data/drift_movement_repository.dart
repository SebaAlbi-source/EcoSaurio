import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:finance_core/finance_core.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/persistence/clock.dart';

/// Implementación de [MovementRepository] sobre la base local cifrada.
///
/// Cada escritura corre en una transacción y deja su registro en
/// `change_log`. Eliminar es lógico: marca `deleted_at`.
class DriftMovementRepository implements MovementRepository {
  DriftMovementRepository(this._db, {required this._clock});

  final AppDatabase _db;
  final Clock _clock;

  SimpleSelectStatement<$MovementsTable, MovementRow> _notDeleted() =>
      _db.select(_db.movements)..where((t) => t.deletedAt.isNull());

  @override
  Stream<List<Movement>> watchAll() =>
      _notDeleted().watch().map((rows) => rows.map(_toDomain).toList());

  @override
  Future<List<Movement>> getAll() async =>
      (await _notDeleted().get()).map(_toDomain).toList();

  @override
  Future<Movement?> getById(String id) async {
    final row = await (_notDeleted()..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<Transfer?> getTransfer(String transferId) async {
    final rows =
        await (_notDeleted()..where((t) => t.transferId.equals(transferId)))
            .get();
    if (rows.length != 2) return null;
    final legs = rows.map(_toDomain).toList();
    return Transfer(
      id: transferId,
      out: legs.firstWhere((m) => m.kind == MovementKind.transferOut),
      into: legs.firstWhere((m) => m.kind == MovementKind.transferIn),
    );
  }

  @override
  Future<void> save(Movement movement) {
    assert(!movement.kind.isTransfer, 'Usar saveTransfer');
    return _db.transaction(() => _upsert(movement, _clock()));
  }

  @override
  Future<void> saveTransfer(Transfer transfer) => _db.transaction(() async {
    final now = _clock();
    final existing = await (_db.select(
      _db.transfers,
    )..where((t) => t.id.equals(transfer.id))).getSingleOrNull();
    if (existing == null) {
      await _db
          .into(_db.transfers)
          .insert(
            TransfersCompanion.insert(
              id: transfer.id,
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (_db.update(
        _db.transfers,
      )..where((t) => t.id.equals(transfer.id))).write(
        TransfersCompanion(
          updatedAt: Value(now),
          version: Value(existing.version + 1),
        ),
      );
    }
    await _upsert(transfer.out, now);
    await _upsert(transfer.into, now);
  });

  @override
  Future<void> delete(String movementId) =>
      _db.transaction(() => _softDelete(movementId, _clock()));

  @override
  Future<void> deleteTransfer(String transferId) => _db.transaction(() async {
    final now = _clock();
    final legs =
        await (_notDeleted()..where((t) => t.transferId.equals(transferId)))
            .get();
    for (final leg in legs) {
      await _softDelete(leg.id, now);
    }
    await (_db.update(
      _db.transfers,
    )..where((t) => t.id.equals(transferId))).write(
      TransfersCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  });

  Future<void> _upsert(Movement m, int now) async {
    final existing = await (_db.select(
      _db.movements,
    )..where((t) => t.id.equals(m.id))).getSingleOrNull();
    final values = MovementsCompanion(
      id: Value(m.id),
      kind: Value(m.kind.name),
      amount: Value(m.amount.minorUnits),
      currency: Value(m.amount.currency.code),
      date: Value(m.date.toIso()),
      accountId: Value(m.accountId),
      categoryId: Value(m.categoryId),
      description: Value(m.description),
      transferId: Value(m.transferId),
      origin: Value(m.origin.name),
      status: Value(m.status.name),
      updatedAt: Value(now),
    );
    if (existing == null) {
      await _db
          .into(_db.movements)
          .insert(
            values.copyWith(createdAt: Value(now), version: const Value(1)),
          );
      await _log('create', m.id, null, _snapshot(m), now);
    } else {
      await (_db.update(_db.movements)..where((t) => t.id.equals(m.id))).write(
        values.copyWith(version: Value(existing.version + 1)),
      );
      await _log(
        'update',
        m.id,
        _snapshot(_toDomain(existing)),
        _snapshot(m),
        now,
      );
    }
  }

  Future<void> _softDelete(String id, int now) async {
    final existing = await (_notDeleted()..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (existing == null) return;
    await (_db.update(_db.movements)..where((t) => t.id.equals(id))).write(
      MovementsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        version: Value(existing.version + 1),
      ),
    );
    await _log('delete', id, _snapshot(_toDomain(existing)), null, now);
  }

  Future<void> _log(
    String action,
    String entityId,
    Map<String, Object?>? before,
    Map<String, Object?>? after,
    int now,
  ) => _db
      .into(_db.changeLog)
      .insert(
        ChangeLogCompanion.insert(
          entity: 'movement',
          entityId: entityId,
          action: action,
          before: Value(before == null ? null : jsonEncode(before)),
          after: Value(after == null ? null : jsonEncode(after)),
          at: now,
        ),
      );

  static Map<String, Object?> _snapshot(Movement m) => {
    'kind': m.kind.name,
    'amount': m.amount.minorUnits,
    'currency': m.amount.currency.code,
    'date': m.date.toIso(),
    'accountId': m.accountId,
    'categoryId': m.categoryId,
    'description': m.description,
    'transferId': m.transferId,
    'origin': m.origin.name,
    'status': m.status.name,
  };

  static Movement _toDomain(MovementRow row) => Movement(
    id: row.id,
    kind: MovementKind.values.byName(row.kind),
    amount: Money(row.amount, Currency.fromCode(row.currency)),
    date: LocalDate.parse(row.date),
    accountId: row.accountId,
    categoryId: row.categoryId,
    description: row.description,
    transferId: row.transferId,
    origin: MovementOrigin.values.byName(row.origin),
    status: MovementStatus.values.byName(row.status),
    recordedAt: row.createdAt,
  );
}
