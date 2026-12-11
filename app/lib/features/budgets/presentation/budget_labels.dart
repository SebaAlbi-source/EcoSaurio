import 'package:finance_core/finance_core.dart';

/// Textos en español para presupuestos.
abstract final class BudgetLabels {
  static String violation(BudgetRuleViolation v) => switch (v) {
    BudgetRuleViolation.nonPositiveAmount =>
      'Escribe un límite en pesos mayor que cero.',
    BudgetRuleViolation.invalidCategory => 'Elige una categoría de gasto.',
    BudgetRuleViolation.duplicateCategory =>
      'Esa categoría ya tiene presupuesto. Puedes editarlo.',
  };

  static String state(BudgetState s) => switch (s) {
    BudgetState.normal => '',
    BudgetState.near => 'Cerca del límite',
    BudgetState.exceeded => 'Límite superado',
  };
}
