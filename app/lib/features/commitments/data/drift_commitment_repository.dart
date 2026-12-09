import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:finance_core/finance_core.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/persistence/clock.dart';
import '../../movements/data/drift_movement_repository.dart';

/// Implementación de [CommitmentRepository] sobre la base local cifrada.
class DriftCommitmentRepository implements CommitmentRepository {
  DriftCommitmentRepository(this._db, {required this._clock})
    : _movements = DriftMovementRepository(_db, clock: _clock);

  final AppDatabase _db;
  final Clock _clock;
  final DriftMovementRepository _movements;

  SimpleSelectStatement<$CommitmentsTable, CommitmentRow> _notDeleted() =>
      _db.select(_db.commitments)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);

  @override
  Stream<List<Commitment>> watchAll() =>
      _notDeleted().watch().map((rows) => rows.map(_toDomain).toList());

  @override
  Future<List<Commitment>> getAll() async =>
      (await _notDeleted().get()).map(_toDomain).toList();

  @override
  Future<Commitment?> getById(String id) async {
    final row = await (_notDeleted()..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<void> save(Commitment c) => _db.transaction(() async {
    final now = _clock();
    final existing = await (_db.select(
      _db.commitments,
    )..where((t) => t.id.equals(c.id))).getSingleOrNull();
    final values = CommitmentsCompanion(
      id: Value(c.id),
      kind: Value(c.kind.name),
      name: Value(c.name),
      categoryId: Value(c.categoryId),
      estimatedAmount: Value(c.estimatedAmount.minorUnits),
      currency: Value(c.estimatedAmount.currency.code),
      frequency: Value(c.schedule.frequency.name),
      intervalCount: Value(c.schedule.every),
      intervalUnit: Value(c.schedule.unit.name),
      firstDue: Value(c.schedule.firstDue.toIso()),
      activeFrom: Value(c.activeFrom.toIso()),
      accountId: Value(c.accountId),
      status: Value(c.status.name),
      updatedAt: Value(now),
    );
    if (existing == null) {
      await _db
          .into(_db.commitments)
          .insert(
            values.copyWith(createdAt: Value(now), version: const Value(1)),
          );
      await _log('create', c.id, null, _snapshot(c), now);
    } else {
      await (_db.update(_db.commitments)..where((t) => t.id.equals(c.id)))
          .write(values.copyWith(version: Value(existing.version + 1)));
      await _log(
        'update',
        c.id,
        _snapshot(_toDomain(existing)),
        _snapshot(c),
        now,
      );
    }
  });

  /// Resoluciones vigentes. Una resolución pagada cuyo movimiento fue
  /// eliminado deja de contar (CA16.4).
  Selectable<ResolutionRow> _validResolutions() {
    final query =
        _db.select(_db.commitmentResolutions).join([
          leftOuterJoin(
            _db.movements,
            _db.movements.id.equalsExp(_db.commitmentResolutions.movementId),
          ),
        ])..where(
          _db.commitmentResolutions.deletedAt.isNull() &
              (_db.commitmentResolutions.movementId.isNull() |
                  _db.movements.deletedAt.isNull()),
        );
    return query.map((row) => row.readTable(_db.commitmentResolutions));
  }

  @override
  Stream<List<Resolution>> watchResolutions() =>
      _validResolutions().watch().map((rows) => rows.map(_resolution).toList());

  @override
  Future<List<Resolution>> getResolutions() async =>
      (await _validResolutions().get()).map(_resolution).toList();

  @override
  Future<void> confirmWithNewMovement(
    Resolution resolution,
    Movement payment,
  ) => _db.transaction(() async {
    await _movements.save(payment);
    await _insertResolution(resolution, _clock());
  });

  @override
  Future<void> saveResolution(Resolution resolution) =>
      _db.transaction(() => _insertResolution(resolution, _clock()));

  @override
  Future<void> deleteResolution(String resolutionId) =>
      _db.transaction(() async {
        final existing = await (_db.select(
          _db.commitmentResolutions,
        )..where((t) => t.id.equals(resolutionId))).getSingleOrNull();
        if (existing == null) return;
        await (_db.delete(
          _db.commitmentResolutions,
        )..where((t) => t.id.equals(resolutionId))).go();
        await _log(
          'delete',
          resolutionId,
          _resolutionSnapshot(_resolution(existing)),
          null,
          _clock(),
          entity: 'resolution',
        );
      });

  Future<void> _insertResolution(Resolution r, int now) async {
    // Una resolución anterior del mismo vencimiento solo puede quedar si su
    // pago fue eliminado; se reemplaza dejando registro.
    final stale =
        await (_db.select(_db.commitmentResolutions)..where(
              (t) =>
                  t.commitmentId.equals(r.commitmentId) &
                  t.dueDate.equals(r.dueDate.toIso()),
            ))
            .get();
    for (final old in stale) {
      await (_db.delete(
        _db.commitmentResolutions,
      )..where((t) => t.id.equals(old.id))).go();
      await _log(
        'delete',
        old.id,
        _resolutionSnapshot(_resolution(old)),
        null,
        now,
        entity: 'resolution',
      );
    }
    await _db
        .into(_db.commitmentResolutions)
        .insert(
          CommitmentResolutionsCompanion.insert(
            id: r.id,
            commitmentId: r.commitmentId,
            dueDate: r.dueDate.toIso(),
            status: r.status.name,
            movementId: Value(r.movementId),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await _log(
      'create',
      r.id,
      null,
      _resolutionSnapshot(r),
      now,
      entity: 'resolution',
    );
  }

  Future<void> _log(
    String action,
    String entityId,
    Map<String, Object?>? before,
    Map<String, Object?>? after,
    int now, {
    String entity = 'commitment',
  }) => _db
      .into(_db.changeLog)
      .insert(
        ChangeLogCompanion.insert(
          entity: entity,
          entityId: entityId,
          action: action,
          before: Value(before == null ? null : jsonEncode(before)),
          after: Value(after == null ? null : jsonEncode(after)),
          at: now,
        ),
      );

  static Map<String, Object?> _snapshot(Commitment c) => {
    'kind': c.kind.name,
    'name': c.name,
    'categoryId': c.categoryId,
    'estimatedAmount': c.estimatedAmount.minorUnits,
    'frequency': c.schedule.frequency.name,
    'every': c.schedule.every,
    'unit': c.schedule.unit.name,
    'firstDue': c.schedule.firstDue.toIso(),
    'activeFrom': c.activeFrom.toIso(),
    'accountId': c.accountId,
    'status': c.status.name,
  };

  static Map<String, Object?> _resolutionSnapshot(Resolution r) => {
    'commitmentId': r.commitmentId,
    'dueDate': r.dueDate.toIso(),
    'status': r.status.name,
    'movementId': r.movementId,
  };

  static Commitment _toDomain(CommitmentRow row) => Commitment(
    id: row.id,
    kind: CommitmentKind.values.byName(row.kind),
    name: row.name,
    categoryId: row.categoryId,
    estimatedAmount: Money(
      row.estimatedAmount,
      Currency.fromCode(row.currency),
    ),
    schedule: Schedule(
      LocalDate.parse(row.firstDue),
      Frequency.values.byName(row.frequency),
      every: row.intervalCount,
      unit: ScheduleUnit.values.byName(row.intervalUnit),
    ),
    activeFrom: LocalDate.parse(row.activeFrom),
    accountId: row.accountId,
    status: CommitmentStatus.values.byName(row.status),
  );

  static Resolution _resolution(ResolutionRow row) => Resolution(
    id: row.id,
    commitmentId: row.commitmentId,
    dueDate: LocalDate.parse(row.dueDate),
    status: ResolutionStatus.values.byName(row.status),
    movementId: row.movementId,
  );
}
