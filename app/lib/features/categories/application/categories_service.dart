import 'package:finance_core/finance_core.dart';

sealed class CategoryCommandResult {
  const CategoryCommandResult();
}

final class CategorySaved extends CategoryCommandResult {
  const CategorySaved(this.category);
  final Category category;
}

final class CategoryRejected extends CategoryCommandResult {
  const CategoryRejected(this.violation);
  final CategoryRuleViolation violation;
}

final class CategoryNotFound extends CategoryCommandResult {
  const CategoryNotFound();
}

/// Casos de uso de categorías propias (US-11).
class CategoriesService {
  CategoriesService(this._repository, {required this._newId});

  final CategoryRepository _repository;
  final String Function() _newId;

  Future<CategoryCommandResult> create({
    required String name,
    required CategoryKind kind,
  }) async {
    final violation = CategoryRules.validateName(
      name,
      kind: kind,
      others: await _repository.getAll(),
    );
    if (violation != null) return CategoryRejected(violation);
    final category = Category(
      id: _newId(),
      name: CategoryRules.normalizeName(name),
      kind: kind,
    );
    await _repository.save(category);
    return CategorySaved(category);
  }

  /// Renombra y/o archiva una categoría propia. Las base no cambian.
  Future<CategoryCommandResult> update({
    required String id,
    required String name,
    required bool archived,
  }) async {
    final all = await _repository.getAll();
    final current = all.where((c) => c.id == id).firstOrNull;
    if (current == null) return const CategoryNotFound();
    final updated = current.copyWith(
      name: CategoryRules.normalizeName(name),
      archived: archived,
    );
    final violation = CategoryRules.validateUpdate(
      current,
      updated,
      others: all,
    );
    if (violation != null) return CategoryRejected(violation);
    await _repository.save(updated);
    return CategorySaved(updated);
  }
}
