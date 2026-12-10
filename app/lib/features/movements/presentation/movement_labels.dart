import 'package:finance_core/finance_core.dart';

/// Textos en español para movimientos, transferencias y categorías.
abstract final class MovementLabels {
  static String violation(MovementRuleViolation v) => switch (v) {
    MovementRuleViolation.nonPositiveAmount =>
      'El monto debe ser mayor que cero.',
    MovementRuleViolation.futureDate =>
      'La fecha no puede ser futura. Los pagos futuros se registran en '
          'Pagos pendientes.',
    MovementRuleViolation.inactiveAccount =>
      'La cuenta está desactivada. Reactívala para registrar o editar sus '
          'movimientos.',
    MovementRuleViolation.invalidCategory => 'Elige una categoría.',
    MovementRuleViolation.archivedCategory =>
      'Esa categoría está archivada. Elige otra.',
    MovementRuleViolation.descriptionTooLong =>
      'La descripción puede tener hasta '
          '${MovementRules.maxDescriptionLength} caracteres.',
    MovementRuleViolation.currencyMismatch =>
      'La moneda no coincide con la de la cuenta.',
    MovementRuleViolation.sameAccount =>
      'Elige dos cuentas distintas para transferir.',
  };

  static String category(CategoryRuleViolation v) => switch (v) {
    CategoryRuleViolation.emptyName => 'Escribe un nombre.',
    CategoryRuleViolation.nameTooLong =>
      'El nombre puede tener hasta ${CategoryRules.maxNameLength} caracteres.',
    CategoryRuleViolation.duplicateName =>
      'Ya tienes una categoría con ese nombre.',
    CategoryRuleViolation.baseIsFixed =>
      'Las categorías base no se pueden cambiar.',
  };

  static const invalidAmount =
      'Escribe un monto en pesos mayor que cero, sin decimales.';

  static String kind(MovementKind kind) => switch (kind) {
    MovementKind.income => 'Ingreso',
    MovementKind.expense => 'Gasto',
    MovementKind.transferOut || MovementKind.transferIn => 'Transferencia',
  };
}
