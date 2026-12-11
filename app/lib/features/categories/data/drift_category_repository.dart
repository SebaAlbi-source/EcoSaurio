import 'package:drift/drift.dart';
import 'package:finance_core/finance_core.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/persistence/clock.dart';

/// Implementación de [CategoryRepository] sobre la base local cifrada.
class DriftCategoryRepository implements CategoryRepository {
  DriftCategoryRepository(this._db, {required this._clock});

  final AppDatabase _db;
  final Clock _clock;

  SimpleSelectStatement<$CategoriesTable, CategoryRow> _notDeleted() =>
      _db.select(_db.categories)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([
          (t) => OrderingTerm.desc(t.isBase),
          (t) => OrderingTerm.asc(t.createdAt),
          (t) => OrderingTerm.asc(t.name),
        ]);

  @override
  Stream<List<Category>> watchAll() =>
      _notDeleted().watch().map((rows) => rows.map(_toDomain).toList());

  @override
  Future<List<Category>> getAll() async =>
      (await _notDeleted().get()).map(_toDomain).toList();

  @override
  Future<void> save(Category category) => _db.transaction(() async {
    final now = _clock();
    final existing = await (_db.select(
      _db.categories,
    )..where((t) => t.id.equals(category.id))).getSingleOrNull();
    final values = CategoriesCompanion(
      id: Value(category.id),
      name: Value(category.name),
      kind: Value(category.kind.name),
      isBase: Value(category.isBase),
      archived: Value(category.archived),
      updatedAt: Value(now),
    );
    if (existing == null) {
      await _db
          .into(_db.categories)
          .insert(
            values.copyWith(createdAt: Value(now), version: const Value(1)),
          );
    } else {
      await (_db.update(_db.categories)..where((t) => t.id.equals(category.id)))
          .write(values.copyWith(version: Value(existing.version + 1)));
    }
  });

  static Category _toDomain(CategoryRow row) => Category(
    id: row.id,
    name: row.name,
    kind: CategoryKind.values.byName(row.kind),
    isBase: row.isBase,
    archived: row.archived,
  );
}
