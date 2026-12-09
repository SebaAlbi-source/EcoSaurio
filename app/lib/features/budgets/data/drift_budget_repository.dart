import 'package:drift/drift.dart';
import 'package:finance_core/finance_core.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/persistence/change_log_writer.dart';
import '../../../core/persistence/clock.dart';

/// Implementación de [BudgetRepository] sobre la base local cifrada.
class DriftBudgetRepository implements BudgetRepository {
  DriftBudgetRepository(this._db, {required this._clock});

  final AppDatabase _db;
  final Clock _clock;

  static String monthKey(LocalDate month) => month.toIso().substring(0, 7);

  static LocalDate parseMonth(String key) => LocalDate.parse('$key-01');

  Future<List<Budget>> _load() async {
    final budgets =
        await (_db.select(_db.budgets)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get();
    final limits = await (_db.select(
      _db.budgetLimits,
    )..where((t) => t.deletedAt.isNull())).get();
    return [
      for (final b in budgets)
        Budget(
          id: b.id,
          categoryId: b.categoryId,
          limits: [
            for (final l in limits)
              if (l.budgetId == b.id) _limit(l),
          ],
        ),
    ];
  }

  @override
  Stream<List<Budget>> watchAll() => _db
      .customSelect('SELECT 1', readsFrom: {_db.budgets, _db.budgetLimits})
      .watch()
      .asyncMap((_) => _load());

  @override
  Future<List<Budget>> getAll() => _load();

  @override
  Future<Budget?> getById(String id) async {
    for (final b in await _load()) {
      if (b.id == id) return b;
    }
    return null;
  }

  @override
  Future<void> create(Budget budget) => _db.transaction(() async {
    final now = _clock();
    await _db
        .into(_db.budgets)
        .insert(
          BudgetsCompanion.insert(
            id: budget.id,
            categoryId: budget.categoryId,
            createdAt: now,
            updatedAt: now,
          ),
        );
    await _log('create', 'budget', budget.id, null, {
      'categoryId': budget.categoryId,
    }, now);
    for (final l in budget.limits) {
      await _saveLimit(budget.id, l, now);
    }
  });

  @override
  Future<void> saveLimit(String budgetId, BudgetLimit limit) =>
      _db.transaction(() async {
        final now = _clock();
        await _saveLimit(budgetId, limit, now);
      });

  Future<void> _saveLimit(String budgetId, BudgetLimit l, int now) async {
    final month = monthKey(l.fromMonth);
    final existing =
        await (_db.select(_db.budgetLimits)..where(
              (t) =>
                  t.budgetId.equals(budgetId) &
                  t.fromMonth.equals(month) &
                  t.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    if (existing == null) {
      await _db
          .into(_db.budgetLimits)
          .insert(
            BudgetLimitsCompanion.insert(
              id: l.id,
              budgetId: budgetId,
              fromMonth: month,
              amount: l.amount.minorUnits,
              currency: l.amount.currency.code,
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _log('create', 'budget_limit', l.id, null, _snapshot(l), now);
    } else {
      await (_db.update(
        _db.budgetLimits,
      )..where((t) => t.id.equals(existing.id))).write(
        BudgetLimitsCompanion(
          amount: Value(l.amount.minorUnits),
          currency: Value(l.amount.currency.code),
          updatedAt: Value(now),
          version: Value(existing.version + 1),
        ),
      );
      await _log(
        'update',
        'budget_limit',
        existing.id,
        _snapshot(_limit(existing)),
        _snapshot(l),
        now,
      );
    }
  }

  @override
  Future<void> delete(String budgetId) => _db.transaction(() async {
    final now = _clock();
    final existing = await (_db.select(
      _db.budgets,
    )..where((t) => t.id.equals(budgetId))).getSingleOrNull();
    if (existing == null || existing.deletedAt != null) return;
    await (_db.update(_db.budgets)..where((t) => t.id.equals(budgetId))).write(
      BudgetsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        version: Value(existing.version + 1),
      ),
    );
    await _log(
      'delete',
      'budget',
      budgetId,
      {'categoryId': existing.categoryId},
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

  static Map<String, Object?> _snapshot(BudgetLimit l) => {
    'fromMonth': monthKey(l.fromMonth),
    'amount': l.amount.minorUnits,
  };

  static BudgetLimit _limit(BudgetLimitRow row) => BudgetLimit(
    id: row.id,
    fromMonth: parseMonth(row.fromMonth),
    amount: Money(row.amount, Currency.fromCode(row.currency)),
  );
}
