import 'package:finance_core/finance_core.dart';

/// Textos en español para metas de ahorro.
abstract final class GoalLabels {
  static String violation(GoalRuleViolation v) => switch (v) {
    GoalRuleViolation.emptyName => 'Escribe un nombre.',
    GoalRuleViolation.nameTooLong =>
      'Usa hasta ${GoalRules.maxNameLength} caracteres.',
    GoalRuleViolation.nonPositiveAmount =>
      'Escribe un monto en pesos mayor que cero.',
    GoalRuleViolation.pastTargetDate => 'La fecha deseada no puede ser pasada.',
    GoalRuleViolation.inactiveAccount => 'Elige una cuenta activa.',
    GoalRuleViolation.zeroContribution =>
      'Escribe un monto en pesos mayor que cero.',
    GoalRuleViolation.futureDate => 'La fecha no puede ser futura.',
    GoalRuleViolation.withdrawalTooLarge =>
      'No puedes retirar más de lo que llevas ahorrado.',
    GoalRuleViolation.invalidTransfer =>
      'Para mover dinero, elige una cuenta activa distinta de la de la meta.',
  };
}
