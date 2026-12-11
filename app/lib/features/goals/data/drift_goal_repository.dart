import 'package:drift/drift.dart';
import 'package:finance_core/finance_core.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/persistence/change_log_writer.dart';
import '../../../core/persistence/clock.dart';
import '../../movements/data/drift_movement_repository.dart';

/// Implementación de [GoalRepository] sobre la base local cifrada.
class DriftGoalRepository implements GoalRepository {
  DriftGoalRepository(this._db, {required this._clock})
    : _movements = DriftMovementRepository(_db, clock: _clock);

  final AppDatabase _db;
  final Clock _clock;
  final DriftMovementRepository _movements;

  SimpleSelectStatement<$GoalsTable, GoalRow> _notDeleted() =>
      _db.select(_db.goals)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);

  @override
  Stream<List<Goal>> watchAll() =>
      _notDeleted().watch().map((rows) => rows.map(_toDomain).toList());

  @override
  Future<List<Goal>> getAll() async =>
      (await _notDeleted().get()).map(_toDomain).toList();

  @override
  Future<Goal?> getById(String id) async {
    final row = await (_notDeleted()..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<void> save(Goal g) => _db.transaction(() async {
    final now = _clock();
    final existing = await (_db.select(
      _db.goals,
    )..where((t) => t.id.equals(g.id))).getSingleOrNull();
    final values = GoalsCompanion(
      id: Value(g.id),
      name: Value(g.name),
      targetAmount: Value(g.targetAmount.minorUnits),
      currency: Value(g.targetAmount.currency.code),
      targetDate: Value(g.targetDate?.toIso()),
      accountId: Value(g.accountId),
      status: Value(g.status.name),
      updatedAt: Value(now),
    );
    if (existing == null) {
      await _db
          .into(_db.goals)
          .insert(
            values.copyWith(createdAt: Value(now), version: const Value(1)),
          );
      await _log('create', 'goal', g.id, null, _snapshot(g), now);
    } else {
      await (_db.update(_db.goals)..where((t) => t.id.equals(g.id))).write(
        values.copyWith(version: Value(existing.version + 1)),
      );
      await _log(
        'update',
        'goal',
        g.id,
        _snapshot(_toDomain(existing)),
        _snapshot(g),
        now,
      );
    }
  });

  @override
  Future<void> delete(String goalId) => _db.transaction(() async {
    final now = _clock();
    final existing = await (_db.select(
      _db.goals,
    )..where((t) => t.id.equals(goalId))).getSingleOrNull();
    if (existing == null || existing.deletedAt != null) return;
    await (_db.update(_db.goals)..where((t) => t.id.equals(goalId))).write(
      GoalsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        version: Value(existing.version + 1),
      ),
    );
    await (_db.update(
      _db.goalContributions,
    )..where((t) => t.goalId.equals(goalId) & t.deletedAt.isNull())).write(
      GoalContributionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
    await _log(
      'delete',
      'goal',
      goalId,
      _snapshot(_toDomain(existing)),
      null,
      now,
    );
  });

  /// Aportes vigentes. Un aporte cuya transferencia se eliminó desde
  /// Movimientos deja de contar: el dinero volvió a su cuenta.
  Selectable<GoalContributionRow> _validContributions() {
    final query =
        _db.select(_db.goalContributions).join([
          leftOuterJoin(
            _db.transfers,
            _db.transfers.id.equalsExp(_db.goalContributions.transferId),
          ),
        ])..where(
          _db.goalContributions.deletedAt.isNull() &
              (_db.goalContributions.transferId.isNull() |
                  _db.transfers.deletedAt.isNull()),
        );
    return query.map((row) => row.readTable(_db.goalContributions));
  }

  @override
  Stream<List<GoalContribution>> watchContributions() => _validContributions()
      .watch()
      .map((rows) => rows.map(_contribution).toList());

  @override
  Future<List<GoalContribution>> getContributions() async =>
      (await _validContributions().get()).map(_contribution).toList();

  @override
  Future<void> addContribution(GoalContribution c, [Transfer? transfer]) =>
      _db.transaction(() async {
        final now = _clock();
        if (transfer != null) await _movements.saveTransfer(transfer);
        await _db
            .into(_db.goalContributions)
            .insert(
              GoalContributionsCompanion.insert(
                id: c.id,
                goalId: c.goalId,
                amount: c.amount.minorUnits,
                currency: c.amount.currency.code,
                date: c.date.toIso(),
                note: Value(c.note),
                transferId: Value(transfer?.id ?? c.transferId),
                createdAt: now,
                updatedAt: now,
              ),
            );
        await _log(
          'create',
          'goal_contribution',
          c.id,
          null,
          _contributionSnapshot(c),
          now,
        );
      });

  @override
  Future<void> deleteContribution(String id) => _db.transaction(() async {
    final now = _clock();
    final existing = await (_db.select(
      _db.goalContributions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (existing == null || existing.deletedAt != null) return;
    await (_db.update(
      _db.goalContributions,
    )..where((t) => t.id.equals(id))).write(
      GoalContributionsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        version: Value(existing.version + 1),
      ),
    );
    if (existing.transferId != null) {
      await _movements.deleteTransfer(existing.transferId!);
    }
    await _log(
      'delete',
      'goal_contribution',
      id,
      _contributionSnapshot(_contribution(existing)),
      null,
      now,
    );
  });

  Future<void> _log(
    String action,
    String entity,
    String id,
    Map<String, Object?>? before,
    Map<String, Object?>? after,
    int now,
  ) => writeChangeLog(
    _db,
    entity: entity,
    entityId: id,
    action: action,
    before: before,
    after: after,
    at: now,
  );

  static Map<String, Object?> _snapshot(Goal g) => {
    'name': g.name,
    'targetAmount': g.targetAmount.minorUnits,
    'targetDate': g.targetDate?.toIso(),
    'accountId': g.accountId,
    'status': g.status.name,
  };

  static Map<String, Object?> _contributionSnapshot(GoalContribution c) => {
    'goalId': c.goalId,
    'amount': c.amount.minorUnits,
    'date': c.date.toIso(),
    'note': c.note,
    'transferId': c.transferId,
  };

  static Goal _toDomain(GoalRow row) => Goal(
    id: row.id,
    name: row.name,
    targetAmount: Money(row.targetAmount, Currency.fromCode(row.currency)),
    status: GoalStatus.values.byName(row.status),
    targetDate: row.targetDate == null
        ? null
        : LocalDate.parse(row.targetDate!),
    accountId: row.accountId,
  );

  static GoalContribution _contribution(GoalContributionRow row) =>
      GoalContribution(
        id: row.id,
        goalId: row.goalId,
        amount: Money(row.amount, Currency.fromCode(row.currency)),
        date: LocalDate.parse(row.date),
        note: row.note,
        transferId: row.transferId,
      );
}
