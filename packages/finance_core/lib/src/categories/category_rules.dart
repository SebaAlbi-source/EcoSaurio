import '../text/text_key.dart';
import 'category.dart';

enum CategoryRuleViolation {
  emptyName,
  nameTooLong,

  /// Ya existe otra categoría del mismo tipo con ese nombre.
  duplicateName,

  /// Las categorías base no se renombran ni se archivan.
  baseIsFixed,
}

/// Reglas de categorías (PLAN del Sprint 2, sección 3).
abstract final class CategoryRules {
  static const maxNameLength = 30;

  static String normalizeName(String raw) => raw.trim();

  /// Valida el nombre de una categoría propia de tipo [kind]. Compara contra
  /// todas las del mismo tipo, archivadas incluidas, sin distinguir mayúsculas
  /// ni espacios exteriores.
  static CategoryRuleViolation? validateName(
    String raw, {
    required CategoryKind kind,
    required Iterable<Category> others,
    String? selfId,
  }) {
    final name = normalizeName(raw);
    if (name.isEmpty) return CategoryRuleViolation.emptyName;
    if (name.length > maxNameLength) return CategoryRuleViolation.nameTooLong;
    final key = TextKey.of(name);
    final clash = others.any(
      (c) => c.id != selfId && c.kind == kind && TextKey.of(c.name) == key,
    );
    return clash ? CategoryRuleViolation.duplicateName : null;
  }

  /// Valida un cambio (renombrar o archivar) sobre [current].
  static CategoryRuleViolation? validateUpdate(
    Category current,
    Category updated, {
    required Iterable<Category> others,
  }) {
    if (current.isBase) return CategoryRuleViolation.baseIsFixed;
    return validateName(
      updated.name,
      kind: current.kind,
      others: others,
      selfId: current.id,
    );
  }
}
