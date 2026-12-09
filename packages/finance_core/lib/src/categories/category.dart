import 'package:meta/meta.dart';

/// Una categoría clasifica ingresos o gastos. Las transferencias no llevan.
enum CategoryKind { income, expense }

@immutable
final class Category {
  const Category({
    required this.id,
    required this.name,
    required this.kind,
    this.isBase = false,
    this.archived = false,
  });

  final String id;
  final String name;
  final CategoryKind kind;

  /// Viene de la lista base: no se renombra, no se archiva, no se borra.
  final bool isBase;

  /// Archivada: no se ofrece para movimientos nuevos; los existentes la
  /// conservan. Solo categorías propias.
  final bool archived;

  Category copyWith({String? name, bool? archived}) => Category(
    id: id,
    name: name ?? this.name,
    kind: kind,
    isBase: isBase,
    archived: archived ?? this.archived,
  );

  @override
  bool operator ==(Object other) =>
      other is Category &&
      other.id == id &&
      other.name == name &&
      other.kind == kind &&
      other.isBase == isBase &&
      other.archived == archived;

  @override
  int get hashCode => Object.hash(id, name, kind, isBase, archived);
}

/// Lista base (PLAN del Sprint 2, D4): ingresos de RF-004, gastos de RF-002.
///
/// Los ids son fijos para que una base nueva y una migrada tengan los mismos.
abstract final class BaseCategories {
  static const List<Category> all = [
    Category(
      id: 'base-in-salary',
      name: 'Sueldo',
      kind: CategoryKind.income,
      isBase: true,
    ),
    Category(
      id: 'base-in-freelance',
      name: 'Trabajo independiente',
      kind: CategoryKind.income,
      isBase: true,
    ),
    Category(
      id: 'base-in-bonus',
      name: 'Bonos',
      kind: CategoryKind.income,
      isBase: true,
    ),
    Category(
      id: 'base-in-rent',
      name: 'Arriendos recibidos',
      kind: CategoryKind.income,
      isBase: true,
    ),
    Category(
      id: 'base-in-refund',
      name: 'Devoluciones',
      kind: CategoryKind.income,
      isBase: true,
    ),
    Category(
      id: 'base-in-other',
      name: 'Otros ingresos',
      kind: CategoryKind.income,
      isBase: true,
    ),
    Category(
      id: 'base-ex-housing',
      name: 'Vivienda',
      kind: CategoryKind.expense,
      isBase: true,
    ),
    Category(
      id: 'base-ex-utilities',
      name: 'Servicios básicos',
      kind: CategoryKind.expense,
      isBase: true,
    ),
    Category(
      id: 'base-ex-food',
      name: 'Alimentación',
      kind: CategoryKind.expense,
      isBase: true,
    ),
    Category(
      id: 'base-ex-transport',
      name: 'Transporte',
      kind: CategoryKind.expense,
      isBase: true,
    ),
    Category(
      id: 'base-ex-subscriptions',
      name: 'Suscripciones',
      kind: CategoryKind.expense,
      isBase: true,
    ),
    Category(
      id: 'base-ex-pets',
      name: 'Mascotas',
      kind: CategoryKind.expense,
      isBase: true,
    ),
    Category(
      id: 'base-ex-health',
      name: 'Salud',
      kind: CategoryKind.expense,
      isBase: true,
    ),
    Category(
      id: 'base-ex-finance',
      name: 'Finanzas',
      kind: CategoryKind.expense,
      isBase: true,
    ),
    Category(
      id: 'base-ex-other',
      name: 'Otros gastos',
      kind: CategoryKind.expense,
      isBase: true,
    ),
  ];
}
